---
name: supabase-backup
description: SupabaseデータベースのバックアップをWSL2環境でpg_dumpを使って取得し、Windowsのダウンロードフォルダに保存するスキル。初回セットアップ（pg_dumpインストール・cronジョブ登録）も自動で行う。「バックアップを取って」「Supabaseをバックアップ」「/supabase-backup」と言われたら必ずこのスキルを使う。
---

# Supabase バックアップスキル

## 環境情報
- OS: WSL2 (Ubuntu)
- DB Host: db.wlqceyqpuniebfkknefk.supabase.co
- DB User: postgres / DB Name: postgres / Port: 5432
- 保存先: `/mnt/c/Users/M_Kanayama/Downloads/supabase-backup/`
- パスワード保存先: `~/.supabase_backup.env`（chmod 600）
- cronログ: `~/supabase_backup.log`

---

## 実行フロー

### STEP 1: セットアップ確認

以下を順番にBashで確認・実行する。

#### pg_dumpの確認とインストール
```bash
which pg_dump || sudo apt-get install -y postgresql-client
```

#### 保存先フォルダの作成
```bash
mkdir -p /mnt/c/Users/M_Kanayama/Downloads/supabase-backup/
```

#### パスワードファイルの確認
```bash
cat ~/.supabase_backup.env 2>/dev/null
```
- ファイルが存在しない、または空の場合 → ユーザーにDBパスワードを確認して保存する
- パスワードの確認方法: Supabaseダッシュボード → Settings → Database → Database password
- 保存コマンド:
```bash
echo 'DB_PASSWORD=ここにパスワード' > ~/.supabase_backup.env
chmod 600 ~/.supabase_backup.env
```

#### cronジョブの確認と登録
```bash
crontab -l 2>/dev/null | grep supabase_backup
```
- 登録されていない場合は以下のcronを追加する（毎日午前3時）:
```bash
(crontab -l 2>/dev/null; echo "0 3 * * * /home/mk/.claude/skills/supabase-backup/scripts/backup.sh >> ~/supabase_backup.log 2>&1") | crontab -
```

---

### STEP 2: バックアップ実行

セットアップ完了後、即時バックアップを実行する。

```bash
/home/mk/.claude/skills/supabase-backup/scripts/backup.sh
```

スクリプトが存在しない場合は先にSKILL.mdの「スクリプト生成」セクションを参照して作成すること。

---

### STEP 3: 結果報告

バックアップ完了後、以下を報告する：
- 保存されたファイル名とパス
- ファイルサイズ
- 保存先フォルダの現在のバックアップ一覧（件数）
- 次回自動実行の予定（cronが設定されている場合）

---

## スクリプト生成

`scripts/backup.sh` が存在しない場合、以下の内容で作成してから実行する：

```bash
cat > /home/mk/.claude/skills/supabase-backup/scripts/backup.sh << 'EOF'
#!/bin/bash
set -e

# 設定読み込み
source ~/.supabase_backup.env

BACKUP_DIR="/mnt/c/Users/M_Kanayama/Downloads/supabase-backup"
FILENAME="spe_backup_$(date +%Y%m%d_%H%M%S).sql"
HOST="db.wlqceyqpuniebfkknefk.supabase.co"
PORT="5432"
USER="postgres"
DB="postgres"

# バックアップ実行
echo "[$(date '+%Y-%m-%d %H:%M:%S')] バックアップ開始: $FILENAME"
PGPASSWORD="$DB_PASSWORD" pg_dump -h "$HOST" -p "$PORT" -U "$USER" "$DB" > "$BACKUP_DIR/$FILENAME"
echo "[$(date '+%Y-%m-%d %H:%M:%S')] バックアップ完了: $BACKUP_DIR/$FILENAME"

# 30日より古いファイルを削除
find "$BACKUP_DIR" -name "spe_backup_*.sql" -mtime +30 -delete
echo "[$(date '+%Y-%m-%d %H:%M:%S')] 古いバックアップを整理しました"
EOF
chmod +x /home/mk/.claude/skills/supabase-backup/scripts/backup.sh
```

---

## よくある対応

| 状況 | 対応 |
|------|------|
| パスワードが違うと怒られる | SupabaseダッシュボードでDBパスワードを再確認し `~/.supabase_backup.env` を更新 |
| pg_dumpのバージョン不一致警告 | 警告は無視してOK（データは正常に取得できる） |
| cronが動いているか確認したい | `crontab -l` でジョブ一覧を確認、`cat ~/supabase_backup.log` でログ確認 |
| 手動でバックアップしたい | `/supabase-backup` と入力するだけ |
