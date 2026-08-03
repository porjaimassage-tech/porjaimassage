# Thai Massage Website - Production Version

**Production-Ready Version with Security & Performance Optimizations**

## 🎯 Production Features

### ✅ Security Enhancements
- ✅ **JWT Authentication** - Using `jsonwebtoken` library (not base64)
- ✅ **Password Hashing** - Using `bcryptjs` (12 salt rounds)
- ✅ **Input Validation** - Using `express-validator`
- ✅ **Rate Limiting** - Using `express-rate-limit`
- ✅ **Security Headers** - Using `helmet`
- ✅ **CORS Protection** - Whitelist allowed origins
- ✅ **SQL Injection Protection** - Parameterized queries
- ✅ **XSS Protection** - Input sanitization

### ✅ Performance Optimizations
- ✅ **Response Compression** - Using `compression`
- ✅ **Database Connection Pooling** - Optimized pool settings
- ✅ **Logging System** - Using `winston` with log rotation
- ✅ **Error Handling** - Centralized error handler
- ✅ **Health Checks** - Docker health checks
- ✅ **Non-root User** - Running as non-root in Docker

### ✅ Production Operations
- ✅ **Automated Backups** - Daily database backups
- ✅ **Backup Retention** - 30 days retention policy
- ✅ **Graceful Shutdown** - Proper cleanup on termination
- ✅ **Process Monitoring** - PM2 ready
- ✅ **Log Rotation** - Daily log rotation with retention
- ✅ **Environment Config** - Separate production config

---

## 📁 โครงสร้าง Production

```
production/
├── backend/
│   ├── src/
│   │   ├── config/
│   │   │   ├── database.js          # ✅ Production DB config
│   │   │   └── multer.js            # File upload config
│   │   ├── middleware/
│   │   │   ├── auth.js              # ✅ JWT authentication
│   │   │   ├── rateLimiter.js       # ✅ Rate limiting
│   │   │   └── errorHandler.js      # ✅ Error handling
│   │   ├── routes/
│   │   │   ├── translations.js
│   │   │   ├── bookings.js
│   │   │   ├── admin.js
│   │   │   └── services.js
│   │   ├── validators/
│   │   │   └── bookingValidator.js  # ✅ Input validation
│   │   └── utils/
│   │       ├── logger.js            # ✅ Winston logger
│   │       └── passwordHash.js      # ✅ Bcrypt utilities
│   ├── logs/                        # Application logs
│   ├── uploads/                     # Uploaded files
│   ├── server.js                    # ✅ Production server
│   ├── package.json                 # ✅ Production dependencies
│   ├── Dockerfile                   # ✅ Multi-stage build
│   └── .env.production              # ✅ Production config
│
├── frontend/                        # Static files
├── database/                        # Database schema
├── nginx/                           # Nginx config
│   └── ssl/                         # SSL certificates (create)
├── scripts/
│   ├── backup.sh                    # ✅ Backup script
│   └── restore.sh                   # ✅ Restore script
├── backups/                         # Database backups
├── docker-compose.yml               # ✅ Production compose
└── README.md                        # This file
```

---

## 🔧 การติดตั้งและ Deploy

