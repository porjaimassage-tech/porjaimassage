#!/bin/bash

# Local Restore Script
# Use this script on your LOCAL machine to restore production backup

if [ $# -eq 0 ]; then
    echo "Usage: ./restore-local.sh <backup_directory>"
    echo "Example: ./restore-local.sh backup_20251208_120000"
    exit 1
fi

BACKUP_DIR="$1"

if [ ! -d "$BACKUP_DIR" ]; then
    echo "❌ Backup directory not found: $BACKUP_DIR"
    echo ""
    echo "If you have .tar.gz file, extract it first:"
    echo "  tar -xzf backup_YYYYMMDD_HHMMSS.tar.gz"
    exit 1
fi

echo "=========================================="
echo "📥 Restore from Production Backup"
echo "=========================================="
echo ""
echo "Backup directory: $BACKUP_DIR"
echo ""

# Check database file
if [ ! -f "$BACKUP_DIR/database.sql" ]; then
    echo "❌ database.sql not found in backup directory"
    exit 1
fi

# 1. Restore Database
echo "📊 Step 1/3: Restore Database"
echo "----------------------------------------"
echo "Choose database restore method:"
echo "  1) Docker container (recommended if you have Docker)"
echo "  2) Local PostgreSQL (psql command)"
echo "  3) Skip database restore"
echo ""
read -p "Enter choice (1-3): " DB_CHOICE

case $DB_CHOICE in
    1)
        read -p "Enter Docker container name (e.g., local-postgres): " CONTAINER_NAME
        read -p "Enter database username: " DB_USER
        read -p "Enter database name: " DB_NAME
        echo "Restoring database..."
        docker exec -i $CONTAINER_NAME psql -U $DB_USER -d $DB_NAME < "$BACKUP_DIR/database.sql"
        if [ $? -eq 0 ]; then
            echo "✅ Database restored via Docker"
        else
            echo "❌ Database restore failed"
        fi
        ;;
    2)
        read -p "Enter database username: " DB_USER
        read -p "Enter database name: " DB_NAME
        echo "Restoring database..."
        psql -U $DB_USER -d $DB_NAME < "$BACKUP_DIR/database.sql"
        if [ $? -eq 0 ]; then
            echo "✅ Database restored"
        else
            echo "❌ Database restore failed"
        fi
        ;;
    3)
        echo "⏭️  Skipping database restore"
        ;;
    *)
        echo "❌ Invalid choice"
        exit 1
        ;;
esac

echo ""

# 2. Restore Images
echo "🖼️  Step 2/3: Restore Images"
echo "----------------------------------------"
read -p "Enter path to your local backend/uploads directory: " UPLOADS_PATH

if [ ! -d "$UPLOADS_PATH" ]; then
    echo "Creating directory: $UPLOADS_PATH"
    mkdir -p "$UPLOADS_PATH"
fi

echo "Copying images..."
cp -r "$BACKUP_DIR/uploads/"* "$UPLOADS_PATH/"

if [ $? -eq 0 ]; then
    IMAGE_COUNT=$(find "$UPLOADS_PATH" -type f \( -name "*.jpg" -o -name "*.png" -o -name "*.jpeg" \) | wc -l)
    echo "✅ Images restored ($IMAGE_COUNT files)"
else
    echo "❌ Images restore failed"
fi

echo ""

# 3. Restore Configuration
echo "⚙️  Step 3/3: Restore Configuration"
echo "----------------------------------------"
echo "Configuration files available in: $BACKUP_DIR/config/"
echo ""
echo "Files:"
ls -1 "$BACKUP_DIR/config/" 2>/dev/null
echo ""
echo "⚠️  WARNING: These are PRODUCTION configs with PRODUCTION passwords!"
echo ""
read -p "Copy configuration files? (y/N) " -n 1 -r
echo

if [[ $REPLY =~ ^[Yy]$ ]]; then
    read -p "Enter your local project path (e.g., ./thaimassage-local): " PROJECT_PATH

    if [ ! -d "$PROJECT_PATH" ]; then
        echo "Creating directory: $PROJECT_PATH"
        mkdir -p "$PROJECT_PATH"
    fi

    # Copy .env but rename to .env.local
    if [ -f "$BACKUP_DIR/config/.env.production" ]; then
        cp "$BACKUP_DIR/config/.env.production" "$PROJECT_PATH/backend/.env.local"
        echo "✅ Copied .env.production → backend/.env.local"
        echo "⚠️  Remember to change passwords for local development!"
    fi

    # Copy other configs
    if [ -f "$BACKUP_DIR/config/nginx.conf" ]; then
        mkdir -p "$PROJECT_PATH/nginx"
        cp "$BACKUP_DIR/config/nginx.conf" "$PROJECT_PATH/nginx/"
        echo "✅ Copied nginx.conf"
    fi

    if [ -f "$BACKUP_DIR/config/docker-compose.yml" ]; then
        cp "$BACKUP_DIR/config/docker-compose.yml" "$PROJECT_PATH/"
        echo "✅ Copied docker-compose.yml"
    fi

    echo "✅ Configuration files copied"
else
    echo "⏭️  Skipping configuration restore"
fi

echo ""
echo "=========================================="
echo "✅ Restore Complete!"
echo "=========================================="
echo ""
echo "📝 Next Steps:"
echo ""
echo "1. Update local .env file:"
echo "   nano $PROJECT_PATH/backend/.env.local"
echo "   - Change DB_HOST to localhost"
echo "   - Change DB_PASSWORD"
echo "   - Change JWT_SECRET (optional)"
echo ""
echo "2. Install dependencies:"
echo "   cd $PROJECT_PATH/backend"
echo "   npm install"
echo ""
echo "3. Start development server:"
echo "   npm run dev"
echo ""
echo "4. Test:"
echo "   http://localhost:3000/health"
echo ""
echo "=========================================="
