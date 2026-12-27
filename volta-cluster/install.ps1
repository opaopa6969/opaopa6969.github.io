# Volta Cluster. Windows PowerShell 5.1 or PowerShell 7.
[CmdletBinding()]
param(
    [ValidateNotNullOrEmpty()][string]$From,
    [ValidateNotNullOrEmpty()][string]$BinDir = "$env:LOCALAPPDATA\Programs\volta-cluster",
    [switch]$Upgrade,
    [switch]$Setup
)
$ErrorActionPreference = 'Stop'
$tag = 'v0.3.0'
if ($env:OS -ne 'Windows_NT') { throw 'Use install.sh on Unix' }
switch ([System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture.ToString()) {
    'X64' {
        $asset = 'volta-cluster-windows-amd64.exe'
        $assetId = 950397228
        $pin = '441694a4998fd383d87edb1359f4175c8f77ee3f47ceeb26717f4c5ab52a9a6e'
    }
    'Arm64' {
        $asset = 'volta-cluster-windows-arm64.exe'
        $assetId = 950397298
        $pin = 'c38daa793cab87f23b7af6157379d5866cb59a27efb31a11318f87f8015ca15c'
    }
    default { throw 'Unsupported Windows CPU' }
}

function Receive-VoltaAsset([long]$Id, [string]$Name, [string]$Hash) {
    $path = Join-Path $stage $Name
    if ($From) {
        Copy-Item -LiteralPath (Join-Path $From $Name) -Destination $path
    } else {
        $uri = [Uri]"https://api.github.com/repos/opaopa6969/volta-cluster/releases/assets/$Id"
        foreach ($attempt in 0,1) {
            $request = [Net.HttpWebRequest]::Create($uri)
            $request.UserAgent = "volta-cluster-install/$tag"
            $request.AllowAutoRedirect = $false
            $request.Accept = 'application/octet-stream'
            if ($attempt -eq 0) {
                $request.Headers['Authorization'] = "Bearer $access"
            }
            $response = $null
            try {
                try { $response = $request.GetResponse() }
                catch {
                    $problem = $_.Exception
                    while ($problem.InnerException) { $problem = $problem.InnerException }
                    if ($problem -is [Net.WebException] -and $problem.Response) {
                        $status = [int]$problem.Response.StatusCode
                        $problem.Response.Dispose()
                        throw "HTTP $status for $tag ($Name). Check GitHub access, Contents: read and the release."
                    }
                    throw "HTTPS download failed for $tag ($Name)."
                }
                if ($attempt -eq 0 -and [int]$response.StatusCode -eq 302) {
                    $uri = [uri]$response.Headers['Location']
                    if (!$uri.IsAbsoluteUri -or $uri.Scheme -ne 'https' -or !$uri.IsDefaultPort -or $uri.UserInfo -or
                        $uri.Host -notin @('release-assets.githubusercontent.com', 'objects.githubusercontent.com', 'github-releases.githubusercontent.com')) {
                        throw 'Unexpected storage host.'
                    }
                    continue
                }
                if ([int]$response.StatusCode -ne 200) { throw "Unexpected response for $Name." }
                $file = [IO.File]::Open($path, [IO.FileMode]::CreateNew, [IO.FileAccess]::Write, [IO.FileShare]::None)
                try { $response.GetResponseStream().CopyTo($file) } finally { $file.Dispose() }
                break
            } finally {
                if ($null -ne $response) { $response.Dispose() }
            }
        }
    }
    if ((Get-FileHash -Algorithm SHA256 -LiteralPath $path).Hash -ne $Hash) {
        throw "SHA256 mismatch for $Name"
    }
}

$stage = Join-Path ([IO.Path]::GetTempPath()) ('volta-install-' + [guid]::NewGuid())
$null = New-Item -ItemType Directory -Path $stage
$access = $null
$priorTLS = [Net.ServicePointManager]::SecurityProtocol
try {
    if (!$From) {
        [Net.ServicePointManager]::SecurityProtocol = $priorTLS -bor [Net.SecurityProtocolType]::Tls12
        $access = $env:GH_TOKEN
        if (!$access) { $access = $env:GITHUB_TOKEN }
        if (!$access) {
            $secret = Read-Host 'GitHub token (opaopa6969/volta-cluster, Contents: read)' -AsSecureString
            try { $access = [Net.NetworkCredential]::new('', $secret).Password }
            finally { $secret.Dispose() }
        }
        if ($access -notmatch '\A[A-Za-z0-9_-]+\z') { throw 'Invalid token format' }
    }
    Write-Host "Volta Cluster $tag ($asset)"
    Receive-VoltaAsset 950397137 'install.ps1' '557ac18eed8e814be025d4295bfeb1eaf1d5598fb264da581e4b7a26d166251f'
    Receive-VoltaAsset $assetId $asset $pin
    $access = $null
    Set-Content -LiteralPath (Join-Path $stage 'SHA256SUMS') -Value "$pin  $asset" -Encoding Ascii
    $previousGH = $env:GH_TOKEN
    $previousGitHub = $env:GITHUB_TOKEN
    try {
        $env:GH_TOKEN = $null
        $env:GITHUB_TOKEN = $null
        & (Join-Path $stage 'install.ps1') -From $stage -BinDir $BinDir -Sha256 $pin -Upgrade:$Upgrade -Setup:$Setup
    } finally {
        $env:GH_TOKEN = $previousGH
        $env:GITHUB_TOKEN = $previousGitHub
        $previousGH = $previousGitHub = $null
    }
} finally {
    $access = $null
    [Net.ServicePointManager]::SecurityProtocol = $priorTLS
    Remove-Item -LiteralPath $stage -Recurse -Force
}
