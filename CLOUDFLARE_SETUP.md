# คู่มือการตั้งค่า Cloudflare สำหรับ porjaimassage.com

## ข้อมูล Server

- **Public IP:** 1.1.220.184 (ใช้ IP นี้ใน DNS records)
- **Private IP:** 192.168.0.13 (ไม่ใช้)
- **Domain:** www.porjaimassage.com

---

## ขั้นตอนที่ 1: ตั้งค่า DNS Records ใน Cloudflare

### เข้าไปที่ Cloudflare Dashboard:
1. Login ที่ https://dash.cloudflare.com
2. เลือก domain: porjaimassage.com
3. ไปที่ **DNS** > **Records**

### สร้าง DNS Records:

#### Record 1: Root domain (porjaimassage.com)
```
Type: A
Name: @
IPv4 address: 1.1.220.184
Proxy status: Proxied (🟠 ส้ม) หรือ DNS only (🔧 เทา)
TTL: Auto
```

#### Record 2: www subdomain (www.porjaimassage.com)
```
Type: A
Name: www
IPv4 address: 1.1.220.184
Proxy status: Proxied (🟠 ส้ม) หรือ DNS only (🔧 เทา)
TTL: Auto
```

**คำแนะนำ:**
- ใช้ **Proxied** (สีส้ม) เพื่อใช้ CDN และ DDoS protection ของ Cloudflare (แนะนำ)
- ใช้ **DNS only** (สีเทา) ถ้าต้องการชี้ตรงไปที่ server

---

## ขั้นตอนที่ 2: ตั้งค่า SSL/TLS Mode

1. ไปที่ **SSL/TLS** > **Overview**
2. เลือก SSL/TLS encryption mode:

### ตัวเลือก SSL Mode:

**วิธีที่ 1: Flexible SSL (เริ่มใช้งานได้เร็ว - ไม่แนะนำในระยะยาว)**
```
Cloudflare <--HTTPS--> User
Cloudflare <--HTTP--> Server
```
- ✅ ใช้ได้ทันที ไม่ต้องติดตั้ง SSL ที่ server
- ❌ ไม่ปลอดภัย (HTTP ระหว่าง Cloudflare กับ server)

**วิธีที่ 2: Full SSL (แนะนำ)**
```
Cloudflare <--HTTPS--> User
Cloudflare <--HTTPS--> Server (Self-signed OK)
```
- ✅ ปลอดภัยกว่า Flexible
- ⚠️ ต้องมี SSL certificate ที่ server (ใช้ Cloudflare Origin Certificate)

**วิธีที่ 3: Full (Strict) SSL (ปลอดภัยสุด)**
```
Cloudflare <--HTTPS--> User
Cloudflare <--HTTPS--> Server (Valid certificate)
```
- ✅ ปลอดภัยที่สุด
- ⚠️ ต้องมี SSL certificate ที่ถูกต้องจาก Let's Encrypt

---

## ขั้นตอนที่ 3: ตั้งค่าเพิ่มเติมใน Cloudflare

### 3.1 เปิด Always Use HTTPS
1. ไปที่ **SSL/TLS** > **Edge Certificates**
2. เปิด **Always Use HTTPS** = ON
3. เปิด **Automatic HTTPS Rewrites** = ON

### 3.2 ตั้งค่า Firewall (ถ้าต้องการ)
1. ไปที่ **Security** > **WAF**
2. สามารถตั้งค่า Firewall rules เพิ่มเติมได้

### 3.3 ตั้งค่า Page Rules (ถ้าต้องการ)
1. ไปที่ **Rules** > **Page Rules**
2. สร้าง rule สำหรับ redirect www → non-www หรือในทางกลับกัน

---

## วิธีการเลือก: เริ่มแบบง่าย (Flexible SSL)

### ขั้นตอนสำหรับ Flexible SSL:

1. **ตั้งค่า DNS Records ใน Cloudflare** (ตามข้างต้น)
   - A record: @ → 1.1.220.184 (Proxied)
   - A record: www → 1.1.220.184 (Proxied)

2. **ตั้งค่า SSL/TLS Mode = Flexible**
   - Cloudflare Dashboard > SSL/TLS > Overview
   - เลือก "Flexible"

3. **เปิด Always Use HTTPS**
   - Cloudflare Dashboard > SSL/TLS > Edge Certificates
   - Always Use HTTPS = ON

4. **รอ DNS propagate** (5-30 นาที)

5. **ทดสอบ:**
   ```bash
   # ทดสอบ DNS
   nslookup www.porjaimassage.com

   # ทดสอบเข้าเว็บ
   curl -I https://www.porjaimassage.com
   ```

---

## วิธีการที่ดีที่สุด (Full SSL with Cloudflare Origin Certificate)

### ขั้นตอน:

#### 1. สร้าง Cloudflare Origin Certificate
1. ไปที่ **SSL/TLS** > **Origin Server**
2. คลิก **Create Certificate**
3. เลือก:
   - Key type: RSA (2048)
   - Hostnames:
     - `porjaimassage.com`
     - `*.porjaimassage.com`
   - Validity: 15 years
