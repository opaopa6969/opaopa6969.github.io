# Volta Cluster for Windows PowerShell 5.1 or PowerShell 7.
[CmdletBinding()]
param(
    [ValidateNotNullOrEmpty()][string]$From,
    [ValidateNotNullOrEmpty()][string]$BinDir = "$env:LOCALAPPDATA\Programs\volta-cluster",
    [switch]$Upgrade,
    [switch]$Setup
)
$ErrorActionPreference = 'Stop'
$tag = 'v0.11.0'
if ($env:OS -ne 'Windows_NT') { throw 'Use install.sh on Unix.' }
if ($Setup -and ([Console]::IsInputRedirected -or [Console]::IsOutputRedirected)) {
    throw '-Setup requires an interactive console.'
}
switch ([System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture.ToString()) {
    'X64' {
        $asset = 'volta-cluster-windows-amd64.exe'
        $pin = '2a6a38e28f0f02e73b511756c8d591191ac51135c0f9fb48dff78e0da580c9da'
        $versions = @{
            '7f05774a6542153f281dd71338e38f1294889495b5836328ee87eccff9634f04' = 'v0.1.0'
            '3aa71a24b849d5a219b3c196ba4f156d4549466a20f91a939444623e4091614f' = 'v0.2.0'
            '441694a4998fd383d87edb1359f4175c8f77ee3f47ceeb26717f4c5ab52a9a6e' = 'v0.3.0'
            'a0a71d98d9ee60d7a1b3d707043d61e7f5308b018f98549c5e75cd7d9306479d' = 'v0.4.0'
            'd69a772e72c44685f15cf07fac29e5dd32a1522aff7cb64cecb3b566097cd863' = 'v0.5.0'
            '5bcf31a40bbc24387ced02e04da35dc14e3705a684f42af79ed24a9a2d1c8c5a' = 'v0.6.0'
            '9e5c6aa189c15d1cf8da45cb2c65e5258aff2b9032c1ff069a5b55b99e7010b9' = 'v0.7.0'
            '031fccc78fb9420c1e3cd11158489a9582fc1cae25d1b1e66c40b88753d544be' = 'v0.8.0'
            'ff5b5a4cb20aa0d5569c75f9b34cc38c1003255544bc7c4954e261055240266b' = 'v0.9.0'
            '246e7e94b9b25bf647eb6a79f1d0d16fb472326bc636cd02f7f4e314fb3f03db' = 'v0.10.0'
        }
    }
    'Arm64' {
        $asset = 'volta-cluster-windows-arm64.exe'
        $pin = 'e9a9e07023a1a3fc5c531625adeafea0721960ca66316948f7614f1800caa679'
        $versions = @{
            '86afc5ef399939d45a4ad164905542dbdc78e662c6ea4b13289c270fa02d8fe6' = 'v0.1.0'
            'a2ee52c6eb714485c0e5f7b7d5c6d751f8bb874337878375bd6e901bf55e60a1' = 'v0.2.0'
            'c38daa793cab87f23b7af6157379d5866cb59a27efb31a11318f87f8015ca15c' = 'v0.3.0'
            'a8c6b7abddcf924a23d64f13ab126dd8e7602e242156a123fa9015b4088d86d4' = 'v0.4.0'
            '145722b761e929606669553ff6e0a8b3e1cab6293baa4c5e79e77ad0960996aa' = 'v0.5.0'
            '88dbf2525f1a3e4482282908fb2a55ab7f0146080728b5bf03affc8d846fb589' = 'v0.6.0'
            '60db1066d0fb584948f000ab0840f4eb5a216da060f7c7f77e16f156f76e193f' = 'v0.7.0'
            '233eefacd59ec95f6511b2c996b8dd7c0dd879183f3808d4ea108a30d3810021' = 'v0.8.0'
            'd6ecf4662b06b253707594de6ab11b09647ea9a433cf60c1963355fbb9e01d6e' = 'v0.9.0'
            'ba7bbf309c1ab55cbd44712f07d3ae287446aca7d3fb821331f63be207b3bfea' = 'v0.10.0'
        }
    }
    default { throw 'Unsupported Windows CPU.' }
}

function Receive-VoltaBinary {
    $uri = [Uri]"https://github.com/opaopa6969/opaopa6969.github.io/releases/download/volta-cluster-$tag/$asset"
    # HTTPS only, no credentials and no fallback to an authenticated API.
    for ($hop = 0; $hop -le 3; $hop++) {
        $request = [Net.HttpWebRequest]::Create($uri)
        $request.AllowAutoRedirect = $false
        $request.UseDefaultCredentials = $false
        $request.UserAgent = "volta-cluster-install/$tag"
        $request.Timeout = 30000
        $request.ReadWriteTimeout = 60000
        $response = $null
        try {
            try { $response = $request.GetResponse() }
            catch {
                $problem = $_.Exception
                while ($problem.InnerException) { $problem = $problem.InnerException }
                if ($problem -is [Net.WebException] -and $problem.Response) {
                    $status = [int]$problem.Response.StatusCode
                    $problem.Response.Dispose()
                    throw "HTTP $status for $asset ($tag)."
                }
                throw "Download failed. Check HTTPS access to GitHub or use -From DIR."
            }
            if ([int]$response.StatusCode -in @(301,302,303,307,308)) {
                $uri = [Uri]$response.Headers['Location']
                if (!$uri.IsAbsoluteUri -or $uri.Scheme -ne 'https' -or !$uri.IsDefaultPort -or $uri.UserInfo -or
                    $uri.Host -notin @('release-assets.githubusercontent.com','objects.githubusercontent.com','github-releases.githubusercontent.com')) {
                    throw 'Unexpected storage host.'
                }
                continue
            }
            if ([int]$response.StatusCode -ne 200) { throw 'Unexpected download response.' }
            if ($response.ContentLength -gt 64MB) { throw 'Download too large.' }
            $stream = $response.GetResponseStream()
            $destFile = [IO.File]::Open($file, 'CreateNew', 'Write', 'None')
            try {
                $buffer = New-Object byte[] 65536
                while (($n = $stream.Read($buffer, 0, $buffer.Length)) -gt 0) {
                    if ($destFile.Length + $n -gt 64MB) { throw 'Download too large.' }
                    $destFile.Write($buffer, 0, $n)
                }
            } finally { $destFile.Dispose() }
            return
        } finally {
            if ($null -ne $response) { $response.Dispose() }
        }
    }
    throw 'Too many redirects.'
}

function Test-VoltaFile([string]$Path) {
    $item = Get-Item -LiteralPath $Path -Force
    if ($item.PSIsContainer -or $item.LinkType -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        throw "Unsafe file: $Path"
    }
    return (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash
}

$dest = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($BinDir)
if ((Test-Path -LiteralPath $dest) -and
    ((Get-Item -LiteralPath $dest -Force).Attributes -band [IO.FileAttributes]::ReparsePoint)) {
    throw 'Refusing a linked install directory.'
}
$target = Join-Path $dest 'volta-cluster.exe'
$stage = Join-Path $dest ('.volta-cluster.' + [guid]::NewGuid())
$file = Join-Path $stage $asset
$previousTLS = [Net.ServicePointManager]::SecurityProtocol
[void][IO.Directory]::CreateDirectory($stage)
try {
    Write-Host "Volta Cluster $tag ($asset)"
    if ($From) {
        $source = Join-Path $From $asset
        if ((Test-VoltaFile $source) -ne $pin) { throw "SHA256 mismatch: $asset" }
        Copy-Item -LiteralPath $source -Destination $file
    } else {
        [Net.ServicePointManager]::SecurityProtocol = $previousTLS -bor [Net.SecurityProtocolType]::Tls12
        Receive-VoltaBinary
    }
    if ((Test-VoltaFile $file) -ne $pin) { throw "SHA256 mismatch: $asset" }
    if (!(Test-Path -LiteralPath $target)) {
        [IO.File]::Move($file, $target)
    } else {
        $current = Test-VoltaFile $target
        if ($current -ne $pin) {
            if (!$Upgrade) { throw 'Another version is installed. Stop Volta Cluster, then use -Upgrade.' }
            $old = $versions[$current]
            if (!$old) { throw 'Unrecognized previous release for this platform.' }
            $backup = Join-Path $dest "volta-cluster.$old.exe"
            if (Test-Path -LiteralPath $backup) { throw "Backup already exists: $backup" }
            [IO.File]::Move($target, $backup)
            try {
                if ((Test-VoltaFile $backup) -ne $current) { throw 'Install target changed.' }
                [IO.File]::Move($file, $target)
            } catch {
                [IO.File]::Move($backup, $target)
                throw
            }
            Write-Host "Previous version: $backup"
        }
    }
} finally {
    [Net.ServicePointManager]::SecurityProtocol = $previousTLS
    Remove-Item -LiteralPath $stage -Recurse -Force
}
$quoted = $target.Replace("'", "''")
Write-Host "Installed at $target"
Write-Host "Check version: & '$quoted' version"
if ($Setup) {
    Write-Host "Restart default environment after setup: & '$quoted' serve"
    & $target setup
    if ($LASTEXITCODE -ne 0) { throw "setup exited with $LASTEXITCODE" }
} else {
    Write-Host "Next: & '$quoted' ui"
}
