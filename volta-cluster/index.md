---
title: Volta Cluster のインストール
lang: ja
---

# Volta Cluster v0.9.0

**GitHub へのログイン、トークン、GitHub CLI は不要です。** 最初に入るのは Volta Cluster の実行ファイルだけです。管理者権限は使いません。常駐化、PATH の設定、クラスタへの参加や外部公開は行いません。

## WSL Ubuntu・Linux・macOS

WSL では Ubuntu のターミナルを開きます。上の行で導入し、成功したら下の行でホームを開きます。

```sh
curl -qfsSL https://opaopa6969.github.io/volta-cluster/install.sh | sh
"$HOME/.local/bin/volta-cluster" ui
```

## Windows PowerShell

```powershell
& ([scriptblock]::Create((Invoke-RestMethod 'https://opaopa6969.github.io/volta-cluster/install.ps1')))
& "$env:LOCALAPPDATA\Programs\volta-cluster\volta-cluster.exe" ui
```

表示された管理用 URL を同じ端末のブラウザーで開いてください。URL は共有しないでください。「図解ツアー」と一時デモはアカウントなしで使えます。終了はターミナルで Ctrl+C です。

## 更新する

### ホームで本体を更新する（v0.6.0 以降）

1. ホームの **「本体更新」→「更新を確認」** を押します。起動時に自動で更新を確認することはありません。右上の「再照合」は製品とクラスタの状態確認に使います。
2. 起動中の版と公開安定版、容量、退避名を確認し、「v… に更新」を押します。「見送る」で取り消せます。配布情報の署名と本体の SHA-256、OS、CPU を照合してから入れ替えます。
3. **v0.8.0 以降からの更新では、同じタブで新版のホームが開きます。** 保存前の作業を済ませ、端末は開いたままにします。ホームから起動した Master、デモ、サービス、専用 Gateway がある場合は、終了対象を確認して「終了して更新」を押します。切り替えに成功すると一覧のものが終了します。必要なものは手動で再開してください。

**v0.6.0・v0.7.0 からは、今回だけ手動で開き直します。** 作業が終わったら端末で Ctrl+C を押し、同じオプションでホームを起動します。ここから起動した Master やデモなども終了します。

v0.8.0 以降は新版の起動や初期確認に失敗すると、使用中のホームを残して本体も旧版に戻します。復元したことを確認し、原因を解消してから再試行してください。他の処理でファイルが変わった場合など、復元できないときは上書きせずお知らせします。切り替え完了後の障害や電源断は自動復元の対象外です。

本体の隣に旧版を残します。例は `volta-cluster.v0.8.0`（Windows は `volta-cluster.v0.8.0.exe`）です。同名の退避先があると更新を中止します。導入した製品、設定、認証情報は変わりません。

オフラインでは、下記の公開リリースから同じ版の `stable.json` と OS・CPU に合う実行ファイルを同じフォルダーに入れ、`volta-cluster ui --from DIR` の `DIR` にそのフォルダーを指定します。外部に接続せず手元の版と照合します。

### 初回だけコマンドで更新する（v0.5.0 以前）

v0.1.0、v0.2.0、v0.3.0、v0.4.0、v0.5.0 には本体更新ボタンがありません。作業を終えてから実行中の Volta Cluster を閉じ、次のいずれかを実行します。既知の旧版は同じフォルダーにバージョン名付きで退避します。不明な実行ファイルは上書きしません。

```sh
curl -qfsSL https://opaopa6969.github.io/volta-cluster/install.sh | sh -s -- --upgrade
```

```powershell
& ([scriptblock]::Create((Invoke-RestMethod 'https://opaopa6969.github.io/volta-cluster/install.ps1'))) -Upgrade
```

## 手元にファイルを用意する

