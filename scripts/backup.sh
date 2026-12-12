#!/usr/bin/env bash
# Cópia de segurança da BD MyAirbnb (estrutura + dados + triggers + rotinas + eventos)
# Uso: ./backup.sh            -> dump/backup_AAAAMMDD_HHMM.sql
# Restauro: mysql -u root -p < dump/backup_....sql
set -e
DEST="$(dirname "$0")/../dump"
mkdir -p "$DEST"
FICH="$DEST/backup_$(date +%Y%m%d_%H%M).sql"
mysqldump -u myairbnb_backup -p --databases myairbnb \
  --routines --triggers --events --single-transaction \
  --set-gtid-purged=OFF --default-character-set=utf8mb4 > "$FICH"
echo "Backup criado: $FICH"
