---
layout: volta
title: 必要な Volta 製品を選ぶ | Volta Cluster
description: 追加製品の使い分け、対応 OS と導入条件、サービスの起動や負荷分散、別の端末への移行手順を案内します。
lang: ja
permalink: /volta-cluster/apps/
---

# 必要な Volta 製品を選ぶ

[Volta Cluster の導入](../#install) とは別に、使いたい製品だけを選べます。[追加製品の公開バイナリ](https://github.com/opaopa6969/opaopa6969.github.io/releases/tag/volta-apps-v0.5.0) は28製品、OS・CPU 別で54本です。公開パッケージの取得に GitHub へのログイン、トークン、GitHub CLI は不要です。

## やりたいことから選ぶ

**v0.11.0 で端末を管理する、設定を図で比べる、統括に相談する** 場合は、まず Cluster 本体だけで始められます。ホームの「図解ツアー」→「やりたいことから探す」で目的ごとの手順を確認できます。

「設定ヘルプ」で目的から製品を絞り込めます。サービスと認証の経路を見る例や、期限付きの SSH 専用鍵を登録するコマンドも Cluster 本体に含まれます。実際の SSH 接続には両端の OpenSSH と、すでに照合した管理経路が必要です。

設定ヘルプや統括の AI に相談するときは、ホームを起動した人の Codex CLI とログインが必要です。既に Volta Index で使っている設定があれば、「統括」→「＋ 担当を登録」でこの端末の接続元を選べます。Index の追加パッケージを入れても、ほかの端末のログインや担当は引き継がれません。

| 目的 | 製品 ID | 対応環境 |
| --- | --- | --- |
| サービス台帳を作り、MCP 設定やポートの重複を調べる | `volta-console` | 全6環境 |
| 台本を編集して試写し、文章や動画にする | `kamishibai` | 全6環境 |
| メモを並べる、開発履歴や監査記録を絞り込む | `volta-wm`、`volta-vcs`、`volta-yard` | 全6環境 |
| 構成の確認や配備を管理する | `volta-platform` | Linux・WSL、CPython 3.10〜3.14 |
| 手元のサービス一覧を表示し、runner の接続を試す | `volta-index` | Linux・WSL x64 と指定版の Bun |
| MCP クライアントから台帳を調べ、ツールを使う | `volta-mcp` | Linux・WSL x64 と指定版の Bun |
| データ変換や集計、画像・図の生成などを試す | 下記の17製品 | Linux・WSL x64 と指定版の Bun |
| サービスへの転送、利用者の認証を管理する | `volta-gateway`、`volta-auth-server` | Linux・WSL x64 |
| 端末からの通信の通過と遮断を管理する | `sekisho` | Linux・WSL x64、Windows x64 |

全6環境は Linux、macOS、Windows の x64 と ARM64 です。WSL では Linux を選びます。ファイル名では x64 は `amd64`、Mac は `darwin` です。対象外の OS・CPU 向けのファイルを無理に実行しないでください。

### 手元で処理できる17製品

- データ変換・履歴・グラフには `volta-types`、`volta-lineage`、`volta-chart`。
- 地図、住所や統計の処理には `volta-geo`、`volta-chiban`、`volta-corp`、`volta-estat`、`volta-jma`、`volta-kokudo`。
- 画像や3D素材、動きの処理には `volta-image`、`volta-vrm`、`volta-motion`。
- その他のデータ処理には `volta-events`、`volta-kb`、`volta-store`、`volta-wikidata`、`volta-fetch`。

## Cluster から入れる

この公開パッケージのカタログは **Volta Cluster v0.5.0・v0.6.0・v0.7.0・v0.8.0・v0.9.0・v0.10.0・v0.11.0 用** です。`volta-cluster version` で本体の版を確認してください。v0.4.0 の「追加製品」は閲覧権限が必要な旧パッケージを参照するため、このページのファイルを v0.4.0 の `--from` に渡しても使えません。ZIP 単体で試す手順も下にあります。

v0.6.0 以降の「全選択」では、この環境で導入できる未導入の製品だけを選べます。分類や取得条件、検索で絞り込んでから「表示中を全選択」を押すと、前の選択に表示中の候補を追加します。「表示中を解除」では、非表示の選択は残ります。最初から選び直すには「すべて解除」を押します。

「追加製品」で取得条件を「公開」に絞り、必要なものを選んで「導入内容を確認」に進みます。v0.9.0 以降は各カードで、できることと別に必要な作業を確認できます。

| 表示 | 何がわかるか |
| --- | --- |
| 公開・限定 | 取得の条件です。公開はログイン不要、限定は閲覧権限が必要です。機能の多さやサービスの公開範囲を示すものではありません。 |
| パッケージ | その環境で使うためにまとめた配布物です。Console は手元の台帳編集、Platform は CLI、Index は登録済みの画面の一覧に使います。 |
| 運用向けソース | 管理用の Console と API を構築する人が選びます。リポジトリの権限、依存ソフト、DB、設定、配備が別途必要です。 |
| 未提供 | この OS と CPU の組み合わせに対応するパッケージがありません。 |

端末からも同じ操作ができます。以下はパスを通してある場合の例です。

```sh
volta-cluster apps list --distribution public
volta-cluster apps plan volta-console kamishibai
volta-cluster install volta-console kamishibai
volta-cluster apps verify volta-console kamishibai
volta-cluster apps run volta-console
```

最後の行で表示されたアドレスを同じ端末で開きます。Ctrl+C で終了してから `volta-cluster apps run kamishibai` で台本の見本を開けます。編集したファイルはブラウザーで保存してください。

### WSL Ubuntu で Platform と Index を試す

```sh
volta-cluster install --edition current volta-platform
volta-cluster apps run --edition current volta-platform --help
```

Index、MCP と17製品は実験段階の AOT 形式です。Linux x64 で [Bun 1.5.0](https://github.com/oven-sh/bun/releases/tag/bun-v1.5.0) の `bun-linux-x64.zip` が必要です。`bun-runtime` を選ぶと公式から取得し、他の場所の Bun や PATH を変更しません。

```sh
volta-cluster install bun-runtime volta-index volta-chart
volta-cluster apps run volta-index --help
volta-cluster apps run volta-chart --demo
```

## ZIP を個別に試す

[配布一覧](https://github.com/opaopa6969/opaopa6969.github.io/releases/tag/volta-apps-v0.5.0) の Assets で `app-製品ID-版-OS-CPU.zip` を選びます。下部の Source code は公開サイト用です。ダウンロード後に [SHA256SUMS](https://github.com/opaopa6969/opaopa6969.github.io/releases/download/volta-apps-v0.5.0/SHA256SUMS) と一致することを確認してから、新しいフォルダーに展開してください。Linux なら `sha256sum ファイル名`、macOS なら `shasum -a 256 ファイル名`、Windows なら `Get-FileHash ファイル名 -Algorithm SHA256` で確認できます。

例えば [Platform CLI の ZIP](https://github.com/opaopa6969/opaopa6969.github.io/releases/download/volta-apps-v0.5.0/app-volta-platform-ccd14ac-bin1-linux-any.zip) は Linux 用です。CPython 3.12 の場合、展開先で `python3.12 -B python3.12/cli/volta.pyc --help` を実行します。お使いの版に合わせて2か所の `3.12` を変更してください。その他の製品は同梱の README を参照してください。

### 旧版の取得エラーが出た場合

v0.4.0 では古い GitHub CLI が必要なオプションを使えない場合にも「配布物を取得できません」と表示されます。次の例は WSL Ubuntu の手元に新しいフォルダーを作成し、公開パッケージの Platform CLI を照合してヘルプを表示します。既存の Cluster や PATH は変わりません。CPython 3.10〜3.14 を使用してください。

```sh
(
  set -eu
  umask 077
  target="$HOME/volta-platform-ccd14ac-bin1"
  file=app-volta-platform-ccd14ac-bin1-linux-any.zip
  mkdir "$target"
  cd "$target"
  curl -qfsSL --proto '=https' --proto-redir '=https' -o "$file" "https://github.com/opaopa6969/opaopa6969.github.io/releases/download/volta-apps-v0.5.0/$file"
  echo "1d81e630a152c3c7578f89c7a518c4f33fdede5cd9e6272dd72ccbea82a0f1bc  $file" | sha256sum -c -
  python3 -m zipfile -e "$file" .
  py=$(python3 -c 'import sys; print("%d.%d" % sys.version_info[:2])')
  python3 -B "python$py/cli/volta.pyc" --help
)
```

## 製品の構成を渡す

元の端末のホームにある「新しい端末へ」から、導入済みの製品、サービス台帳の登録、稼働中の名前を別々に確認できます。台帳を使う場合は `volta-cluster ui --registry ./services.json` で指定します。「JSON を保存」で作るファイルには製品 ID だけが入ります。

CLI なら、元の端末で必要な製品を選んで構成ファイルを作ります。

```sh
volta-cluster machine export --out profile.json volta-console volta-platform volta-index kamishibai
```

新しい端末に Cluster を導入し、`profile.json` を受け取ってから、次の例を順に実行します。1行目で、この端末用の版、配布元、必要な作業、対象外の製品を確認します。2行目で対応する公開パッケージを導入します。Linux x64 で Index を選んだときは Bun も一緒に取得します。

```sh
volta-cluster machine plan --file profile.json --edition current --public-only --with-runtime
volta-cluster machine install --file profile.json --edition current --public-only --with-runtime
```

同じ OS・CPU でオフラインにする場合は、元の端末で Volta の公開 ZIP をまとめて用意できます。次の例では、未使用のファイル名とフォルダー名を指定します。

```sh
volta-cluster machine export --out pair.json volta-console kamishibai
volta-cluster machine pack --file pair.json --out ./kit
```

`kit` フォルダーを新しい端末へ渡し、次の手順で導入します。既存のインストール先からは何もコピーしません。限定配布物や公式配布の Bun と cloudflared は `pack` に含められません。

```sh
volta-cluster machine plan --file ./kit/volta-machine.json --from ./kit
volta-cluster machine install --file ./kit/volta-machine.json --from ./kit
```

<a id="service-start"></a>
## ホームで起動する（v0.7.0 以降）

「サービス」で導入済みの製品を選びます。「起動」の前に対象と入口を確認できます。端末内の Web 画面は同じ端末を使う人からも閲覧できます。管理用 URL や秘密情報は共有しないでください。

| ホームで扱えるもの | 利用条件 |
| --- | --- |
| Console、Kamishibai、WM、VCS、Yard | Windows・Linux / WSL2・macOS の x64 と ARM64 |
| Index | Linux / WSL2 x64 と Bun。登録した Web 画面を一時的な台帳に表示 |
| Volta MCP と17種のバックエンド | Linux / WSL2 x64 と Bun。標準入出力で初期化し、ツールの一覧と応答を確認 |
| 端末専用 Gateway | Linux / WSL2 x64 でユーザー・ネットワーク・PID 名前空間を利用できる環境。登録したローカル画面を同じポートで開く |

端末専用 Gateway は登録済みの `*.localhost` の画面にだけ転送します。名前を解除するとその入口は使えなくなります。Gateway を停止しても製品ごとの入口を引き続き使えます。Platform の配備用 CLI や認証、関所、Tunnel は用途に合わせて個別に設定してください。

### 端末を指定して開く場合と、負荷分散する場合

「名前とポート」に `*.node-a.example.org` と入力すると、端末名とドメインを分けて設定できます。サービス名を `console` にした例です。

- `console.node-a.localhost` はこの端末で開きます。画面に表示されるポートを付けます。
- `console.node-a.example.org` は運用 Gateway から特定の端末へ送る名前です。登録した完全な名前だけを受け付けます。
- `console.example.org` は複数の端末に分散させる共通名です。共通名を有効にし、「ノードを追加」で相手の端末名、転送ポートと重みを設定します。

**同じ製品を2台で起動しただけでは負荷分散されません。** ホームで検証した YAML を使うには、運用 Gateway から各端末に到達できる転送経路と認証を用意し、重複する経路がないことを確認して運用側で反映します。Platform 管理下のサービスは台帳の `replicas` に追加します。ホームは運用 Gateway、SSH、DNS、証明書や Tunnel を変更しません。データやセッションの同期も別途必要です。

<a id="cluster-web"></a>

### v0.9.0 以降で稼働状態に応じて振り分ける

1. Master と Worker の稼働中の本体を v0.9.0 以降に揃えます。Worker のホームで対象の Web 製品を起動して名前を登録し、「サービス」→「クラスタ連携」→「連携と稼働状況」で提供する製品と相手を確認します。
2. Master は Linux または WSL2 x64 で、名前空間を使える環境と Volta Gateway の公開パッケージが必要です。「クラスタ」から管理画面を開き、同じホームの「連携と稼働状況」で製品ごとに対象ノードと重みを選びます。承認しただけのノードは自動で追加されません。
3. まず端末内の共通名と個別名で確認します。退避、停止、通信断などで対象が外れ、許可の残る対象は回復を確認して再び使われます。全台停止時は 503、証明書を失効させた端末には再参加の手続きが必要です。

対応範囲は、選択した Web 画面の閲覧用の経路です。任意の API や管理画面は転送できません。運用側から使う場合は認証付きの経路を別に用意し、入口を停止する前にその経路を外してください。

## 起動や移行の前に

- Console は台帳編集用、Platform は管理 CLI、Index は端末内の一覧・接続表示です。これらを導入しても、既存のサーバー、利用者、DB、設定やクラスターへの参加権は移りません。
- Kamishibai の試写の人物は見本です。動画出力には別途 CPython、ライブラリ、フォント、ffmpeg などが必要です。動画に使う人物素材や音声は利用者が用意します。
- Gateway、Auth Server、関所は同梱の案内で設定と待受範囲を確認してから起動してください。外部に公開するサービスや認証の設定は個別に管理してください。
- Cloudflare Tunnel 用には `cloudflared` を選べます。[Cloudflare 公式](https://github.com/cloudflare/cloudflared/releases/tag/2026.12.2) から取得します。新しい端末でトンネルの設定を作っても、自動接続や DNS の変更はありません。