[公開リリース v0.9.0](https://github.com/opaopa6969/opaopa6969.github.io/releases/tag/volta-cluster-v0.9.0) から下の表の2点を同じフォルダーに保存します。Intel / AMD の一般的な PC は x64、Apple Silicon は ARM64 を選びます。リリース下部にある Source code は公開サイト用で、導入には使いません。

| 環境 | インストーラー | x64 用 | ARM64 用 |
| --- | --- | --- | --- |
| WSL・Linux | `install.sh` | `volta-cluster-linux-amd64` | `volta-cluster-linux-arm64` |
| macOS | `install.sh` | `volta-cluster-darwin-amd64` | `volta-cluster-darwin-arm64` |
| Windows | `install.ps1` | `volta-cluster-windows-amd64.exe` | `volta-cluster-windows-arm64.exe` |

保存したフォルダーで `sh ./install.sh --from .` または `.\install.ps1 -From .` を実行します。通信は発生しません。取得元と内容を確認してから、お使いの端末で許可されたスクリプトを実行してください。

[シェル版](https://github.com/opaopa6969/opaopa6969.github.io/blob/master/volta-cluster/install.sh) と [PowerShell 版](https://github.com/opaopa6969/opaopa6969.github.io/blob/master/volta-cluster/install.ps1) はどちらも、本体の SHA-256 をスクリプト内の固定値と照合します。[ファイル別の SHA-256](https://github.com/opaopa6969/opaopa6969.github.io/releases/download/volta-cluster-v0.9.0/SHA256SUMS) から手元でも確認できます。照合に失敗したら実行を中止し、同じ版を取り直してください。

## 追加製品と認証

**[Console、Platform、Index、Kamishibai など28製品の選び方と対応 OS](apps/)** を確認し、「追加製品」で取得条件を選びます。**「公開」はログイン不要、「限定」は配布元の閲覧権限が必要**です。Bun と cloudflared は必要なときだけ各公式の配布元から取得します。管理用の Console と API を自分で構築するには、別に「運用向けソースの準備」を使います。

「製品を選ぶ」で **「全選択」** を押すと、未導入でこの端末に対応する製品だけが選ばれます。絞り込み中は「表示中を全選択」「表示中を解除」が使えます。「すべて解除」は非表示の選択も消します。取得は導入内容を確認してから始まります。

### 導入した製品を起動する

1. v0.9.0 のホームで「サービスを開く」または「サービス」を押します。最初は **「Web 画面」→ Console または Kamishibai →「起動」→「開く」** を試してください。まとめて起動したいときは「すべて選択」を使えます。
2. 「名前とポート」で端末名を `node-a` にすると、Console の既定の入口は `http://console.node-a.localhost:18480/` です。開けない場合は「IP で直接開く」を使います。Linux / WSL2 x64 で条件を満たせば「Gateway を起動」で複数の画面を同じポートにまとめられます。
3. 「稼働を確認」で応答を確かめます。「登録を解除」した画面は IP で直接開けます。製品を終了するには「停止」を押します。

**導入だけで起動する製品はありません。** ブラウザーを閉じても、ホームを実行中はサービスが動き続けます。端末で Ctrl+C を押すと、そのホームから起動した製品も終了します。[起動できる製品と負荷分散の準備](apps/#service-start) を確認してください。図解ツアーの第7章でも手順を試せます。

### WSL Ubuntu で Platform を試す

v0.4.0 で「配布物を取得できません」と表示された場合は、先に本体を [更新](#更新する) してください。新しいカタログでは、Linux / WSL2 の CPython 3.10〜3.14 で次の手順を使えます。

```sh
"$HOME/.local/bin/volta-cluster" version
"$HOME/.local/bin/volta-cluster" install --edition current volta-platform
"$HOME/.local/bin/volta-cluster" apps run --edition current volta-platform --help
```

導入で既存のサービスを起動・停止することはありません。配備の操作には別に設定と権限が必要です。

## クラスタの状態を見て操作する

- **稼働中のノードに振り分ける**　「サービス」→「クラスタ連携」で、Worker が提供する製品と Master が使う転送先を選びます。停止・失効した対象は転送から外れます。[必要な環境と設定手順](apps/#cluster-web) を確認してください。
- **プールに掲載する**　「クラスタ」で対象の Master の「プール掲載」を押し、管理者から受け取った登録用ファイルと掲載先を確認します。検索には別の検索用ファイルが必要です。参加には招待と承認が必要です。
- **外出先から操作する**　運用者が設定した専用の HTTPS 入口がある場合は、指定された本人がログインし、上部の操作先を確認します。「クラスタ」から常駐 Master の管理画面を開けます。端末の管理用 URL は共有しないでください。導入や通常のホームの起動だけでは外部から接続できません。

「図解ツアー」は全8章55場面・38問です。第1章で製品の違いを、第8章で遠隔操作と非公開プールの権限を、図と音声で確認できます。

## 新しい端末へ移す

1. 元の端末で `ui` を開き、「新しい端末へ」で引き継ぎたい製品を選び、「JSON を保存」を押します。Linux / WSL2 では「稼働を観測」も使えます。観測は名前の一致で、正常に応答できることまでは確認しません。
2. 新しい端末に Cluster を入れて「新しい端末へ」→「新しい端末で確認」を開きます。保存した JSON を読み込み、配布元と OS、必要な実行環境を確認します。
3. 「追加製品で … 件を確認」から選択を見直して導入します。ファイルに含まれるのは製品 ID だけです。既存の台帳、データ、アカウントや認証情報は別途用意してください。

端末からの例も [追加製品の案内](apps/#製品の構成を渡す) にあります。右上の「図解ツアー」第1章で、引き継ぐ内容を音声と図で確認できます。

## Tunnel の設定を作る

Master の管理画面で「Tunnel 計画」を開き、「例を試す」で拠点ごとの経路や停止時の影響を確認できます。「設定を作る」では、ローカル管理の既存 Tunnel について各コネクタ用の YAML を作成します。鍵の中身は入力しません。接続や DNS の変更は個別に管理してください。図解ツアー第5章で説明しています。

クラスタに参加するときは、運用者の招待と承認が必要です。本体をダウンロードしても管理権限は付与されません。

[同梱ソフトウェアと教材のクレジット](https://github.com/opaopa6969/opaopa6969.github.io/releases/download/volta-cluster-v0.9.0/NOTICES.txt)
