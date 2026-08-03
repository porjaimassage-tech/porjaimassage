# คู่มือการตั้งค่า Domain: porjaimassage.com

## สิ่งที่ได้ทำไปแล้ว ✅

1. ✅ อัพเดต nginx `server_name` เป็น `porjaimassage.com www.porjaimassage.com`
2. ✅ อัพเดต CORS configuration ใน backend
3. ✅ สร้าง nginx config ที่รองรับ SSL (nginx-with-ssl.conf)
4. ✅ สร้างสคริปต์ setup SSL อัตโนมัติ

## ขั้นตอนการตั้งค่า

### 1. ตั้งค่า DNS Records

ไปที่ DNS provider ของคุณ (เช่น Cloudflare, GoDaddy, Namecheap) และเพิ่ม DNS records:

```
Type: A
Name: @
Value: [IP ของ server นี้]
TTL: Auto

Type: A
Name: www
Value: [IP ของ server นี้]
TTL: Auto
```

**ตรวจสอบ IP ของ server:**
```bash
hostname -I | awk '{print $1}'
```

**ตรวจสอบว่า DNS ชี้ถูกต้อง:**
```bash
nslookup porjaimassage.com
nslookup www.porjaimassage.com
```

รอ DNS propagation (5-60 นาที)

---

### 2. เปิด Firewall Ports

ตรวจสอบว่า ports เหล่านี้เปิดอยู่:

```bash
# ตรวจสอบ firewall
sudo ufw status

# ถ้ายังไม่เปิด ให้เปิด ports
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw allow 22/tcp
sudo ufw enable
```

---

### 3. Restart Nginx ด้วย Domain Configuration

```bash
cd /home/porjai/thaimassage-production
docker compose restart nginx
```

ทดสอบเข้าเว็บ: `http://porjaimassage.com`

---

### 4. ตั้งค่า SSL/HTTPS (Let's Encrypt)

**วิธีที่ 1: ใช้สคริปต์อัตโนมัติ (แนะนำ)**

```bash
cd /home/porjai/thaimassage-production
./setup-ssl.sh
```

สคริปต์จะ:
- ตรวจสอบ domain DNS
- ติดตั้ง Certbot
- ขอ SSL certificate จาก Let's Encrypt
- คัดลอก certificates ไปยัง nginx/ssl/

**วิธีที่ 2: ทำเองทีละขั้นตอน**

```bash
# 1. ติดตั้ง Certbot
sudo apt update
sudo apt install -y certbot

# 2. หยุด nginx ชั่วคราว
cd /home/porjai/thaimassage-production
docker compose stop nginx

# 3. ขอ certificate
sudo certbot certonly --standalone \
  -d porjaimassage.com \
  -d www.porjaimassage.com \
  --non-interactive \
  --agree-tos \
  -m admin@porjaimassage.com

# 4. คัดลอก certificates
sudo mkdir -p nginx/ssl
sudo cp /etc/letsencrypt/live/porjaimassage.com/fullchain.pem nginx/ssl/
sudo cp /etc/letsencrypt/live/porjaimassage.com/privkey.pem nginx/ssl/
sudo chmod 644 nginx/ssl/*.pem
sudo chown porjai:porjai nginx/ssl/*.pem

# 5. สลับไปใช้ nginx config ที่มี SSL
cp nginx/nginx-with-ssl.conf nginx/nginx.conf

# 6. Restart nginx
docker compose up -d nginx
```

---

### 5. ทดสอบ HTTPS

```bash
# ทดสอบ HTTP redirect
curl -I http://porjaimassage.com

# ทดสอบ HTTPS
curl -I https://porjaimassage.com

# ทดสอบ SSL certificate
openssl s_client -connect porjaimassage.com:443 -servername porjaimassage.com
```

เข้าเว็บ: `https://porjaimassage.com`

---

### 6. ตั้งค่า Auto-Renewal SSL Certificate

SSL certificates จาก Let's Encrypt หมดอายุทุก 90 วัน ต้องตั้งค่า auto-renewal:

```bash
# ทดสอบ renewal
sudo certbot renew --dry-run

# ตั้งค่า cron job สำหรับ auto-renewal
sudo crontab -e

# เพิ่มบรรทัดนี้ (ตรวจสอบและต่ออายุทุกวันเวลา 00:00)
0 0 * * * certbot renew --quiet --deploy-hook 'cd /home/porjai/thaimassage-production && docker compose restart nginx'
```

---

## การตรวจสอบและแก้ไขปัญหา

### ปัญหา: Domain ไม่สามารถเข้าถึงได้

```bash
# ตรวจสอบ DNS
nslookup porjaimassage.com

# ตรวจสอบว่า nginx ทำงาน
docker compose ps

# ดู nginx logs
docker compose logs nginx --tail=50

# ตรวจสอบ nginx config
docker exec thaimassage-prod-nginx nginx -t
```

### ปัญหา: SSL Certificate ไม่สามารถขอได้

**สาเหตุที่พบบ่อย:**
1. Domain DNS ยังไม่ชี้มาที่ server
2. Port 80 ถูก block โดย firewall
3. Nginx ยังทำงานอยู่ (ต้อง stop ก่อน)

**แก้ไข:**
```bash
# ตรวจสอบว่า port 80 เปิดและว่าง
sudo netstat -tlnp | grep :80

# หยุด nginx
docker compose stop nginx

# ลองใหม่
sudo certbot certonly --standalone -d porjaimassage.com -d www.porjaimassage.com
```

### ปัญหา: Mixed Content (HTTPS page loading HTTP resources)

อัพเดตไฟล์ frontend เพื่อใช้ HTTPS URLs:

```bash
# ค้นหา HTTP URLs ใน frontend
grep -r "http://" frontend/ --include="*.html" --include="*.js"

# แก้ไขให้ใช้ relative URLs หรือ HTTPS
```

---

## สรุป URLs หลังการตั้งค่า

- **Frontend:** https://porjaimassage.com
- **Admin Panel:** https://porjaimassage.com/admin/login.html
- **API:** https://porjaimassage.com/api/
- **Health Check:** https://porjaimassage.com/health

---

## Nginx Configuration Files

มี 2 ไฟล์:

1. **nginx.conf** - ใช้งานปัจจุบัน (HTTP only)
2. **nginx-with-ssl.conf** - รองรับ HTTPS (ใช้หลังจากได้ SSL certificate)

เมื่อได้ SSL certificate แล้ว:
```bash
cp nginx/nginx-with-ssl.conf nginx/nginx.conf
docker compose restart nginx
```

---

## Security Checklist

- [ ] เปลี่ยน JWT_SECRET ใน backend/.env.production
- [ ] เปลี่ยน DB_PASSWORD ใน backend/.env.production และ docker-compose.yml
- [ ] เปลี่ยน admin password ในฐานข้อมูล
- [ ] ตั้งค่า firewall (ufw) อย่างถูกต้อง
- [ ] ติดตั้ง fail2ban เพื่อป้องกัน brute force attacks
- [ ] สำรอง database เป็นประจำ
- [ ] ตรวจสอบ SSL certificate expiry date

---

## Maintenance Commands

```bash
# ดู logs
docker compose logs -f

# Restart ทั้งระบบ
docker compose restart

# Restart เฉพาะ nginx
docker compose restart nginx

# Backup database
docker compose run --rm db-backup /backup.sh

# Check disk space
df -h

# Check memory usage
free -h
```
