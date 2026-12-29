---
layout: volta
title: Volta Cluster | 複数のマシンを、ひとつのチームに。
description: Windows、WSL2、macOS、Linux のマシンをつないで、GPU の空き状況や AI エージェントの進捗、サービスの稼働を管理。インストール前にブラウザーで操作例を試せます。
release: v0.11.0
lang: ja
---

<section class="install section" id="install" aria-labelledby="install-title">
<div class="wrap">
  <div class="section-head">
    <p class="eyebrow" lang="en">Get started</p>
    <h2 id="install-title">まずは、1 台で始める。</h2>
    <p id="volta-cluster-{{ page.release | remove: '.' }}">Volta Cluster {{ page.release }} の導入に GitHub へのログイン、トークン、GitHub CLI、管理者権限は不要です。</p>
  </div>
  <div class="setup">
    <template id="copy-action"><button type="button" class="copy">{% include volta-icon.html name="copy" %}コピー</button></template>
    <nav class="platform-nav" aria-label="導入先の OS" hidden>
      <a href="#wsl-ubuntulinuxmacos">{% include volta-icon.html name="terminal" %}WSL・Linux・macOS</a>
      <a href="#windows-powershell">{% include volta-icon.html name="windows" %}Windows</a>
    </nav>
    <div class="commands" markdown="1">

### WSL Ubuntu・Linux・macOS
{: id="wsl-ubuntulinuxmacos" }

WSL では Ubuntu のターミナルを開きます。1 行目で本体を導入し、成功したら 2 行目でホームを開きます。

```sh
curl -qfsSL https://opaopa6969.github.io/volta-cluster/install.sh | sh
"$HOME/.local/bin/volta-cluster" ui
```

</div>
    <div class="commands" markdown="1">

### Windows PowerShell
{: id="windows-powershell" }

Windows では PowerShell を開きます。1 行目で本体を導入し、成功したら 2 行目でホームを開きます。

```powershell
& ([scriptblock]::Create((Invoke-RestMethod 'https://opaopa6969.github.io/volta-cluster/install.ps1')))
& "$env:LOCALAPPDATA\Programs\volta-cluster\volta-cluster.exe" ui
```

</div>
    <p class="after-install">表示された管理用 URL を同じ端末のブラウザーで開き、右上の「図解ツアー」から始めてください。<strong>この URL は共有しないでください。</strong>終了はターミナルで <kbd>Ctrl+C</kbd> です。</p>
    <p class="setup-note">導入するのは本体だけです。常駐化、PATH の設定、クラスタへの参加や外部公開は行いません。</p>
  </div>
  <div class="verify">
    <a href="#手元にファイルを用意する">スクリプトと SHA-256 の確認・オフライン導入 {% include volta-icon.html name="right" %}</a>
  </div>
</div>
</section>

<details class="manual wrap" id="guide" markdown="1">
<summary>{% include volta-icon.html name="book" %} 導入・更新ガイド</summary>

<nav aria-label="ガイドの目次">
  <a href="#install">インストール</a>
  <a href="#まず何を試すか">初めての操作</a>
  <a href="#更新する">本体の更新</a>
  <a href="#追加製品と認証">追加製品と認証</a>
  <a href="#クラスタの状態を見て操作する">クラスタに参加</a>
  <a href="#ssh-で一時的につなぐ">SSH 専用鍵</a>
  <a href="#新しい端末へ移す">新しい端末</a>
  <a href="#tunnel-の設定を作る">Tunnel 設定</a>
</nav>

<div class="prose" markdown="1">


## まず何を試すか
{: id="まず何を試すか" }

初めての方は、ホームの **「図解ツアー」→「やりたいことから探す」** を開きます。例えば「別のマシンを仲間にしたい」を選ぶと、必要な設定と確認方法を順番に読めます。追加製品や AI の契約は不要です。

### やりたいことから設定を探す
{: id="やりたいことから設定を探す" }

ホームの **「設定ヘルプ」** で、例えば「GPU」を検索します。必要な設定、なぜ必要か、確認方法と戻し方が読めます。必要な製品を選択して「導入内容を確認」まで進めても、導入の確定までは変更しません。端末でも `volta-cluster assist --purpose gpu` を使えます。