4. คลิก **Create**
5. **คัดลอก Certificate และ Private Key**

#### 2. บันทึก Certificates ที่ Server
```bash
cd /home/porjai/thaimassage-production/nginx/ssl

# สร้าง directory ถ้ายังไม่มี
mkdir -p /home/porjai/thaimassage-production/nginx/ssl

# บันทึก Origin Certificate
nano /home/porjai/thaimassage-production/nginx/ssl/cloudflare-origin.pem
# วาง certificate ที่คัดลอกมา

# บันทึก Private Key
nano /home/porjai/thaimassage-production/nginx/ssl/cloudflare-origin.key
# วาง private key ที่คัดลอกมา

# ตั้งค่า permissions
chmod 644 /home/porjai/thaimassage-production/nginx/ssl/cloudflare-origin.pem
chmod 600 /home/porjai/thaimassage-production/nginx/ssl/cloudflare-origin.key
```

#### 3. อัพเดต Nginx Config
```bash
cd /home/porjai/thaimassage-production

# Backup config เดิม
cp nginx/nginx.conf nginx/nginx.conf.backup

# สร้าง config ใหม่สำหรับ Cloudflare
nano nginx/nginx.conf
```

ใช้ config นี้:
```nginx
user nginx;
worker_processes auto;
error_log /var/log/nginx/error.log warn;
pid /var/run/nginx.pid;

events {
    worker_connections 1024;
}

http {
    include /etc/nginx/mime.types;
    default_type application/octet-stream;

    log_format main '$remote_addr - $remote_user [$time_local] "$request" '
                    '$status $body_bytes_sent "$http_referer" '
                    '"$http_user_agent" "$http_x_forwarded_for"';

    access_log /var/log/nginx/access.log main;

    sendfile on;
    tcp_nopush on;
    tcp_nodelay on;
    keepalive_timeout 65;
    types_hash_max_size 2048;
    client_max_body_size 20M;

    gzip on;
    gzip_vary on;
    gzip_proxied any;
    gzip_comp_level 6;
    gzip_types text/plain text/css text/xml text/javascript application/json application/javascript application/xml+rss;

    # Get real IP from Cloudflare
    set_real_ip_from 173.245.48.0/20;
    set_real_ip_from 103.21.244.0/22;
    set_real_ip_from 103.22.200.0/22;
    set_real_ip_from 103.31.4.0/22;
    set_real_ip_from 141.101.64.0/18;
    set_real_ip_from 108.162.192.0/18;
    set_real_ip_from 190.93.240.0/20;
    set_real_ip_from 188.114.96.0/20;
    set_real_ip_from 197.234.240.0/22;
    set_real_ip_from 198.41.128.0/17;
    set_real_ip_from 162.158.0.0/15;
    set_real_ip_from 104.16.0.0/13;
    set_real_ip_from 104.24.0.0/14;
    set_real_ip_from 172.64.0.0/13;
    set_real_ip_from 131.0.72.0/22;
    set_real_ip_from 2400:cb00::/32;
    set_real_ip_from 2606:4700::/32;
    set_real_ip_from 2803:f800::/32;
    set_real_ip_from 2405:b500::/32;
    set_real_ip_from 2405:8100::/32;
    set_real_ip_from 2a06:98c0::/29;
    set_real_ip_from 2c0f:f248::/32;
    real_ip_header CF-Connecting-IP;

    # Upstream backend server
    upstream backend {
        server backend:3000;
    }

    # HTTP Server
    server {
        listen 80;
        server_name porjaimassage.com www.porjaimassage.com;
        root /usr/share/nginx/html;
        index index.html;

        # Frontend static files
        location / {
            try_files $uri $uri/ /index.html;
        }

        # Admin pages
        location /admin {
            try_files $uri $uri/ /admin/login.html;
        }

        # Serve uploaded files directly
        location ^~ /uploads/ {
            alias /usr/share/nginx/uploads/;
            include /etc/nginx/mime.types;
            default_type application/octet-stream;
            expires 1y;
            add_header Cache-Control "public, immutable";
            add_header 'Access-Control-Allow-Origin' '*' always;
        }

        # API proxy to backend
        location /api {
            proxy_pass http://backend;
            proxy_http_version 1.1;
            proxy_set_header Upgrade $http_upgrade;
            proxy_set_header Connection 'upgrade';
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
            proxy_cache_bypass $http_upgrade;

            add_header 'Access-Control-Allow-Origin' '*' always;
            add_header 'Access-Control-Allow-Methods' 'GET, POST, PUT, DELETE, OPTIONS' always;
            add_header 'Access-Control-Allow-Headers' 'DNT,User-Agent,X-Requested-With,If-Modified-Since,Cache-Control,Content-Type,Range,Authorization' always;
        }

        # Health check endpoint
        location /health {
            access_log off;
            return 200 "healthy\n";
            add_header Content-Type text/plain;
        }

        # Cache static assets
        location ~* \.(jpg|jpeg|png|gif|ico|css|js|svg|woff|woff2|ttf|eot)$ {
            expires 1y;
            add_header Cache-Control "public, immutable";
        }
    }

    # HTTPS Server (with Cloudflare Origin Certificate)
    server {
        listen 443 ssl http2;
        server_name porjaimassage.com www.porjaimassage.com;
        root /usr/share/nginx/html;
        index index.html;

        # Cloudflare Origin Certificate
        ssl_certificate /etc/nginx/ssl/cloudflare-origin.pem;
        ssl_certificate_key /etc/nginx/ssl/cloudflare-origin.key;

        # SSL configuration
        ssl_protocols TLSv1.2 TLSv1.3;
        ssl_ciphers HIGH:!aNULL:!MD5;
        ssl_prefer_server_ciphers on;

        # Frontend static files
        location / {
            try_files $uri $uri/ /index.html;
        }

        # Admin pages
        location /admin {
            try_files $uri $uri/ /admin/login.html;
        }

        # Serve uploaded files directly
        location ^~ /uploads/ {
            alias /usr/share/nginx/uploads/;
            include /etc/nginx/mime.types;
            default_type application/octet-stream;
            expires 1y;
            add_header Cache-Control "public, immutable";
            add_header 'Access-Control-Allow-Origin' '*' always;
        }

        # API proxy to backend
        location /api {
            proxy_pass http://backend;
            proxy_http_version 1.1;
            proxy_set_header Upgrade $http_upgrade;
            proxy_set_header Connection 'upgrade';
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
            proxy_cache_bypass $http_upgrade;

            add_header 'Access-Control-Allow-Origin' '*' always;
            add_header 'Access-Control-Allow-Methods' 'GET, POST, PUT, DELETE, OPTIONS' always;
            add_header 'Access-Control-Allow-Headers' 'DNT,User-Agent,X-Requested-With,If-Modified-Since,Cache-Control,Content-Type,Range,Authorization' always;
        }

        # Health check endpoint
        location /health {
            access_log off;
            return 200 "healthy\n";
            add_header Content-Type text/plain;
        }

        # Cache static assets
        location ~* \.(jpg|jpeg|png|gif|ico|css|js|svg|woff|woff2|ttf|eot)$ {
            expires 1y;
            add_header Cache-Control "public, immutable";
        }
    }
}
```

