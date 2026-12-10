#!/usr/bin/env bash
set -euo pipefail
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

source "$HOME/.backup.env"

TIMESTAMP=$(date +"%Y-%m-%d_%H-%M-%S")
BACKUP_FILE="/tmp/clouddb_${TIMESTAMP}.sql.gz"
CONTAINER_NAME="db-backups"

# 1. Zrzut bazy PostgreSQL z kontenera i kompresja gzip
docker exec cloudlab-db pg_dump -U clouduser clouddb | gzip > "$BACKUP_FILE"

# 2. Upewnienie się, że kontener Blob istnieje
az storage container create \
  --name "$CONTAINER_NAME" \
  --connection-string "$AZURE_STORAGE_CONNECTION_STRING" \
  --only-show-errors >/dev/null

# 3. Wysyłka archiwum do Azure Blob Storage
az storage blob upload \
  --container-name "$CONTAINER_NAME" \
  --file "$BACKUP_FILE" \
  --name "clouddb_${TIMESTAMP}.sql.gz" \
  --connection-string "$AZURE_STORAGE_CONNECTION_STRING" \
  --overwrite \
  --only-show-errors

# 4. Sprzątanie pliku tymczasowego z dysku VM
rm -f "$BACKUP_FILE"
echo "[$(date)] Backup uploaded: clouddb_${TIMESTAMP}.sql.gz"