質問文から探したい場合だけ「AI に質問を送る」を選べます。手元の Codex CLI で入力した質問を送るため、秘密や招待は書かないでください。AI は同梱の案内から候補を選びます。端末の操作や製品の追加は行いません。

### サービスと認証の経路を図で確認する
{: id="サービスと認証の経路を図で確認する" }

「サービス」→「Gateway 設定」→「経路と認証の図」で、Volta MCP への入口、Auth Server との確認、呼び出す先の違いを例で確認できます。Web、MCP、関所の管理画面向けに認証付きの追加案も作れます。例を表示するだけでは実際の構成は変わりません。

手元の台帳を読む場合は `volta-cluster ui --registry ./services.json` のように明示します。経路の設定と接続確認の記録は区別して表示します。保存した図や一覧にはサービス名などが残るので、共有先を選んでください。

### 統括に相談する
{: id="統括に相談する" }

担当が 0 件のスペースで初めて相談する手順です。

1. 手元のホームで **「統括」→「準備を確認」** を押します。Volta Index は不要です。ここでは AI を呼び出しません。
2. 相談には、このホームを起動したユーザーの Codex CLI とログインを使います。未導入・未ログインの場合は「Codex の導入とログイン」を開きます。WSL でホームを開いた場合は WSL の中で準備します。
3. 例を選び、質問を編集して **「AI に相談する」** を押します。担当が 0 件の間は、今回の質問だけで案内を受けられます。端末操作は行いません。秘密や接続先は入力しないでください。相談や担当への指示には AI の利用料がかかる場合があります。

進行中の案件は「＋ 担当を登録」で選び、まずは「閲覧のみ」で報告を確認します。担当の登録後は「送信 →」で質問します。質問に加えて担当の報告や題名なども統括用のモデルに渡るため、一緒に共有できる案件だけ登録してください。新規の案件は、Worker 側で作業場所と起動を許可してから、所有者が Master の手元のホームで「新しい担当を開く」を選びます。実行先は自動選択と端末指定ができ、候補と権限を確かめてから起動します。

## 更新する
{: id="更新する" }

### ホームで本体を更新する（v0.6.0 以降）
{: id="ホームで本体を更新するv060-以降" }

1. ホームの **「本体更新」→「更新を確認」** を押します。起動時に自動で更新を確認することはありません。右上の「再照合」は製品とクラスタの状態確認に使います。
2. 起動中の版と公開安定版、容量、退避名を確認し、「v… に更新」を押します。「見送る」で取り消せます。配布情報の署名と本体の SHA-256、OS、CPU を照合してから入れ替えます。
3. **v0.8.0 以降からの更新では、同じタブで新版のホームが開きます。** 保存前の作業を済ませ、端末は開いたままにします。ホームから起動した Master、デモ、サービス、専用 Gateway がある場合は、終了対象を確認して「終了して更新」を押します。切り替えに成功すると一覧のものが終了します。必要なものは手動で再開してください。

**v0.6.0・v0.7.0 からは、今回だけ手動で開き直します。** 作業が終わったら端末で Ctrl+C を押し、同じオプションでホームを起動します。ここから起動した Master やデモなども終了します。

v0.8.0 以降は新版の起動や初期確認に失敗すると、使用中のホームを残して本体も旧版に戻します。復元したことを確認し、原因を解消してから再試行してください。他の処理でファイルが変わった場合など、復元できないときは上書きせずお知らせします。切り替え完了後の障害や電源断は自動復元の対象外です。

本体の隣に旧版を残します。v0.10.0 から更新する場合は `volta-cluster.v0.10.0`（Windows は `volta-cluster.v0.10.0.exe`）です。v0.9.0 など以前の版も、それぞれの版名で退避します。同名の退避先があると更新を中止します。導入した製品、設定、認証情報は変わりません。

**別の端末や常駐中のプロセスは個別に更新してください。** 作業を終えたら、ホームや各端末の `serve` を同じ起動オプションで開き直します。Master、Worker、管理用 CLI を v0.11.0 に揃えてから、新しい担当の起動や資源を予約する依頼を使います。

`job plan` で資源割り当ての HTTP 404 が表示された場合は、起動中の Master の版を確認します。`volta-cluster version` に表示されるのは、いま実行したファイルの版です。更新後に常駐プロセスを再起動してから、管理画面で各端末の最終報告時刻と空き容量を確認してください。

