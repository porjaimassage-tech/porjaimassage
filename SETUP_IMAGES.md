# คู่มือการตั้งค่ารูปภาพสำหรับ Production

## ปัญหา
ฐานข้อมูลมีข้อมูลรูปภาพ แต่ไฟล์รูปจริงยังไม่ได้ถูกคัดลอกมา

## วิธีแก้ไข (เลือก 1 จาก 3 วิธี)

### วิธีที่ 1: คัดลอกรูปจาก Development Server (แนะนำ)

ถ้าคุณมี development server ที่มีรูปอยู่แล้ว:

```bash
# ที่ development server
cd /path/to/development/backend
tar -czf uploads-backup.tar.gz uploads/

# คัดลอกไฟล์มาที่ production
scp uploads-backup.tar.gz user@production-server:/home/porjai/thaimassage-production/backend/

# ที่ production server
cd /home/porjai/thaimassage-production/backend
tar -xzf uploads-backup.tar.gz
sudo chown -R root:root uploads/
sudo chmod -R 755 uploads/
```

### วิธีที่ 2: อัพโหลดรูปใหม่ผ่าน Admin Panel

1. เข้า Admin Panel: `http://your-server-ip/admin/login.html`
2. Login ด้วย username และ password ที่ตั้งไว้
3. ไปที่ Media Library
4. อัพโหลดรูปใหม่และกำหนดให้กับ slots ต่างๆ:
   - Logo
   - Hero Background
   - Service images (service_1 ถึง service_8)
   - Gallery images (about_gallery_1 ถึง about_gallery_5)
   - QR Codes (LINE และ WeChat)

### วิธีที่ 3: ล้างข้อมูลรูปเดิมและเริ่มใหม่

```bash
# เชื่อมต่อกับ database
docker exec -it thaimassage-prod-db psql -U thaimassage_user -d thaimassage

# ล้างข้อมูลรูปเดิม
DELETE FROM media_files;
UPDATE translations SET translation_value = NULL WHERE translation_key LIKE 'qr_code%';

# ออกจาก psql
\q
```

จากนั้นอัพโหลดรูปใหม่ผ่าน Admin Panel

## ตรวจสอบสถานะ

```bash
# ตรวจสอบว่ามีรูปใน uploads directory
ls -la /home/porjai/thaimassage-production/backend/uploads/media/
ls -la /home/porjai/thaimassage-production/backend/uploads/qrcodes/

# ทดสอบเข้าถึงรูป
curl -I http://localhost/uploads/media/test-image.jpg
```

## หมายเหตุ

- รูปภาพจะถูกเก็บใน `/home/porjai/thaimassage-production/backend/uploads/`
- Container backend mount โฟลเดอร์นี้เป็น volume
- Nginx จะ proxy request `/uploads/*` ไปที่ backend
- ตรวจสอบให้แน่ใจว่า permissions ถูกต้อง (755 สำหรับ directory, 644 สำหรับไฟล์)
