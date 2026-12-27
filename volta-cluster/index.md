---
title: Volta Cluster のインストール
---

# Volta Cluster v0.4.0

**ここから入るのは Volta Cluster だけです。** GitHub CLI、開発環境、管理者権限は不要です。スクリプトは公開されています。本体の取得には [リリース](https://github.com/opaopa6969/volta-cluster/releases/tag/v0.4.0) を読める GitHub アカウントが必要です。

## Ubuntu・WSL・Linux・macOS

```sh
curl -qfsSL https://opaopa6969.github.io/volta-cluster/install.sh | sh
"$HOME/.local/bin/volta-cluster" ui
```

## Windows PowerShell

```powershell
& ([scriptblock]::Create((Invoke-RestMethod 'https://opaopa6969.github.io/volta-cluster/install.ps1')))
& "$env:LOCALAPPDATA\Programs\volta-cluster\volta-cluster.exe" ui
```

## ダウンロードの認証

手元の端末に入力を求められたら、対象リポジトリだけを選択した短期の [fine-grained token](https://github.com/settings/personal-access-tokens/new) を使います。必要な権限は [Contents の読み取り](https://docs.github.com/en/rest/releases/assets#get-a-release-asset) です。入力中の文字は表示されません。すでに `GH_TOKEN` または `GITHUB_TOKEN` を設定していれば、それを使います。秘密をコマンド履歴、URL やチャットに書かないでください。

トークンを用意せずに使うには、GitHub にログインしたブラウザーでリリースから対象機種の本体と同じ版の `install.sh` または `install.ps1` を空のフォルダーに保存してください。下のコマンドをそのフォルダーで実行すると、公開スクリプトが両方の SHA-256 を検証し、手元のファイルで導入します。WSL では Linux 用を選びます。一般的な Intel / AMD 機は `amd64`、Apple Silicon は `arm64` です。

```sh
curl -qfsSL https://opaopa6969.github.io/volta-cluster/install.sh | sh -s -- --from "$PWD"
```

```powershell
& ([scriptblock]::Create((Invoke-RestMethod 'https://opaopa6969.github.io/volta-cluster/install.ps1'))) -From $PWD.Path
```

## 更新と確認

通常のインストールは別の版を上書きしません。v0.1.0、v0.2.0、v0.3.0 から更新する場合は実行中の Volta Cluster を終了してから次を実行してください。旧版は元のフォルダーに退避されます。対象の版とハッシュが一致しない実行ファイルは置き換えません。

```sh
curl -qfsSL https://opaopa6969.github.io/volta-cluster/install.sh | sh -s -- --upgrade
```

```powershell
& ([scriptblock]::Create((Invoke-RestMethod 'https://opaopa6969.github.io/volta-cluster/install.ps1'))) -Upgrade
```

実行前に内容を確認したいときは [sh のソース](https://github.com/opaopa6969/opaopa6969.github.io/blob/master/volta-cluster/install.sh) または [PowerShell のソース](https://github.com/opaopa6969/opaopa6969.github.io/blob/master/volta-cluster/install.ps1) を参照してください。

HTTP 404 の場合は、ログインしたブラウザーで上のリリースが開けるか、トークンに対象リポジトリの読み取り権限があるかを確認してください。
