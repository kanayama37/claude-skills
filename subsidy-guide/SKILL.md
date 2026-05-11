---
name: subsidy-guide
description: 補助金・助成金 活用ガイドのHTMLレポートを自動生成するスキル。「補助金ガイドを作って」「補助金レポートを更新して」「今使える補助金をまとめて」「助成金のHTMLを作成して」「補助金ガイドを今日の日付で出して」など、補助金・助成金に関するHTMLレポートの作成・更新依頼があれば必ずこのスキルを使う。現在日付を基準に期限切れを除外し、申請可能なものだけをライトモードHTMLレポートとして出力する。有限会社システムプラン エクセレンス専用。
---

# 補助金・助成金 活用ガイド 自動生成スキル

現在日付を基準に申請可能な補助金・助成金を自動選別し、`補助金活用ガイド_YYYY-MM.html` を生成する。

## Step 1: 準備

1. `date` コマンドで今日の日付を確認する（`TODAY`）
2. `references/subsidies.json` を読み込む
3. `assets/style.css` を読み込む（HTMLに埋め込む）

## Step 2: 補助金の絞り込み

各補助金の `deadline_type` と `deadline_iso` で判定：

| deadline_type | 判定ルール |
|---|---|
| `"date"` | `deadline_iso < TODAY` なら **除外** |
| `"annual"` | 常に **含める** |
| `"fiscal"` | `fiscal_year` が今年度なら **含める**（例：2026年度＝2026-04〜2027-03） |
| `"tbd"` | 常に **含める**（未確定のため保留） |

補助金が `extra_deadline` を持つ場合、それも `deadline_iso < TODAY` なら note に「締切済」と表示。

**緊急度の計算**（TODAY から `deadline_iso` までの日数）：
- 30日以内 → `urgent_level: 1`（赤バッジ）
- 60日以内 → `urgent_level: 2`（オレンジバッジ）
- 90日以内 → `urgent_level: 3`（アンバーバッジ）
- それ以降 or 通年 → 緊急対応セクションには表示しない

## Step 3: HTMLレポートの生成

`assets/style.css` を `<style>` タグに埋め込み、以下のセクション構成でHTMLを生成する。

### ヘッダー・ナビゲーション
- タイトル: 「補助金活用ガイド YYYY年MM月版」
- ナビリンク: ガントチャート / 緊急対応 / 自社活用 / 顧客提案 / 一覧表

### ヒーロー
- 大見出し: 「補助金を**戦略的に**活用する」
- 生成日付: 「YYYY年MM月DD日 生成」を明示
- 統計カード4枚: 緊急件数（30日以内）/ 自社活用件数 / 顧客提案件数 / 年間申請可能総額目安

### ガントチャート
- 期間: TODAY の月〜TODAY+9ヶ月（10ヶ月表示）
- 除外済み補助金はチャートにも出さない
- TODAY 線を正確な位置に描画
- バーの色は `gantt_color` を使用
- JavaScript で動的描画（既存HTMLのガント実装を参考に）

### 緊急対応アクション
- `urgent_level` 1〜3 の補助金のみ表示
- 残り日数を計算して表示（例:「15日後」）
- 優先度順（lv1→lv2→lv3）
- `url` があれば カード下部に `<a class="urgent-link" href="{url}" target="_blank" rel="noopener">公式サイト ↗</a>` を表示

### 自社活用補助金
- `type == "jisha"` または `type == "both"` の補助金をカード表示
- 優先度順（saikoh→taka→naka→hiku）
- カード末尾に `.card-links` ブロックを出力：
  - `url` がある場合 → `<a class="btn-link btn-link-info" href="{url}" target="_blank" rel="noopener">公式サイト ↗</a>`
  - `apply_url` がある場合 → `<a class="btn-link btn-link-apply" href="{apply_url}" target="_blank" rel="noopener">jGrants 申請 ↗</a>`

### 顧客提案用補助金
- `type == "kokyaku"` または `type == "both"` の補助金をカード表示
- 自社活用と同様にカード末尾に `.card-links` ブロックを出力

### 一覧表
- 全補助金のサマリーテーブル（自社活用 / 顧客提案 の2ブロック）
- 補助金名（`.name` セル）に `url` があれば `<a class="tbl-link" href="{url}" target="_blank" rel="noopener">{name} ↗</a>` としてリンク化

## Step 4: ファイル保存

- ファイル名: `補助金活用ガイド_YYYY-MM.html`（例: `補助金活用ガイド_2026-06.html`）
- 保存先: `/mnt/e/E_SOURCE/cc-company/`
- 完成後、ファイルパスを通知する

## デザイン注意事項

- ライトモード（白背景・ダーク文字）固定
- フォント: Noto Sans JP 18px、Space Mono（数値）、Kaisei Decol（見出し）
- アクセントカラー: ゴールド系（`--gold: #8c6010`、`--gold2: #a8740e`）
- カード hover: `box-shadow: 0 8px 32px rgba(0,0,0,.12)`
- 生成日付はヒーロー部分に目立つよう表示すること

## データ更新について

補助金データは `references/subsidies.json` に集約。
毎年度の更新は subsidies.json の編集のみで対応できる。
新たな補助金を追加する場合は同形式でオブジェクトを追加する。

各補助金のリンクフィールド：
- `url` : 制度概要・公式情報ページ（必須）
- `apply_url` : 申請ポータル（jGrants等）。ない場合は `null`