**SSH 専用鍵を使っている場合** は、未対応の版へ戻す前に別の管理経路を確保し、専用鍵を取り消します。下の「SSH で一時的につなぐ」にある手順で、両端の登録状況を確認してください。

**旧版に戻す前に、設定の互換性を確認してください。** 資源予約や Worker の `job_agents` の設定、中継の登録、Master の引き継ぎ構成への移行を行った後は、以前の版で読めない記録が残ることがあります。中継を外しても記録が残る場合があります。鍵・設定や台帳を巻き戻さず、対応版で復旧してください。

オフラインでは、下記の公開リリースから同じ版の `stable.json` と OS・CPU に合う実行ファイルを同じフォルダーに入れ、`volta-cluster ui --from DIR` の `DIR` にそのフォルダーを指定します。外部に接続せず手元の版と照合します。

### 初回だけコマンドで更新する（v0.5.0 以前）
{: id="初回だけコマンドで更新するv050-以前" }

v0.1.0、v0.2.0、v0.3.0、v0.4.0、v0.5.0 には本体更新ボタンがありません。作業を終えてから実行中の Volta Cluster を閉じ、次のいずれかを実行します。既知の旧版は同じフォルダーにバージョン名付きで退避します。不明な実行ファイルは上書きしません。

```sh
curl -qfsSL https://opaopa6969.github.io/volta-cluster/install.sh | sh -s -- --upgrade
```

```powershell
& ([scriptblock]::Create((Invoke-RestMethod 'https://opaopa6969.github.io/volta-cluster/install.ps1'))) -Upgrade
```

## 手元にファイルを用意する
{: id="手元にファイルを用意する" }

