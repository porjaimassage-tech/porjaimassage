# แก้ปัญหา: รูปภาพแสดงไม่ถูกต้องเมื่อใช้ Domain

## ปัญหา
- เปิดด้วย IP (192.168.0.13) → รูปแสดงได้ ✅
- เปิดด้วย domain (www.porjaimassage.com) → รูปแสดงไม่ได้ ❌

---

## สาเหตุที่เป็นไปได้

### 1. Mixed Content (HTTPS loading HTTP resources)
**อาการ:**
- Browser แสดง HTTPS (🔒)
- แต่รูปภาพโหลดจาก HTTP

**สาเหตุ:**
- Cloudflare ใช้ HTTPS ไปหา user
- แต่ server ใช้ HTTP
- Browser block HTTP images ใน HTTPS page (Mixed Content)

**ตรวจสอบ:**
1. เปิด Browser Developer Tools (F12)
2. ไปที่ tab **Console**
3. ดูว่ามี error:
   ```
   Mixed Content: The page at 'https://...' was loaded over HTTPS,
   but requested an insecure image 'http://...'. This request has been blocked.
   ```

**วิธีแก้:**
- เปลี่ยน SSL/TLS mode ใน Cloudflare เป็น **Flexible**
- หรือติดตั้ง SSL certificate ที่ server และใช้ **Full** mode

---

### 2. Cloudflare Cache (รูปเก่าที่ยังไม่มี)
**อาการ:**
- รูปใหม่ที่อัพโหลดไม่แสดง
- หรือแสดง 404 Not Found

**สาเหตุ:**
- Cloudflare cache รูปเก่าที่ยังไม่มี
- DNS ยังไม่ propagate เต็มที่

**วิธีแก้:**
1. **Purge Cache ใน Cloudflare:**
   - Dashboard → Caching → Configuration
   - คลิก **Purge Everything**

2. **Bypass Cache:**
   - ใช้ query string: `?v=1`
   - เช่น: `https://www.porjaimassage.com/uploads/media/image.jpg?v=1`

3. **ปิด Cache สำหรับ /uploads/ (ชั่วคราว):**
   - Dashboard → Rules → Page Rules
   - สร้าง rule: `www.porjaimassage.com/uploads/*`
   - Setting: **Cache Level = Bypass**

---

### 3. CORS Issues
**อาการ:**
- Console แสดง CORS error

**สาเหตุ:**
- Browser block รูปจาก domain อื่น

**วิธีแก้:**
- ตรวจสอบ nginx config มี CORS headers (มีอยู่แล้วใน config ปัจจุบัน)

---

### 4. Relative Path Issues
**อาการ:**
- รูปโหลด URL ผิด

**สาเหตุ:**
- Frontend ใช้ relative path `/uploads/...`
- Path อาจไม่ถูกต้องกับ domain

**ตรวจสอบ:**
1. เปิด Browser Developer Tools (F12)
2. ไปที่ tab **Network**
3. ดู Request URL ของรูป
4. ตรวจสอบว่า URL ถูกต้องหรือไม่

---

## วิธีแก้ปัญหา (แนะนำ)

### วิธีที่ 1: ตั้งค่า Cloudflare ให้ถูกต้อง (แนะนำ)

#### ขั้นที่ 1: ตั้งค่า SSL/TLS Mode
1. Cloudflare Dashboard → SSL/TLS → Overview
2. เลือก **Flexible**

#### ขั้นที่ 2: Purge Cache
1. Cloudflare Dashboard → Caching → Configuration
2. คลิก **Purge Everything**
3. รอ 1-2 นาที

#### ขั้นที่ 3: ทดสอบ
```bash
# ทดสอบรูปผ่าน domain
curl -I https://www.porjaimassage.com/uploads/media/media-1765003224677-18761627.jpg

# ควรได้ HTTP 200 และ Content-Type: image/jpeg
```

---

### วิธีที่ 2: ปิด Cloudflare Proxy ชั่วคราว (ทดสอบ)

1. Cloudflare Dashboard → DNS → Records
2. คลิกที่ cloud icon (🟠) ของ www record
3. เปลี่ยนเป็น **DNS only** (🔧 สีเทา)
4. รอ 5 นาที แล้วทดสอบ

ถ้ารูปแสดงได้ = ปัญหาอยู่ที่ Cloudflare settings

---

### วิธีที่ 3: ใช้ Development Mode (ทดสอบ)

1. Cloudflare Dashboard → Caching → Configuration
2. เปิด **Development Mode** (3 hours)
3. ทดสอบรูปภาพ
4. Development Mode จะ bypass cache ทั้งหมด

---

### วิธีที่ 4: ตรวจสอบและแก้ไข nginx (ถ้าจำเป็น)

ถ้าใช้ HTTPS ที่ server, ต้องแก้ nginx config:

