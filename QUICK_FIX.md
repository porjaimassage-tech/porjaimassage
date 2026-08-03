# แก้ปัญหาด่วน: www.porjaimassage.com เปิดไม่ได้

## ปัญหา
- เปิดผ่าน IP: http://192.168.0.13 ✅ เปิดได้
- เปิดผ่าน domain: www.porjaimassage.com ❌ เปิดไม่ได้

## สาเหตุ
DNS ยังไม่ได้ตั้งค่าใน Cloudflare หรือชี้ไป IP ผิด

---

## วิธีแก้ไข (3 ขั้นตอน - ใช้เวลา 5 นาที)

### ขั้นที่ 1: ตั้งค่า DNS Records ใน Cloudflare

1. เข้า https://dash.cloudflare.com
2. เลือก domain: **porjaimassage.com**
3. ไปที่ **DNS** → **Records**
4. สร้าง 2 records:

**Record 1:**
```
Type: A
Name: @
IPv4 address: 1.1.220.184
Proxy status: ✅ Proxied (สีส้ม)
```

**Record 2:**
```
Type: A
Name: www
IPv4 address: 1.1.220.184
Proxy status: ✅ Proxied (สีส้ม)
```

### ขั้นที่ 2: ตั้งค่า SSL/TLS

1. ไปที่ **SSL/TLS** → **Overview**
2. เลือก **Flexible**

### ขั้นที่ 3: เปิด Always Use HTTPS

1. ไปที่ **SSL/TLS** → **Edge Certificates**
2. เปิด **Always Use HTTPS** = ON

---

## รอผล

รอ DNS propagate: **5-30 นาที**

ในระหว่างนี้ทดสอบด้วยคำสั่ง:
```bash
# ทดสอบ DNS (ควรเห็น IP ของ Cloudflare)
nslookup www.porjaimassage.com

# ทดสอบเข้าเว็บ
curl -I https://www.porjaimassage.com
```

---

## ทดสอบว่าใช้งานได้

เปิด browser ไปที่:
- ✅ https://www.porjaimassage.com
- ✅ https://porjaimassage.com

ทั้ง 2 ลิงก์ควรทำงานได้

---

## ตรวจสอบว่าผ่าน Cloudflare

1. เปิด browser developer tools (F12)
2. ไปที่ tab **Network**
3. Refresh หน้าเว็บ
4. คลิกที่ request แรก
5. ดูที่ **Response Headers** ควรเห็น:
   - `server: cloudflare` ✅
   - `cf-ray: ...` ✅

---

## ถ้ายังไม่ได้

### ตรวจสอบ DNS
```bash
nslookup www.porjaimassage.com
```

ควรเห็น IP ของ Cloudflare (เช่น 104.x.x.x หรือ 172.x.x.x)

### ถ้า DNS ยังไม่เปลี่ยน
- รออีก 10-30 นาที
- ลอง flush DNS cache:
  - Windows: `ipconfig /flushdns`
  - Mac: `sudo killall -HUP mDNSResponder`
  - Linux: `sudo systemd-resolve --flush-caches`

### ถ้าเจอ Error: ERR_TOO_MANY_REDIRECTS
แก้ไขโดยเปลี่ยน SSL/TLS Mode:
1. Cloudflare Dashboard → SSL/TLS → Overview
2. เปลี่ยนเป็น **Flexible**

---

## สรุป Settings ที่ถูกต้อง

### Cloudflare DNS:
```
@ (root)  → A → 1.1.220.184 (Proxied)
www       → A → 1.1.220.184 (Proxied)
```

### Cloudflare SSL/TLS:
```
Mode: Flexible
Always Use HTTPS: ON
```

### Server:
```
Public IP: 1.1.220.184
Private IP: 192.168.0.13
Nginx: ทำงานบน port 80 และ 443
```

---

## ช่วยเหลือเพิ่มเติม

ดูคู่มือฉบับสมบูรณ์ที่: [CLOUDFLARE_SETUP.md](CLOUDFLARE_SETUP.md)

---

## Screenshot ตัวอย่าง DNS Settings ที่ถูกต้อง

```
┌────────┬──────┬──────────────────┬────────┬─────────┐
│ Type   │ Name │ Content          │ Proxy  │ TTL     │
├────────┼──────┼──────────────────┼────────┼─────────┤
│ A      │ @    │ 1.1.220.184      │ 🟠 Yes │ Auto    │
│ A      │ www  │ 1.1.220.184      │ 🟠 Yes │ Auto    │
└────────┴──────┴──────────────────┴────────┴─────────┘
```

🟠 = Proxied (สีส้ม) - แนะนำ
🔧 = DNS only (สีเทา) - ใช้เมื่อต้องการ IP จริง
