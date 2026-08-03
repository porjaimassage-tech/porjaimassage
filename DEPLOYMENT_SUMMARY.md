# สรุปการ Deploy: porjaimassage.com

## ข้อมูล Server

- **Server IP:** 192.168.0.13
- **Domain:** porjaimassage.com, www.porjaimassage.com
- **OS:** Linux (Ubuntu)
- **Location:** /home/porjai/thaimassage-production

---

## สถานะปัจจุบัน ✅

### Services ที่ทำงาน:
1. ✅ **PostgreSQL Database** - Port 5432 (healthy)
2. ✅ **Backend API** - Port 3000 (healthy)
3. ✅ **Nginx Web Server** - Port 80, 443 (healthy)
4. ✅ **Database Backup** - Standby mode

### URLs:
- Frontend: `http://porjaimassage.com` (หรือ http://192.168.0.13)
- Admin: `http://porjaimassage.com/admin/login.html`
- API: `http://porjaimassage.com/api/`
- Health: `http://porjaimassage.com/health`

### ข้อมูล Admin:
- **Username:** admin
- **Password:** [ตามที่ตั้งไว้ในฐานข้อมูล]

---

## สิ่งที่แก้ไขแล้ว

### 1. ปัญหา Backend ไม่ start
**สาเหตุ:** Healthcheck ใช้ `localhost` แทน `127.0.0.1`

**แก้ไข:**
- [backend/Dockerfile:23](backend/Dockerfile#L23) - เปลี่ยน healthcheck URL
- [docker-compose.yml:59](docker-compose.yml#L59) - เปลี่ยน healthcheck command
- [docker-compose.yml:89](docker-compose.yml#L89) - แก้ nginx healthcheck

### 2. ปัญหารูปภาพไม่แสดง
**สาเหตุ:** Nginx proxy ไปที่ backend ทำให้ Content-Type ผิด

**แก้ไข:**
- [nginx/nginx.conf:54-68](nginx/nginx.conf#L54-L68) - เปลี่ยนจาก proxy เป็น alias
- [docker-compose.yml:83](docker-compose.yml#L83) - เพิ่ม volume mount สำหรับ uploads

**ผลลัพธ์:**
- ✅ รูป JPEG: `Content-Type: image/jpeg`
- ✅ รูป PNG: `Content-Type: image/png`
- ✅ รูปทั้งหมด 18 ไฟล์ทำงานถูกต้อง

### 3. ตั้งค่า Domain
**แก้ไข:**
- [nginx/nginx.conf:40](nginx/nginx.conf#L40) - อัพเดต `server_name`
- [backend/.env.production:16](backend/.env.production#L16) - อัพเดต CORS origins
- สร้าง nginx config ที่รองรับ SSL: `nginx-with-ssl.conf`
- สร้างสคริปต์ setup SSL: `setup-ssl.sh`

---

## ขั้นตอนต่อไปที่ต้องทำ

### 1. ตั้งค่า DNS (ด่วน!)

ไปที่ DNS provider และตั้งค่า:

```
Type: A Record
Name: @
Value: 192.168.0.13
TTL: Auto

Type: A Record
Name: www
Value: 192.168.0.13
TTL: Auto
```

**ตรวจสอบ DNS:**
```bash
nslookup porjaimassage.com
```

### 2. เปิด Firewall Ports (ด่วน!)

```bash
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw allow 22/tcp
sudo ufw enable
```

### 3. ตั้งค่า SSL/HTTPS (หลัง DNS ชี้แล้ว)

```bash
cd /home/porjai/thaimassage-production
./setup-ssl.sh
```

หรือทำเองตาม [SETUP_DOMAIN.md](SETUP_DOMAIN.md)

### 4. Security Hardening (แนะนำ)

```bash
# เปลี่ยน JWT Secret
nano backend/.env.production
# แก้ JWT_SECRET เป็น random string 32+ ตัวอักษร

# เปลี่ยน Database Password
nano backend/.env.production
nano docker-compose.yml
# แก้ DB_PASSWORD ใน 2 ไฟล์ให้ตรงกัน

# เปลี่ยน Admin Password
docker exec thaimassage-prod-db psql -U thaimassage_user -d thaimassage
UPDATE admin_users SET password_hash = 'new_password' WHERE username = 'admin';
\q

# Restart services
docker compose restart backend
```

### 5. ตั้งค่า SSL Auto-Renewal

```bash
sudo crontab -e
```

เพิ่มบรรทัด:
```
0 0 * * * certbot renew --quiet --deploy-hook 'cd /home/porjai/thaimassage-production && docker compose restart nginx'
```

### 6. ตั้งค่า Database Backup

```bash
# แก้ไข backup retention days (default: 30 วัน)
nano docker-compose.yml
# แก้ BACKUP_RETENTION_DAYS

# สร้าง cron job สำหรับ daily backup
crontab -e
```

เพิ่มบรรทัด:
```
0 2 * * * cd /home/porjai/thaimassage-production && docker compose run --rm db-backup /backup.sh
```

---

## เอกสารอ้างอิง

- [SETUP_DOMAIN.md](SETUP_DOMAIN.md) - คู่มือการตั้งค่า domain และ SSL
- [SETUP_IMAGES.md](SETUP_IMAGES.md) - คู่มือการจัดการรูปภาพ
- [setup-ssl.sh](setup-ssl.sh) - สคริปต์ setup SSL อัตโนมัติ

---

## คำสั่งที่ใช้บ่อย

```bash
# ดู logs
docker compose logs -f
docker compose logs backend --tail=50
docker compose logs nginx --tail=50

# Restart services
docker compose restart
docker compose restart nginx
docker compose restart backend

# Stop/Start
docker compose down
docker compose up -d

# Check status
docker compose ps

# Database access
docker exec -it thaimassage-prod-db psql -U thaimassage_user -d thaimassage

# Backup database
docker compose run --rm db-backup /backup.sh

# Check disk space
df -h

# Check logs location
ls -la nginx/logs/
ls -la backend/logs/
```

---

## Monitoring และ Maintenance

### Daily Checks:
- [ ] ตรวจสอบว่า services ทั้งหมด healthy
- [ ] ตรวจสอบ disk space
- [ ] ตรวจสอบ error logs

### Weekly Checks:
- [ ] Review nginx access logs
- [ ] Review backend error logs
- [ ] ตรวจสอบ backup files
- [ ] Update Docker images (ถ้ามี)

### Monthly Checks:
- [ ] ตรวจสอบ SSL certificate expiry
- [ ] Review security updates
- [ ] ทำ database optimization
- [ ] ทดสอบ backup restore

---

## Troubleshooting

### เว็บไม่สามารถเข้าถึงได้
```bash
# ตรวจสอบ nginx
docker compose ps
docker compose logs nginx

# ตรวจสอบ nginx config
docker exec thaimassage-prod-nginx nginx -t

# Restart nginx
docker compose restart nginx
```

### API ไม่ทำงาน
```bash
# ตรวจสอบ backend
docker compose logs backend --tail=100

# ตรวจสอบ database connection
docker exec thaimassage-prod-db psql -U thaimassage_user -d thaimassage -c "SELECT 1;"

# Restart backend
docker compose restart backend
```

### รูปภาพไม่แสดง
```bash
# ตรวจสอบไฟล์รูป
ls -la backend/uploads/media/

# ทดสอบเข้าถึงรูป
curl -I http://localhost/uploads/media/[filename]

# ตรวจสอบ permissions
docker exec thaimassage-prod-nginx ls -la /usr/share/nginx/uploads/media/
```

---

## Support และ Contact

- **Documentation:** ดูไฟล์ .md ในโฟลเดอร์ project
- **Logs:** `/home/porjai/thaimassage-production/nginx/logs/`
- **Backups:** `/home/porjai/thaimassage-production/backups/`

---

## Version History

- **v1.0** (2025-12-08)
  - Initial deployment
  - Fixed backend healthcheck issue
  - Fixed image serving configuration
  - Configured domain support (porjaimassage.com)
  - Created SSL setup scripts

---

## 🌐 Cloudflare Configuration (เพิ่มเมื่อ 2025-12-08)

### Public IP Address
- **Public IP:** 1.1.220.184 (ใช้ใน DNS records)
- **Private IP:** 192.168.0.13 (ใช้ภายใน network)

### DNS Settings Required in Cloudflare

```
Type: A | Name: @ | Value: 1.1.220.184 | Proxy: ON (Orange)
Type: A | Name: www | Value: 1.1.220.184 | Proxy: ON (Orange)
```

### Quick Setup Guide
ดูคู่มือเร็วที่: [QUICK_FIX.md](QUICK_FIX.md)
ดูคู่มือสมบูรณ์ที่: [CLOUDFLARE_SETUP.md](CLOUDFLARE_SETUP.md)

### SSL/TLS Mode
- แนะนำใช้: **Flexible** (เริ่มต้น) หรือ **Full** (ปลอดภัยกว่า)
- Always Use HTTPS: **ON**

### Expected URLs After Cloudflare Setup
- Frontend: https://www.porjaimassage.com
- Frontend (no www): https://porjaimassage.com
- Admin: https://www.porjaimassage.com/admin/login.html
- API: https://www.porjaimassage.com/api/