```bash
cd /home/porjai/thaimassage-production

# Backup config
cp nginx/nginx.conf nginx/nginx.conf.backup

# แก้ไข location /uploads/
nano nginx/nginx.conf
```

เพิ่ม header เหล่านี้:
```nginx
location ^~ /uploads/ {
    alias /usr/share/nginx/uploads/;

    # เพิ่ม headers เหล่านี้
    add_header 'Access-Control-Allow-Origin' '*' always;
    add_header 'Access-Control-Allow-Methods' 'GET, OPTIONS' always;
    add_header 'Access-Control-Allow-Headers' '*' always;

    # ถ้า request เป็น OPTIONS
    if ($request_method = 'OPTIONS') {
        return 204;
    }
}
```

Restart nginx:
```bash
docker compose restart nginx
```

---

## การตรวจสอบและ Debug

### ขั้นที่ 1: เปิด Browser Console
1. เปิดเว็บ: https://www.porjaimassage.com
2. กด F12 (Developer Tools)
3. ไปที่ tab **Console**
4. ดู error messages

**Error ที่พบบ่อย:**
```
Mixed Content: ...  → แก้ด้วย SSL/TLS Flexible mode
CORS policy: ...    → แก้ด้วย CORS headers
404 Not Found       → แก้ด้วย Purge Cache
```

### ขั้นที่ 2: ตรวจสอบ Network
1. กด F12 → tab **Network**
2. Filter: **Img** (แสดงเฉพาะรูป)
3. Refresh หน้าเว็บ
4. ดูรูปไหน fail (สีแดง)
5. คลิกที่รูปที่ fail
6. ดู:
   - **Request URL** (URL ถูกต้องหรือไม่?)
   - **Status Code** (200 = OK, 404 = Not Found, etc.)
   - **Response Headers**

### ขั้นที่ 3: ทดสอบรูปโดยตรง
เปิด URL ของรูปโดยตรงใน browser:
```
https://www.porjaimassage.com/uploads/media/media-1765003224677-18761627.jpg
```

ถ้าเปิดได้ = รูปมีอยู่ แต่ frontend โหลดไม่ได้ (CORS, Mixed Content)
ถ้าเปิดไม่ได้ = รูปไม่มีหรือ path ผิด

---

## วิธีทดสอบแบบละเอียด

### ทดสอบ 1: ผ่าน curl
```bash
# ทดสอบ HTTP
curl -I http://www.porjaimassage.com/uploads/media/media-1765003224677-18761627.jpg

# ทดสอบ HTTPS (ถ้ามี SSL)
curl -I https://www.porjaimassage.com/uploads/media/media-1765003224677-18761627.jpg

# ดาวน์โหลดรูปจริง
curl -o test.jpg https://www.porjaimassage.com/uploads/media/media-1765003224677-18761627.jpg

# ตรวจสอบไฟล์
file test.jpg
```

### ทดสอบ 2: ตรวจสอบ DNS
```bash
nslookup www.porjaimassage.com

# ควรเห็น IP ของ Cloudflare (ถ้า Proxied)
# หรือ 1.1.220.184 (ถ้า DNS only)
```

### ทดสอบ 3: ตรวจสอบจาก Server
```bash
# เข้า server แล้วทดสอบ
curl -I http://localhost/uploads/media/media-1765003224677-18761627.jpg

# ควรได้ 200 OK
```

---

## สรุปขั้นตอนแก้ปัญหา

### Quick Fix (5 นาที):
1. ✅ Cloudflare → SSL/TLS → **Flexible** mode
2. ✅ Cloudflare → Caching → **Purge Everything**
3. ✅ รอ 2 นาที แล้ว refresh browser (Ctrl+F5)

### ถ้ายังไม่ได้:
1. ✅ เปิด Browser Console (F12) ดู error
2. ✅ ตรวจสอบ Network tab ดูว่ารูปไหน fail
3. ✅ ทดสอบเปิดรูปโดยตรงใน browser
4. ✅ Purge browser cache: Ctrl+Shift+Delete

### ถ้ายังไม่ได้อีก:
1. ✅ ปิด Cloudflare Proxy (DNS only mode) ทดสอบ
2. ✅ เปิด Development Mode ใน Cloudflare
3. ✅ ตรวจสอบ nginx logs: `docker compose logs nginx`

---

## FAQ

**Q: ทำไมเปิดด้วย IP ได้แต่ domain ไม่ได้?**
A: เพราะ Cloudflare cache หรือ SSL/TLS mode ไม่ตรงกัน

**Q: รูปเก่าแสดงได้ แต่รูปใหม่ไม่แสดง?**
A: Cloudflare cache รูปเก่า → Purge cache

**Q: Console แสดง Mixed Content error?**
A: ใช้ Flexible SSL mode ใน Cloudflare

**Q: ทุกอย่างลองแล้วยังไม่ได้?**
A: ปิด Cloudflare Proxy ชั่วคราว (DNS only) แล้วทดสอบ