### ข้อกำหนดเบื้องต้น
- Docker Engine 20.10+
- Docker Compose 2.0+
- Domain name (for SSL)
- SSL Certificate (Let's Encrypt recommended)

---

## 🚀 ขั้นตอนการ Deploy

### 1. Clone หรือ Copy Production Folder
```bash
# If using git
git clone <repository> thaimassage
cd thaimassage/production

# Or copy from develop
cp -r develop/ production/
cd production/
```

### 2. แก้ไข Environment Variables

⚠️ **สำคัญมาก! ต้องแก้ไขก่อน Deploy:**

```bash
cd backend
cp .env.production .env

# แก้ไขค่าต่อไปนี้:
nano .env
```

**ค่าที่ต้องเปลี่ยน:**
```env
# Database
DB_PASSWORD=YOUR_SECURE_DATABASE_PASSWORD

# JWT (สร้าง random string ยาว 32+ characters)
JWT_SECRET=YOUR_RANDOM_JWT_SECRET_KEY_AT_LEAST_32_CHARS
JWT_REFRESH_SECRET=YOUR_DIFFERENT_RANDOM_REFRESH_SECRET_KEY

# CORS (ระบุ domain ที่อนุญาต)
CORS_ORIGIN=https://yourdomain.com,https://www.yourdomain.com

# Email (ถ้าใช้)
SMTP_USER=your-email@gmail.com
SMTP_PASSWORD=your-app-password

# URLs
FRONTEND_URL=https://yourdomain.com
BACKEND_URL=https://api.yourdomain.com
```

**วิธีสร้าง Random Secret:**
```bash
# ใช้ OpenSSL
openssl rand -base64 32

# ใช้ Node.js
node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
```

### 3. ติดตั้ง SSL Certificate

#### Option A: Let's Encrypt (แนะนำ)
```bash
# ติดตั้ง Certbot
sudo apt-get update
sudo apt-get install certbot

# สร้าง certificate
sudo certbot certonly --standalone -d yourdomain.com -d www.yourdomain.com

# Copy certificates
sudo cp /etc/letsencrypt/live/yourdomain.com/fullchain.pem nginx/ssl/
sudo cp /etc/letsencrypt/live/yourdomain.com/privkey.pem nginx/ssl/
```

#### Option B: Self-Signed (สำหรับทดสอบ)
```bash
mkdir -p nginx/ssl
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout nginx/ssl/privkey.pem \
  -out nginx/ssl/fullchain.pem
```

### 4. สร้าง Directories
```bash
mkdir -p backend/logs backend/uploads/qrcodes backend/uploads/media backups nginx/logs
chmod -R 755 backend/uploads backend/logs backups
```

### 5. Build และ Run
```bash
# Build images
docker-compose build

# Start services
docker-compose up -d

# ดู logs
docker-compose logs -f
```

### 6. ตรวจสอบสถานะ
```bash
# Check all services
docker-compose ps

# Check health
curl http://localhost/health

# Check API
curl http://localhost/api/translations/th
```

---

## 🔐 Security Checklist

ก่อน Deploy ให้ตรวจสอบ:

- [ ] เปลี่ยน `DB_PASSWORD` จากค่า default
- [ ] เปลี่ยน `JWT_SECRET` เป็น random string
- [ ] เปลี่ยน `JWT_REFRESH_SECRET` เป็น random string
- [ ] ตั้งค่า `CORS_ORIGIN` เป็น domain ที่อนุญาต
- [ ] ติดตั้ง SSL Certificate
- [ ] ตั้งค่า Firewall (เปิดแค่ port 80, 443)
- [ ] เปิด `ENABLE_RATE_LIMITING=true`
- [ ] ตรวจสอบ file permissions (ไม่ให้ executable)
- [ ] ลบ default admin password (ใน database)
- [ ] Backup database ก่อน deploy

---

## 💾 Database Backup & Restore

### Automated Daily Backup
Backup จะทำงานอัตโนมัติทุกวันเวลา 2:00 น.

### Manual Backup
```bash
# Run backup manually
docker-compose run --rm db-backup /backup.sh

# List backups
ls -lh backups/

# Example output:
# thaimassage_backup_20240107_020000.sql.gz
```

### Restore from Backup
```bash
# List available backups
ls -lh backups/

# Restore specific backup
docker-compose run --rm db-backup /restore.sh /backups/thaimassage_backup_20240107_020000.sql.gz
```

### Download Backup (for safety)
```bash
# Copy to local machine
scp user@server:/path/to/production/backups/*.sql.gz ./local-backups/
```

---

## 📊 Monitoring & Logs

### Application Logs
```bash
# View all logs
docker-compose logs -f

# View specific service
docker-compose logs -f backend
docker-compose logs -f nginx
docker-compose logs -f db

# View application logs
tail -f backend/logs/combined-*.log
tail -f backend/logs/error-*.log
tail -f backend/logs/http-*.log
```

### Database Logs
```bash
docker-compose logs db
```

### Nginx Logs
```bash
tail -f nginx/logs/access.log
tail -f nginx/logs/error.log
```

---

## 🔄 Update & Maintenance

### Update Application Code
```bash
# Pull latest changes
git pull origin main

# Rebuild backend
docker-compose build backend

# Restart services
docker-compose restart backend
```

### Update Database Schema
```bash
# Backup first!
docker-compose run --rm db-backup /backup.sh

# Apply migrations
docker-compose exec db psql -U thaimassage_user -d thaimassage -f /path/to/migration.sql
```

### Restart Services
```bash
# Restart all
docker-compose restart

# Restart specific service
docker-compose restart backend
docker-compose restart nginx
```

### Stop Services
```bash
# Stop all
docker-compose down

# Stop and remove volumes (⚠️ will delete data!)
docker-compose down -v
```

---

## 🐛 Troubleshooting

### Backend ไม่ Start
```bash
# Check logs
docker-compose logs backend

# Common issues:
# 1. DB_PASSWORD incorrect
# 2. JWT_SECRET not set
# 3. Database not ready (wait for health check)
```

### Database Connection Error
```bash
# Check database is running
docker-compose ps db

# Test connection
docker-compose exec db psql -U thaimassage_user -d thaimassage -c "SELECT 1;"
```

### Permission Errors
```bash
# Fix upload directory permissions
chmod -R 755 backend/uploads
chown -R 1001:1001 backend/uploads

# Fix log directory permissions
chmod -R 755 backend/logs
chown -R 1001:1001 backend/logs
```

### SSL Certificate Errors
```bash
# Check certificate files exist
ls -l nginx/ssl/

# Check certificate validity
openssl x509 -in nginx/ssl/fullchain.pem -text -noout
```

---

## 📈 Performance Tuning

### Database Optimization
```sql
-- Check database size
SELECT pg_size_pretty(pg_database_size('thaimassage'));

-- Vacuum database
VACUUM ANALYZE;

-- Reindex
REINDEX DATABASE thaimassage;
```

### Application Performance
```bash
# Monitor resource usage
docker stats

# Check connection pool
docker-compose logs backend | grep "pool"
```

---

## 🔒 Security Best Practices

1. **Regular Updates**
   - Update Docker images monthly
   - Update npm packages regularly
   - Apply security patches promptly

2. **Access Control**
   - Use SSH keys (not passwords)
   - Implement firewall rules
   - Restrict database access

3. **Monitoring**
   - Set up uptime monitoring
   - Monitor error logs daily
   - Track failed login attempts

4. **Backups**
   - Test restore procedure monthly
   - Store backups off-site
   - Encrypt backup files

5. **SSL/HTTPS**
   - Use strong ciphers
   - Enable HSTS
   - Renew certificates before expiry

---

## 📝 Environment Variables Reference

| Variable | Required | Default | Description |
|----------|----------|---------|-------------|
| `NODE_ENV` | Yes | production | Environment mode |
| `PORT` | No | 3000 | API server port |
| `DB_HOST` | Yes | db | Database host |
| `DB_PASSWORD` | Yes | - | Database password |
| `JWT_SECRET` | Yes | - | JWT secret key |
| `JWT_REFRESH_SECRET` | Yes | - | JWT refresh secret |
| `CORS_ORIGIN` | Yes | * | Allowed origins |
| `BCRYPT_SALT_ROUNDS` | No | 12 | Bcrypt rounds |
| `RATE_LIMIT_MAX_REQUESTS` | No | 100 | Max requests per window |
| `LOG_LEVEL` | No | info | Logging level |
| `BACKUP_RETENTION_DAYS` | No | 30 | Backup retention |

---

## 📞 Support & Contact

- Documentation: [README.md](README.md)
- Issues: Create issue in repository
- Security: Report security issues privately

---

## 📜 License

Copyright © 2024 Thai Massage. All rights reserved.

---

**Created by:** Claude Code Assistant
**Date:** 2024-12-07
**Version:** 1.0.0 (Production-Ready)
