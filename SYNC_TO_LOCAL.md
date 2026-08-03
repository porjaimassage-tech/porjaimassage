# คู่มือ Sync ข้อมูลจาก Production มายัง Local

## วิธีการที่แนะนำ

มี 3 วิธีหลักในการ sync ข้อมูล:

1. **Full Backup** - สำรองทั้งหมดแล้ว download มา (แนะนำ)
2. **Selective Sync** - Sync เฉพาะที่ต้องการ (เร็วกว่า)
3. **Direct Access** - เชื่อมต่อ database โดยตรง (สำหรับทดสอบ)

---

## วิธีที่ 1: Full Backup (แนะนำ)

### ขั้นตอนที่ Production Server

```bash
# 1. SSH เข้า server
ssh porjai@1.1.220.184

# 2. ไปที่ project directory
cd /home/porjai/thaimassage-production

# 3. รันสคริปต์ backup
./backup-to-local.sh

# หรือ
bash backup-to-local.sh

# จะได้ไฟล์: backup_YYYYMMDD_HHMMSS.tar.gz
```

### ขั้นตอนที่เครื่อง Local

#### Windows (PowerShell):
```powershell
# 1. Download backup file
scp porjai@1.1.220.184:/home/porjai/thaimassage-production/backup_*.tar.gz .

# 2. Extract
tar -xzf backup_YYYYMMDD_HHMMSS.tar.gz

# 3. Restore database (ถ้ามี Docker)
docker exec -i your-local-db psql -U username -d dbname < backup_YYYYMMDD_HHMMSS/database.sql

# 4. Copy images
cp -r backup_YYYYMMDD_HHMMSS/uploads/* path/to/local/backend/uploads/
```

#### macOS/Linux:
```bash
# 1. Download backup file
scp porjai@1.1.220.184:/home/porjai/thaimassage-production/backup_*.tar.gz .

# 2. Extract
tar -xzf backup_YYYYMMDD_HHMMSS.tar.gz

# 3. Restore database
cd backup_YYYYMMDD_HHMMSS
psql -U username -d dbname < database.sql

# 4. Copy images
cp -r uploads/* ../your-local-project/backend/uploads/
```

---

## วิธีที่ 2: Selective Sync (rsync)

### Sync เฉพาะ Database

```bash
# Export database
ssh porjai@1.1.220.184 "docker exec thaimassage-prod-db pg_dump -U thaimassage_user -d thaimassage" > production_db.sql

# Import to local
psql -U your_local_user -d your_local_db < production_db.sql
```

### Sync เฉพาะ Images

```bash
# Sync uploads directory
rsync -avz --progress \
  porjai@1.1.220.184:/home/porjai/thaimassage-production/backend/uploads/ \
  ./local-project/backend/uploads/

# Options:
# -a = archive mode (preserve permissions, timestamps)
# -v = verbose
# -z = compress during transfer
# --progress = show progress
```

### Sync เฉพาะ Frontend

```bash
rsync -avz --progress \
  porjai@1.1.220.184:/home/porjai/thaimassage-production/frontend/ \
  ./local-project/frontend/
```

### Sync Configuration Files

```bash
# Download .env
scp porjai@1.1.220.184:/home/porjai/thaimassage-production/backend/.env.production \
  ./local-project/backend/.env.local

# Download nginx.conf
scp porjai@1.1.220.184:/home/porjai/thaimassage-production/nginx/nginx.conf \
  ./local-project/nginx/
```

---

## วิธีที่ 3: Direct Database Access (ทดสอบ)

### SSH Tunnel

```bash
# Create SSH tunnel
ssh -L 5433:localhost:5432 porjai@1.1.220.184

# ใน terminal อื่น - Connect to database
psql -h localhost -p 5433 -U thaimassage_user -d thaimassage

# หรือใช้ GUI tools:
# - DBeaver
# - pgAdmin
# - TablePlus
#
# Connection settings:
# Host: localhost
# Port: 5433
# User: thaimassage_user
# Password: thaimassage_pass
# Database: thaimassage
```

---

## Automated Sync Script (สำหรับ Local)

สร้างไฟล์ `sync-from-production.sh` ที่เครื่อง local:

```bash
#!/bin/bash

SERVER="porjai@1.1.220.184"
REMOTE_PATH="/home/porjai/thaimassage-production"
LOCAL_PATH="./thaimassage-local"

echo "🔄 Syncing from production..."

# 1. Sync Database
echo "📊 Syncing database..."
ssh $SERVER "docker exec thaimassage-prod-db pg_dump -U thaimassage_user -d thaimassage" > production.sql
echo "✅ Database downloaded"

# 2. Sync Images
echo "🖼️  Syncing images..."
rsync -avz --progress $SERVER:$REMOTE_PATH/backend/uploads/ $LOCAL_PATH/backend/uploads/
echo "✅ Images synced"

# 3. Sync Frontend
echo "🎨 Syncing frontend..."
rsync -avz --progress $SERVER:$REMOTE_PATH/frontend/ $LOCAL_PATH/frontend/
echo "✅ Frontend synced"

# 4. Import to local database (optional)
read -p "Import database to local? (y/N) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    psql -U your_user -d your_db < production.sql
    echo "✅ Database imported"
fi

echo "✅ Sync complete!"
```

