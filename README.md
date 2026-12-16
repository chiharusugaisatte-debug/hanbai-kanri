# 販売管理

幸手スプリングの販売管理（JDL 販売管理のかわり）です。

- 開く場所：https://chiharusugaisatte-debug.github.io/hanbai-kanri/
- ログインして使います。データはインターネット上の置き場（Supabase）に保存され、どのパソコンでも同じデータが見えます。
- 念のため、月に1回は「控え（バックアップ）」でファイルに保存してください。

---

## ファイルは1つだけ

`index.html` に、画面の見た目もプログラムも全部入っています。
Claudeに直してもらうときは、このファイルを丸ごと渡します。

ファイルの中の目印（Claudeに「〇〇のところを直して」と伝えるときに使えます）：

| 直したいもの | ファイルの中の目印 |
|---|---|
| 色・文字の大きさ・見た目 | `<style>` の中。「紺」は `[data-theme=a]`、「大きい文字」は `[data-theme=b]`（一番下の「新デザイン」の所） |
| 左のメニューの並び | `const MENU` |
| 売上伝票の画面 | `VIEWS.slip` |
| 伝票発行（納品書・受領書の印刷） | `VIEWS.issue` と `slipDoc` |
| 入金伝票の画面 | `VIEWS.pay` |
| 売掛表（A4横の印刷も） | `VIEWS.ar` `arCalc` `arPrint` |
| 銀行CSVの取り込み（入金伝票を作る） | `bankParse` `bankBox` `bankSave` |
| 振替伝票の印刷（コクヨ テ-10 に重ねて印字） | `fdBox` `fdPage` `FDG`（線の位置 mm） |
| 請求書の発行・計算 | `VIEWS.bill` と `calcInvoice` |
| 請求書の印刷の形 | `invDoc` |
| 得意先・商品の登録 | `VIEWS.master` と `custForm` |
| CSVの取り込み | `VIEWS.import` と `impRecords` |
| 消費税の端数 | `taxRound` |

---

## Claudeで直すときの手順

1. GitHubでこの置き場を開き、`index.html` を開く → 右上の「…」→「Download」で保存する
2. 会社のClaudeで新しい会話を開き、保存した `index.html` を添付して、直したいことを書く
   - 例：「売上伝票の画面で、摘要の欄をもっと広くして。ほかは変えないで。直したファイルを丸ごと出して」
3. Claudeが出した新しいファイルを、自分のパソコンのブラウザで開いて、動きを確かめる
   - 伝票を1枚入れる → 請求書を発行する → 売掛帳の残高と請求額が同じか、までを見る
4. よければGitHubで `index.html` を開き、鉛筆のマーク（Edit）→ 中身を全部入れかえ → 「Commit changes」
   - 数分で、上のURLの画面が新しくなります

### 気をつけること

- **一度に直すのは1つずつ。** 何か所もまとめて頼むと、どこで壊れたかわからなくなります。
- **計算の部分（`calcInvoice` `taxRound` `balanceAt`）を直したら、必ず数字を確かめる。** 請求額と売掛帳の残高がずれていないか。
- うまく動かなくなったら、GitHubの「History（履歴）」から前の版に戻せます。わからないときは、導入を手伝っている担当者に連絡してください。
- 取引先の名前・金額など、本物のデータをClaudeやGitHubに貼らないでください（この置き場は、URLを知っている人なら誰でも見られます）。

---

## 今できていないこと（相談中）

- 見積書・受注伝票・売上分析・会計連動・次期繰越（画面は「準備中」）
- 請求書の自動メール送信と、相手の会社の受け取り承認（インターネット上の仕組みが必要）

---

## アプリとして入れる

- パソコン（Chrome）：上のURLを開く → アドレス欄の右の「インストール」マーク →「インストール」
- iPhone（Safari）：URLを開く → 共有ボタン →「ホーム画面に追加」
- Android（Chrome）：URLを開く → 右上の「︙」→「ホーム画面に追加」

## ログインと共有（設定済み）

1. Supabase（https://supabase.com）で無料の置き場（プロジェクト）を作る（幸手スプリングの名義）
2. 「SQL Editor」に `supabase_setup.sql` の中身を貼って「Run」
3. 「Authentication」→「Sign In / Providers」で、だれでも登録できる設定（Allow new users to sign up）を切る
4. 「Authentication」→「Users」→「Add user」で、使う人を一人ずつ作る（メールアドレスとパスワード）
5. 「Project Settings」→「API」の「Project URL」と「anon public」キーを、`index.html` の `const CLOUD = { url:'', key:'' }` に入れる