#### 4. Restart Nginx
```bash
docker compose restart nginx
```

#### 5. ตั้งค่า Cloudflare SSL Mode = Full
1. Cloudflare Dashboard > SSL/TLS > Overview
2. เลือก **Full** (not Full Strict)

---

## การตรวจสอบและแก้ไขปัญหา

### ตรวจสอบ DNS
```bash
# จาก server
nslookup www.porjaimassage.com

# จาก browser developer tools
# เปิด Console แล้วพิมพ์:
# await fetch('https://www.porjaimassage.com/health')
```

### ตรวจสอบว่า Cloudflare ทำงาน
1. เปิด browser developer tools (F12)
2. ไปที่ tab Network
3. เข้า https://www.porjaimassage.com
4. ดูที่ Response Headers ควรเห็น:
   - `cf-ray: ...`
   - `cf-cache-status: ...`
   - `server: cloudflare`

### ปัญหา: ERR_TOO_MANY_REDIRECTS
**สาเหตุ:** SSL/TLS mode ไม่ตรงกับการตั้งค่า nginx

**แก้ไข:**
- ถ้าใช้ Flexible SSL: nginx ต้อง listen port 80 อย่างเดียว
- ถ้าใช้ Full SSL: nginx ต้อง listen ทั้ง 80 และ 443

### ปัญหา: 525 SSL Handshake Failed
**สาเหตุ:** nginx ไม่มี SSL certificate หรือ certificate ไม่ถูกต้อง

**แก้ไข:**
- ใช้ Flexible SSL (ชั่วคราว)
- หรือติดตั้ง Cloudflare Origin Certificate

---

## สรุป: ขั้นตอนที่แนะนำ (Quick Start)

### วิธีที่เร็วที่สุด (ใช้ Flexible SSL):

1. **ตั้งค่า DNS ใน Cloudflare:**
   ```
   A record: @ → 1.1.220.184 (Proxied)
   A record: www → 1.1.220.184 (Proxied)
   ```

2. **ตั้งค่า SSL Mode = Flexible**

3. **เปิด Always Use HTTPS**

4. **ไม่ต้องแก้ไข nginx config** (ใช้ของเดิมที่ listen port 80)

5. **รอ 5-30 นาที แล้วทดสอบ**
   ```bash
   curl -I https://www.porjaimassage.com
   ```

6. **เข้าเว็บ:** https://www.porjaimassage.com

---

## หมายเหตุสำคัญ

- ถ้าใช้ Cloudflare Proxied (สีส้ม): IP ที่เห็นจะเป็น IP ของ Cloudflare ไม่ใช่ของ server
- Cloudflare จะช่วย cache content และป้องกัน DDoS
- SSL certificate จะจัดการโดย Cloudflare อัตโนมัติ
- ใช้ Full SSL แทน Flexible SSL เพื่อความปลอดภัยมากขึ้น
