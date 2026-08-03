#!/bin/sh

# Database Restore Script for Thai Massage Production

set -e

# Configuration
BACKUP_DIR="/backups"
DB_NAME="${POSTGRES_DB:-thaimassage}"
DB_USER="${POSTGRES_USER:-thaimassage_user}"
DB_HOST="${PGHOST:-db}"

echo "=========================================="
echo "Thai Massage Database Restore"
echo "=========================================="

# Check if backup file is provided
if [ -z "$1" ]; then
    echo "Usage: $0 <backup_file>"
    echo ""
    echo "Available backups:"
    ls -lh "$BACKUP_DIR"/thaimassage_*.sql.gz 2>/dev/null || echo "No backups found"
    exit 1
fi

BACKUP_FILE="$1"

# Check if backup file exists
if [ ! -f "$BACKUP_FILE" ]; then
    echo "Backup file not found: $BACKUP_FILE"
    exit 1
fi

echo "Database: $DB_NAME"
echo "Host: $DB_HOST"
echo "Backup file: $BACKUP_FILE"
echo "=========================================="

# Confirmation
echo "WARNING: This will overwrite the current database!"
echo "Press Ctrl+C to cancel, or Enter to continue..."
read dummy

# Decompress if needed
case "$BACKUP_FILE" in
    *.gz)
        echo "Decompressing backup..."
        TEMP_FILE="${BACKUP_FILE%.gz}"
        gunzip -c "$BACKUP_FILE" > "$TEMP_FILE"
        RESTORE_FILE="$TEMP_FILE"
        ;;
    *)
        RESTORE_FILE="$BACKUP_FILE"
        ;;
esac

# Restore database
echo "Restoring database..."
psql -h "$DB_HOST" -U "$DB_USER" -d "$DB_NAME" < "$RESTORE_FILE"

if [ $? -eq 0 ]; then
    echo "Database restore successful"
else
    echo "Database restore failed"
    exit 1
fi

# Cleanup temporary file
if [ "$RESTORE_FILE" != "$BACKUP_FILE" ]; then
    rm -f "$RESTORE_FILE"
fi

echo "=========================================="
echo "Restore completed successfully!"
echo "=========================================="

exit 0
