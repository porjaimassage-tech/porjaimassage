#!/bin/bash

# Production to Local Backup Script
# This script creates a complete backup of production data

TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_DIR="backup_${TIMESTAMP}"

echo "=========================================="
echo "📦 Production Backup Script"
echo "=========================================="
echo ""
echo "Backup directory: $BACKUP_DIR"
echo ""

# Create backup directory
mkdir -p "$BACKUP_DIR"

# 1. Backup Database
echo "📊 Step 1/4: Backing up database..."
docker exec thaimassage-prod-db pg_dump -U thaimassage_user -d thaimassage > "$BACKUP_DIR/database.sql"

if [ $? -eq 0 ]; then
    DB_SIZE=$(du -h "$BACKUP_DIR/database.sql" | cut -f1)
    echo "✅ Database backed up ($DB_SIZE)"
else
    echo "❌ Database backup failed!"
    exit 1
fi

echo ""

# 2. Backup Uploaded Images
echo "🖼️  Step 2/4: Backing up uploaded images..."
cp -r backend/uploads "$BACKUP_DIR/"

if [ $? -eq 0 ]; then
    IMAGE_COUNT=$(find "$BACKUP_DIR/uploads" -type f \( -name "*.jpg" -o -name "*.png" -o -name "*.jpeg" \) | wc -l)
    IMAGES_SIZE=$(du -sh "$BACKUP_DIR/uploads" | cut -f1)
    echo "✅ Images backed up ($IMAGE_COUNT files, $IMAGES_SIZE)"
else
    echo "❌ Images backup failed!"
    exit 1
fi

echo ""

# 3. Backup Configuration Files
echo "⚙️  Step 3/4: Backing up configuration files..."
mkdir -p "$BACKUP_DIR/config"

# Backend config
cp backend/.env.production "$BACKUP_DIR/config/" 2>/dev/null
cp backend/package.json "$BACKUP_DIR/config/" 2>/dev/null

# Nginx config
cp nginx/nginx.conf "$BACKUP_DIR/config/" 2>/dev/null

# Docker compose
cp docker-compose.yml "$BACKUP_DIR/config/" 2>/dev/null

# Frontend files
cp -r frontend "$BACKUP_DIR/config/" 2>/dev/null

echo "✅ Configuration files backed up"
echo ""

# 4. Create README
echo "📝 Step 4/4: Creating backup info..."
cat > "$BACKUP_DIR/README.md" << EOF
# Production Backup

**Date:** $(date)
**Server:** porjaimassage.com (192.168.0.13)

## Contents

1. **database.sql** - Full database dump (PostgreSQL)
2. **uploads/** - All uploaded images and QR codes
3. **config/** - Configuration files
   - backend/.env.production
   - nginx/nginx.conf
   - docker-compose.yml
   - frontend/

## Database Stats

- Database: thaimassage
- Tables: $(docker exec thaimassage-prod-db psql -U thaimassage_user -d thaimassage -t -c "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='public';" | xargs)
- Services: $(docker exec thaimassage-prod-db psql -U thaimassage_user -d thaimassage -t -c "SELECT COUNT(*) FROM services;" | xargs)
- Bookings: $(docker exec thaimassage-prod-db psql -U thaimassage_user -d thaimassage -t -c "SELECT COUNT(*) FROM bookings;" | xargs)
- Media Files: $(docker exec thaimassage-prod-db psql -U thaimassage_user -d thaimassage -t -c "SELECT COUNT(*) FROM media_files;" | xargs)

## How to Restore

### 1. Restore Database
\`\`\`bash
# Method 1: Using Docker (if you have Docker setup)
docker exec -i your-db-container psql -U username -d database < database.sql

# Method 2: Using psql directly
psql -U username -d database < database.sql
\`\`\`

### 2. Restore Images
\`\`\`bash
cp -r uploads/* /path/to/your/backend/uploads/
\`\`\`

### 3. Restore Config
\`\`\`bash
cp config/.env.production /path/to/your/backend/
cp config/nginx.conf /path/to/your/nginx/
\`\`\`

## Notes

- Passwords and secrets are included in config files
- Remember to change them for local development
- Check permissions after restoring uploads directory
EOF

echo "✅ Backup info created"
echo ""

# Create compressed archive
echo "📦 Creating compressed archive..."
tar -czf "${BACKUP_DIR}.tar.gz" "$BACKUP_DIR"

if [ $? -eq 0 ]; then
    ARCHIVE_SIZE=$(du -h "${BACKUP_DIR}.tar.gz" | cut -f1)
    echo "✅ Archive created: ${BACKUP_DIR}.tar.gz ($ARCHIVE_SIZE)"

    # Optionally remove uncompressed directory
    read -p "Remove uncompressed backup directory? (y/N) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        rm -rf "$BACKUP_DIR"
        echo "✅ Uncompressed directory removed"
    fi
else
    echo "❌ Archive creation failed!"
fi

echo ""
echo "=========================================="
echo "✅ Backup Complete!"
echo "=========================================="
echo ""
echo "Backup file: ${BACKUP_DIR}.tar.gz"
echo ""
echo "📥 To download to your local machine:"
echo "   scp porjai@192.168.0.13:/home/porjai/thaimassage-production/${BACKUP_DIR}.tar.gz ."
echo ""
echo "Or using rsync:"
echo "   rsync -avz porjai@192.168.0.13:/home/porjai/thaimassage-production/${BACKUP_DIR}.tar.gz ."
echo ""
echo "=========================================="
