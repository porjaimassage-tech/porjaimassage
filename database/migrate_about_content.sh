#!/bin/bash
# Migration script for about_content table

echo "Creating about_content table..."

# Run the migration SQL
psql -h ${DB_HOST:-db} -p ${DB_PORT:-5432} -U ${DB_USER:-thaimassage_user} -d ${DB_NAME:-thaimassage} -f create_about_content_table.sql

echo "Migration completed!"