---

## Setup Development Environment

### 1. สร้าง .env.local จาก production

```bash
# Download production env
scp porjai@1.1.220.184:/home/porjai/thaimassage-production/backend/.env.production \
  ./backend/.env.local

# แก้ไขค่าสำหรับ local
nano backend/.env.local
```

แก้ไขเป็น:
```env
NODE_ENV=development
PORT=3000

# Database (Local)
DB_HOST=localhost
DB_PORT=5432
DB_NAME=thaimassage_dev
DB_USER=your_local_user
DB_PASSWORD=your_local_password

# JWT Secret (ใช้ของ production หรือสร้างใหม่)
JWT_SECRET=your-secret-key

# CORS (เพิ่ม localhost)
ALLOWED_ORIGINS=http://localhost:3000,http://localhost:5173,http://127.0.0.1:3000
```

### 2. Setup Local Database

```bash
# Create local database
createdb thaimassage_dev

# Import production data
psql -U your_user -d thaimassage_dev < production.sql

# หรือใช้ Docker
docker run -d \
  --name local-postgres \
  -e POSTGRES_DB=thaimassage_dev \
  -e POSTGRES_USER=dev_user \
  -e POSTGRES_PASSWORD=dev_pass \
  -p 5432:5432 \
  postgres:15-alpine

# Import data
docker exec -i local-postgres psql -U dev_user -d thaimassage_dev < production.sql
```

### 3. Setup Local Development

```bash
# Install dependencies
cd backend
npm install

# Start development server
npm run dev

# หรือ
node server.js
```

---

## Scheduled Backup (ตั้งค่า Auto Backup)

### ที่ Production Server

```bash
# Edit crontab
crontab -e

# เพิ่มบรรทัดนี้ (backup ทุกวันเวลา 02:00)
0 2 * * * cd /home/porjai/thaimassage-production && ./backup-to-local.sh

# หรือ backup ทุกสัปดาห์ (วันอาทิตย์ เวลา 02:00)
0 2 * * 0 cd /home/porjai/thaimassage-production && ./backup-to-local.sh
```

---

## Best Practices

### 1. ข้อมูล Sensitive
```bash
# อย่าเก็บ production passwords ใน git
echo "*.env.production" >> .gitignore
echo "production.sql" >> .gitignore
echo "backup_*.tar.gz" >> .gitignore

# สร้าง .env.local แทน
cp .env.production .env.local
# แล้วแก้ไข passwords
```

### 2. Regular Backups
- Backup อย่างน้อยสัปดาห์ละครั้ง
- เก็บ backup ไว้หลายที่ (local + cloud)
- ทดสอบ restore เป็นประจำ

### 3. Version Control
```bash
# สร้าง branch สำหรับ production sync
git checkout -b sync-from-production-$(date +%Y%m%d)

# Commit changes
git add .
git commit -m "Sync from production $(date +%Y-%m-%d)"

# Merge back to dev
git checkout develop
git merge sync-from-production-$(date +%Y%m%d)
```

---

## Troubleshooting

### ปัญหา: Permission Denied
```bash
# ที่ server
chmod 755 /home/porjai/thaimassage-production
chmod 644 backend/.env.production
chmod -R 755 backend/uploads
```

### ปัญหา: Database Import Failed
```bash
# ตรวจสอบ encoding
file production.sql

# Import with encoding
psql -U user -d db --set ON_ERROR_STOP=on < production.sql

# ดู errors
psql -U user -d db -f production.sql 2> import_errors.log
```

### ปัญหา: Images ไม่ sync ครบ
```bash
# ตรวจสอบจำนวนไฟล์
ssh porjai@1.1.220.184 "find /home/porjai/thaimassage-production/backend/uploads -type f | wc -l"
find ./local-project/backend/uploads -type f | wc -l

# Sync อีกครั้งด้วย --delete (ระวัง!)
rsync -avz --delete --progress \
  porjai@1.1.220.184:/home/porjai/thaimassage-production/backend/uploads/ \
  ./local-project/backend/uploads/
```

---

## Quick Commands

```bash
# Database only
ssh porjai@1.1.220.184 "docker exec thaimassage-prod-db pg_dump -U thaimassage_user -d thaimassage" > prod.sql

# Images only
rsync -avz porjai@1.1.220.184:/home/porjai/thaimassage-production/backend/uploads/ ./uploads/

# Full sync
rsync -avz --exclude 'node_modules' --exclude '.git' \
  porjai@1.1.220.184:/home/porjai/thaimassage-production/ \
  ./thaimassage-local/
```

---

## Summary

**แนะนำสำหรับ:**
- **Full Backup** → เก็บข้อมูลสำรอง, restore ทั้งหมด
- **rsync** → Sync เฉพาะที่เปลี่ยนแปลง (เร็ว)
- **SSH Tunnel** → ทดสอบ query, ดูข้อมูลแบบ real-time

**ขั้นตอนทั่วไป:**
1. รัน backup script ที่ production
2. Download backup file
3. Extract และ restore ที่ local
4. แก้ไข .env สำหรับ local development

**ไฟล์สำคัญ:**
- `backup-to-local.sh` - สคริปต์สำรองข้อมูล
- `production.sql` - Database dump
- `uploads/` - รูปภาพ
- `.env.production` - Configuration
