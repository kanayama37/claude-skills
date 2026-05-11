---
name: company-report
description: >
  Researches a company using web search and generates a polished HTML report. Use this skill
  whenever the user asks to "research a company", "create a company report", "look up information
  about [company name]", "make a report on [company]", "企業レポート", "会社調査", "会社についてまとめて",
  or any request to gather and present comprehensive company information. Even if the user just
  names a company and asks for an overview or summary, use this skill. Always trigger this skill
  proactively when company research or reporting is involved — do not try to handle it without
  the skill's structured workflow.
---

# Company Research & HTML Report Skill

This skill guides you through a structured, multi-phase workflow:

1. **Research** — Web search until you have comprehensive coverage
2. **Propose structure** — Draft a report outline and confirm with the user
3. **Generate HTML** — Build a polished, visually rich report
4. **Open it** — Launch the report in the user's browser

---

## Phase 1: Understand the Target

If the user hasn't specified the company, ask:
> "どの会社についてレポートを作成しますか？（社名を教えてください）"

If they have specified it, confirm the full company name and proceed immediately.

---

## Phase 2: Web Research

Search systematically. The goal is to gather enough material across all major angles so the HTML report feels substantive and credible. Run these searches (adapt the company name in each):

1. `[Company] 概要 事業内容` — or `[Company] overview business description`
2. `[Company] 財務 売上 業績` — or `[Company] revenue financials annual results`
3. `[Company] 製品 サービス` — or `[Company] products services portfolio`
4. `[Company] 経営陣 CEO 代表取締役` — or `[Company] leadership CEO management`
5. `[Company] 最新ニュース 2024 2025` — or `[Company] latest news 2024 2025`
6. `[Company] 競合 業界` — or `[Company] competitors industry landscape`
7. `[Company] 課題 リスク 問題` — or `[Company] challenges risks issues`

**Stopping criterion**: Continue until you have concrete data in at least 5 of the 7 areas above. If a search returns little, try a rephrasing before moving on. Don't invent data — note gaps honestly in the report.

Record key facts as you go (numbers, names, dates) so you don't have to re-search later.

---

## Phase 3: Propose Report Structure

Based on what you found, draft a report outline. Present it clearly to the user like this:

```
以下の構成でレポートを作成しようと思います。いかがでしょうか？

1. エグゼクティブサマリー
2. 会社概要（設立・本社・従業員数・業種）
3. 主要製品・サービス
4. 財務ハイライト（売上・利益・成長率）
5. 経営陣
6. 最新動向・ニュース
7. 競合・業界ポジション
8. 課題とリスク
9. 総評・見通し

変更したい項目があればお知らせください。この構成でよろしければ「OK」とお答えください。
```

Adapt the sections to match what you actually found. If you have strong financial data, include a financial section. If leadership info is scarce, you can merge or drop that section. The outline should reflect the research, not a fixed template.

**Wait for user confirmation before proceeding.**

---

## Phase 4: Generate the HTML Report

Once the user approves the structure, generate a single self-contained HTML file.

### File naming and location
Save to the current working directory as: `[CompanyName]_report.html`
(Use ASCII-safe filename if the company name has special characters, e.g., `Toyota_report.html`)

### Design requirements

The HTML must be **self-contained** (no external CDN dependencies at runtime — embed any CSS/JS inline or use data URIs). Design it to look like a professional analyst report:

- **Color scheme**: A clean, modern palette — dark navy header, white body, subtle accent color for section headings. Avoid generic gray.
- **Typography**: System fonts (`-apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif`). Use font sizes and weights intentionally.
- **Layout**: Single-page with a sticky top navigation bar linking to each section (anchor links). Content in a centered max-width container (~900px).
- **Data presentation**: Key numbers (revenue, employee count, founding year) in prominent stat cards near the top. Use `<table>` for structured data like financials or product comparisons.
- **Visual rhythm**: Section dividers, subtle background shading on alternating sections, and whitespace that lets the content breathe.

### HTML structure template

```html
<!DOCTYPE html>
<html lang="ja">
<head>
  <meta charset="UTF-8">
  <title>[Company] 企業レポート</title>
  <style>
    /* Embed all styles here — no external stylesheets */
  </style>
</head>
<body>
  <header><!-- Company name, logo placeholder, report date --></header>
  <nav><!-- Sticky nav with anchor links to each section --></nav>
  <main>
    <section id="summary"><!-- Executive summary --></section>
    <section id="overview"><!-- Company overview with stat cards --></section>
    <!-- ... remaining sections ... -->
  </main>
  <footer><!-- Data sources, generation date --></footer>
</body>
</html>
```

### Content rules
- Use the actual data from your research. Quote sources briefly (e.g., "出典: 公式IR資料 2024年").
- If data for a section was not found, write a short honest note: "公開情報からは詳細を確認できませんでした。" — don't pad with vague filler.
- For financial data, use a simple table. Don't hallucinate numbers.
- The executive summary should be a 3–5 sentence synthesis in plain language.

---

## Phase 5: Open the Report

After writing the file, open it in the user's default browser:

```bash
# Linux/WSL
xdg-open [filename].html 2>/dev/null || wslview [filename].html 2>/dev/null || echo "ファイルを保存しました: $(pwd)/[filename].html"

# macOS
open [filename].html

# Windows (if applicable)
start [filename].html
```

Then tell the user:
> "レポートを作成しました: `[filename].html`
> ブラウザで開きました。追加や修正があればお知らせください。"

---

## Tips

- **Language**: Match the user's language. If they wrote in Japanese, keep all conversation and the report in Japanese. If they wrote in English, default to English.
- **Don't over-search**: 7–10 targeted searches is usually enough. More searches don't automatically mean better quality.
- **Be honest about gaps**: A credible report notes what couldn't be verified. Hallucinated financial numbers destroy trust.
- **The structure conversation is real**: The user may genuinely want to change the outline. Listen to their edits, don't just acknowledge and ignore them.
