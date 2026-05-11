#!/bin/bash
set -e

# 設定読み込み
source ~/.supabase_backup.env

BACKUP_DIR="/mnt/c/Users/M_Kanayama/Downloads/supabase-backup"
FILENAME="spe_backup_$(date +%Y%m%d_%H%M%S).sql"
PG_DUMP="/usr/lib/postgresql/17/bin/pg_dump"
HOST="aws-0-ap-northeast-1.pooler.supabase.com"
PORT="5432"
USER="postgres.wlqceyqpuniebfkknefk"
DB="postgres"

# バックアップ実行
echo "[$(date '+%Y-%m-%d %H:%M:%S')] バックアップ開始: $FILENAME"
PGPASSWORD="$DB_PASSWORD" "$PG_DUMP" -h "$HOST" -p "$PORT" -U "$USER" "$DB" > "$BACKUP_DIR/$FILENAME"
echo "[$(date '+%Y-%m-%d %H:%M:%S')] バックアップ完了: $(ls -lh "$BACKUP_DIR/$FILENAME" | awk '{print $5}') $BACKUP_DIR/$FILENAME"

# 30日より古いファイルを削除
find "$BACKUP_DIR" -name "spe_backup_*.sql" -mtime +30 -delete
echo "[$(date '+%Y-%m-%d %H:%M:%S')] 古いバックアップを整理しました"