[公開リリース v0.11.0](https://github.com/opaopa6969/opaopa6969.github.io/releases/tag/volta-cluster-v0.11.0) から下の表の2点を同じフォルダーに保存します。Intel / AMD の一般的な PC は x64、Apple Silicon は ARM64 を選びます。リリース下部にある Source code は公開サイト用で、導入には使いません。

| 環境 | インストーラー | x64 用 | ARM64 用 |
| --- | --- | --- | --- |
| WSL・Linux | `install.sh` | `volta-cluster-linux-amd64` | `volta-cluster-linux-arm64` |
| macOS | `install.sh` | `volta-cluster-darwin-amd64` | `volta-cluster-darwin-arm64` |
| Windows | `install.ps1` | `volta-cluster-windows-amd64.exe` | `volta-cluster-windows-arm64.exe` |

保存したフォルダーで `sh ./install.sh --from .` または `.\install.ps1 -From .` を実行します。通信は発生しません。取得元と内容を確認してから、お使いの端末で許可されたスクリプトを実行してください。

[シェル版](https://github.com/opaopa6969/opaopa6969.github.io/blob/master/volta-cluster/install.sh) と [PowerShell 版](https://github.com/opaopa6969/opaopa6969.github.io/blob/master/volta-cluster/install.ps1) はどちらも、本体の SHA-256 をスクリプト内の固定値と照合します。[ファイル別の SHA-256](https://github.com/opaopa6969/opaopa6969.github.io/releases/download/volta-cluster-v0.11.0/SHA256SUMS) から手元でも確認できます。照合に失敗したら実行を中止し、同じ版を取り直してください。

## 追加製品と認証
{: id="追加製品と認証" }

**[Console、Platform、Index、Kamishibai など28製品の選び方と対応 OS](apps/)** を確認し、「追加製品」で取得条件を選びます。**「公開」はログイン不要、「限定」は配布元の閲覧権限が必要**です。Bun と cloudflared は必要なときだけ各公式の配布元から取得します。管理用の Console と API を自分で構築するには、別に「運用向けソースの準備」を使います。

「製品を選ぶ」で **「全選択」** を押すと、未導入でこの端末に対応する製品だけが選ばれます。絞り込み中は「表示中を全選択」「表示中を解除」が使えます。「すべて解除」は非表示の選択も消します。取得は導入内容を確認してから始まります。

### 導入した製品を起動する
{: id="導入した製品を起動する" }

1. ホームで「サービスを開く」または「サービス」を押します。最初は **「Web 画面」→ Console または Kamishibai →「起動」→「開く」** を試してください。まとめて起動したいときは「すべて選択」を使えます。
2. 「名前とポート」で端末名を `node-a` にすると、Console の既定の入口は `http://console.node-a.localhost:18480/` です。開けない場合は「IP で直接開く」を使います。Linux / WSL2 x64 で条件を満たせば「Gateway を起動」で複数の画面を同じポートにまとめられます。
3. 「稼働を確認」で応答を確かめます。「登録を解除」した画面は IP で直接開けます。製品を終了するには「停止」を押します。

**導入だけで起動する製品はありません。** ブラウザーを閉じても、ホームを実行中はサービスが動き続けます。端末で Ctrl+C を押すと、そのホームから起動した製品も終了します。[起動できる製品と負荷分散の準備](apps/#service-start) を確認してください。図解ツアーの第7章でも手順を試せます。

### WSL Ubuntu で Platform を試す
{: id="wsl-ubuntu-で-platform-を試す" }

v0.4.0 で「配布物を取得できません」と表示された場合は、先に本体を [更新](#更新する) してください。新しいカタログでは、Linux / WSL2 の CPython 3.10〜3.14 で次の手順を使えます。

```sh
"$HOME/.local/bin/volta-cluster" version
"$HOME/.local/bin/volta-cluster" install --edition current volta-platform
"$HOME/.local/bin/volta-cluster" apps run --edition current volta-platform --help
```

導入で既存のサービスを起動・停止することはありません。配備の操作には別に設定と権限が必要です。

## クラスタの状態を見て操作する
{: id="クラスタの状態を見て操作する" }

**同じ LAN で 2 台をつなぐとき**は、まず両方に本体を導入します。1 台目を管理役の Master、2 台目を実行役の Worker にします。探索プールは任意です。

1. **最初の 1 台**でホームの「クラスタ」→「別の端末とつなぐ」を開きます。Worker から届くアドレスを確認して「手順を表示」を押し、表示されたコマンドで新しい Master を起動して端末 1 台分の招待を発行します。
2. **参加する端末**にだけ、安全な方法で招待を渡します。Master の指紋を別の連絡手段で照合し、Worker から参加を申請します。招待ファイルには一時的な秘密が入っているので、共有リポジトリには置かないでください。
3. **Master 側**で、Worker の画面に表示された 64 桁の指紋と申請の指紋を照合して承認します。Worker を起動し、管理画面の「ノード一覧」で接続状態と最終報告時刻の更新を確認します。

実機を用意する前に試すなら、ホームの「デモを起動する」を選んでください。手元の 1 台で 2 拠点の管理画面を開き、依頼のやりとりやエージェントの会話を試せます。

### 参加後にできること
{: id="after-joining" }

- **稼働中のノードに振り分ける**　「サービス」→「クラスタ連携」で、Worker が提供する製品と Master が使う転送先を選びます。停止・失効した対象は転送から外れます。[必要な環境と設定手順](apps/#cluster-web) を確認してください。
- **プールに掲載する**　「クラスタ」で対象の Master の「プール掲載」を押し、管理者から受け取った登録用ファイルと掲載先を確認します。検索には別の検索用ファイルが必要です。参加には招待と承認が必要です。
- **外出先から操作する**　運用者が設定した専用の HTTPS 入口がある場合は、指定された本人がログインし、上部の操作先を確認します。「クラスタ」から常駐 Master の管理画面を開けます。端末の管理用 URL は共有しないでください。導入や通常のホームの起動だけでは外部から接続できません。

「図解ツアー」は章ごとにも読めます。第1章で製品の違いを、第8章で遠隔操作と非公開プールの権限を、図と音声で確認できます。

### SSH で一時的につなぐ
{: id="ssh-で一時的につなぐ" }

#### 管理ログインがまだない場合
{: id="管理ログインがまだない場合" }

両端で **v0.11.0 以降** を使います。ホームの図解ツアーで「ssh pair」を検索し、**「SSH の初回登録を練習」** で試せます。練習中は実際の鍵を作成しません。

送信側を A、受け手を B とします。A が Worker、B が Master であれば、参加には A → B の片方向だけで十分です。逆方向も使う場合は、A と B を入れ替えて別々に鍵を作り、受け手がそれぞれ承認します。片方を取り消しても逆方向は残ります。

1. B で `volta-cluster ssh pair --help` を開きます。B に既存の SSH 待受が必要です。Windows では Linux 側の WSL を受け手にできます。Windows ネイティブは送信側のみです。
2. B が `offer` で10分間の案内を発行します。既定の `check` は専用鍵の認証確認だけです。Master へ接続する場合は、最初から `--purpose master` で対象を指定します。
3. A は受け取った案内を `inspect` で開き、B の画面と接続方向、アカウント、接続先、指紋、用途、期限、案内の照合値を確認します。`request` で新しい専用鍵を作り、公開申請だけを B に渡します。
4. B は `stage` で申請を受け取り、`review` の表示と A の画面を別の手段で照合します。**申請の照合値は案内とは別の64桁です。** 対象と値が一致した場合だけ、B の端末で `approve` を実行します。
5. A が `finish` で専用鍵による接続を確認します。承認前は B の `volta-cluster ssh pair list` で番号を確認し、`volta-cluster ssh pair cancel --id '登録番号' --confirm` で取り消せます。承認後の確認と撤去は下記の `check`・`remove`・`revoke` を使います。

登録だけでは一般のログイン、任意の転送やクラスタ参加は許可されません。申請には端末や接続先の情報を含むため、公開や Git への登録は避けてください。

#### 管理ログインがある場合
{: id="管理ログインがある場合" }

すでに SSH ホスト鍵を照合して管理ログインできる場合は、Worker の手元で `volta-cluster ssh plan --host station` を実行します。`station` は実際の接続先に置き換え、相手で特定のスペースを使う場合は `--remote-space fleet` のように追加します。受け手は Linux・WSL・macOS の標準保存先で、127.0.0.1 に待ち受ける Master が対象です。Windows は送信側のみです。

1. 接続先と Master 指紋を別の手段で照合して、表示された `ssh register` の案を実行します。秘密鍵は送信側に残り、固定の Master への接続と確認に使える期限付きの公開鍵を自動で登録します。
2. 登録名が `lab` なら、`volta-cluster ssh check --name lab` で確認し、`volta-cluster ssh link --name lab` を起動します。その間だけ手元の `https://127.0.0.1:18444` から Master に接続できます。初回の招待と Worker の承認は別途必要です。
3. 終了時は別の管理経路を確保して Ctrl+C で停止します。送信側の `volta-cluster ssh list` と受け手の `volta-cluster ssh list --incoming` で登録番号と状態を確認し、送信側で `volta-cluster ssh revoke --name lab --confirm` を実行します。緊急時は受け手で `volta-cluster ssh remove --id '登録番号' --confirm` を使えます。

登録の既定は24時間、最長7日です。SSH サーバーやファイアウォールの設定は変更しません。詳しくは `volta-cluster ssh --help` とホームの「図解ツアー」を参照してください。

## 新しい端末へ移す
{: id="新しい端末へ移す" }

1. 元の端末で `ui` を開き、「新しい端末へ」で引き継ぎたい製品を選び、「JSON を保存」を押します。Linux / WSL2 では「稼働を観測」も使えます。観測は名前の一致で、正常に応答できることまでは確認しません。
2. 新しい端末に Cluster を入れて「新しい端末へ」→「新しい端末で確認」を開きます。保存した JSON を読み込み、配布元と OS、必要な実行環境を確認します。
3. 「追加製品で … 件を確認」から選択を見直して導入します。ファイルに含まれるのは製品 ID だけです。既存の台帳、データ、アカウントや認証情報は別途用意してください。

端末からの例も [追加製品の案内](apps/#製品の構成を渡す) にあります。右上の「図解ツアー」第1章で、引き継ぐ内容を音声と図で確認できます。

## Tunnel の設定を作る
{: id="tunnel-の設定を作る" }

Master の管理画面で「Tunnel 計画」を開き、「例を試す」で拠点ごとの経路や停止時の影響を確認できます。「設定を作る」では、ローカル管理の既存 Tunnel について各コネクタ用の YAML を作成します。鍵の中身は入力しません。接続や DNS の変更は個別に管理してください。図解ツアー第5章で説明しています。

クラスタに参加するときは、運用者の招待と承認が必要です。本体をダウンロードしても管理権限は付与されません。

[同梱ソフトウェアと教材のクレジット](https://github.com/opaopa6969/opaopa6969.github.io/releases/download/volta-cluster-v0.11.0/NOTICES.txt)

</div>
</details>
