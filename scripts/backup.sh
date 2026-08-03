#!/bin/sh

# Database Backup Script for Thai Massage Production
# This script creates a backup of the PostgreSQL database

set -e

BACKUP_DIR="/backups"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="${BACKUP_DIR}/thaimassage_${TIMESTAMP}.sql"
RETENTION_DAYS=${BACKUP_RETENTION_DAYS:-30}

echo "========================================="
echo "Database Backup - $(date)"
echo "========================================="

# Create backup directory if it doesn't exist
mkdir -p ${BACKUP_DIR}

# Create database dump
echo "Creating backup: ${BACKUP_FILE}"
pg_dump -U ${POSTGRES_USER} -d ${POSTGRES_DB} -h ${PGHOST} > ${BACKUP_FILE}

# Compress backup
echo "Compressing backup..."
gzip ${BACKUP_FILE}

# Remove old backups
echo "Removing backups older than ${RETENTION_DAYS} days..."
find ${BACKUP_DIR} -name "thaimassage_*.sql.gz" -type f -mtime +${RETENTION_DAYS} -delete

# List recent backups
echo ""
echo "Recent backups:"
ls -lh ${BACKUP_DIR}/thaimassage_*.sql.gz | tail -5

echo ""
echo "Backup completed successfully!"
echo "========================================="
