# Production Initial Data Documentation

This document describes the initial data included in the production database.

## 📊 Data Overview

The production database (`database/init.sql`) includes complete initial data exported from the development environment, providing a ready-to-use starting point for the website.

### Data Statistics

| Table | Records | Description |
|-------|---------|-------------|
| `translations` | 258 | Multi-language content (5 languages) |
| `about_content` | 5 | About page content (all languages) |
| `services` | 6 | Service catalog with descriptions |
| `media_files` | 12 | Uploaded images and QR codes |
| `site_settings` | 15 | Website configuration settings |
| `admin_users` | 1 | Default admin account |
| `bookings` | 0 | Empty (for customer bookings) |

**Total: 297 records** across 7 tables

---

## 🗄️ Detailed Data Contents

### 1. Translations (258 records)

Multi-language translations for the entire website interface.

**Languages:**
- 🇹🇭 Thai (th) - 52 keys
- 🇬🇧 English (en) - 52 keys
- 🇨🇳 Chinese (zh) - 52 keys
- 🇰🇷 Korean (ko) - 52 keys
- 🇯🇵 Japanese (ja) - 50 keys

**Translation Keys Include:**
- Navigation: `nav.home`, `nav.services`, `nav.about`, etc.
- Services: `services.title`, `services.description`, etc.
- Booking: `booking.form`, `booking.submit`, etc.
- Admin: `admin.dashboard`, `admin.login`, etc.

---

### 2. About Content (5 records)

Complete "About Us" page content in all supported languages.

**Content for Each Language:**
- Store name: "ร้านนวดพอใจ" / "Porjai Massage"
- Store description
- Business hours
- Location information
- Contact details

**Languages:** Thai, English, Chinese, Korean, Japanese

---

### 3. Services (6 records)

Complete service catalog with multilingual descriptions.

| ID | Service Name (TH) | Service Name (EN) | Price | Duration | Image Slot |
|----|------------------|------------------|-------|----------|------------|
| 2 | นวดไทย | Thai Massage | 350 THB | 60/90/120 min | service_2 |
| 6 | นวดเท้า | Foot Massage | 300 THB | 60/90/120 min | service_3 |
| 4 | นวดคอบ่าไหล่ | Shoulder Massage | 200 THB | 30/60 min | service_4 |
| 7 | นวดน้ำมัน | Oil Massage | 400 THB | 60/90/120 min | service_5 |
| 8 | นวดอโรม่า | Aroma Massage | 500 THB | 90/120 min | service_6 |
| 9 | นวดประคบ | Herbal Compress | 450 THB | 90/120 min | service_7 |

**Each service includes:**
- Name in 5 languages (TH, EN, ZH, KO, JA)
- Description in 5 languages
- Pricing
- Duration options
- Associated image slot
- Active status
- Display order

---

### 4. Media Files (12 records)

Uploaded images including service photos, QR codes, logo, and hero image.

#### Service Images (6 files)
- `service_2` - Thai Massage (532 KB)
- `service_3` - Foot Massage (407 KB)
- `service_4` - Shoulder Massage (460 KB)
- `service_5` - Oil Massage (407 KB)
- `service_6` - Aroma Massage (357 KB)
- `service_7` - Herbal Compress (464 KB)

#### QR Codes (2 files)
- `qr_line` - LINE QR Code (42 KB)
- `qr_wechat` - WeChat QR Code (167 KB)

#### Branding (2 files)
- `logo` - Shop Logo (15 KB)
- `hero_background` - Hero Section Background (860 KB)

#### Other (2 files)
- Default icon for staff (14 KB)
- Gallery image (80 KB)

**Total Size:** ~3.7 MB

**All images are located in:** `production/backend/uploads/media/`

---

### 5. Site Settings (15 records)

Website configuration settings.

| Setting Key | Value | Description |
|------------|-------|-------------|
| `site_name` | ร้านนวดพอใจ | Store name |
| `site_phone` | 02-xxx-xxxx | Contact phone |
| `site_email` | info@porjai.com | Contact email |
| `site_address` | Bangkok, Thailand | Store address |
| `business_hours` | 10:00 - 22:00 | Opening hours |
| `line_id` | @porjai | LINE Official ID |
| `wechat_id` | porjai_massage | WeChat ID |
| `facebook_url` | - | Facebook page |
| `instagram_url` | - | Instagram account |
| `google_maps_url` | - | Google Maps link |
| `booking_advance_days` | 30 | Max booking advance |
| `booking_slots_per_hour` | 4 | Available slots |
| `currency` | THB | Currency code |
| `tax_rate` | 0 | Tax percentage |
| `service_charge` | 0 | Service charge % |

---

### 6. Admin Users (1 record)

Default administrator account for initial access.

**Username:** `admin`
**Password:** `admin123`
**Created:** 2025-12-06

**⚠️ IMPORTANT SECURITY NOTE:**

This is a default account with a simple password. **You MUST change this password immediately after first login:**

1. Login to admin panel
2. Go to Settings or User Management
3. Change password to a strong password (12+ characters, mixed case, numbers, symbols)

Alternatively, update the password hash in the database using bcrypt:

```bash
# Generate new password hash
docker-compose exec backend node -e "
const bcrypt = require('bcryptjs');
bcrypt.hash('YourNewSecurePassword', 12, (err, hash) => {
  console.log(hash);
});
"

# Update in database
docker-compose exec db psql -U thaimassage_user -d thaimassage -c \
  "UPDATE admin_users SET password = 'PASTE_HASH_HERE' WHERE username = 'admin';"
```

---

### 7. Bookings (0 records)

The bookings table starts empty. Customer bookings will be added through:
- Frontend booking form
- Admin panel manual entry

---

## 🔄 Data Source

All initial data was exported from the **develop** environment on 2025-12-07 using:

```bash
docker exec thaimassage-db pg_dump -U thaimassage_user -d thaimassage \
  --clean --if-exists --inserts > database/init.sql
```

This ensures production starts with the same content, images, and configuration that was tested in development.

---

## 🚀 Using Initial Data

### First Deployment

When you first deploy production:

1. **Database automatically initializes** with all data from `init.sql`
2. **Images are already in place** at `backend/uploads/media/`
3. **Website is ready to use** with:
   - All services visible
   - All translations working
   - Admin login functional
   - QR codes displayed

### Updating Initial Data

If you want to update the initial data in the future:

1. Make changes in **develop** environment
2. Test thoroughly
3. Export new data:
   ```bash
   cd develop
   docker exec thaimassage-db pg_dump -U thaimassage_user -d thaimassage \
     --clean --if-exists --inserts > ../production/database/init.sql
   ```
4. Copy any new images:
   ```bash
   cp -r develop/backend/uploads/media/* production/backend/uploads/media/
   ```
5. Commit changes

---

## 📝 Data Verification

To verify the initial data loaded correctly:

```bash
# Check record counts
docker-compose exec db psql -U thaimassage_user -d thaimassage -c "
  SELECT
    'translations' as table_name, COUNT(*) as records FROM translations
  UNION ALL SELECT 'about_content', COUNT(*) FROM about_content
  UNION ALL SELECT 'services', COUNT(*) FROM services
  UNION ALL SELECT 'media_files', COUNT(*) FROM media_files
  UNION ALL SELECT 'site_settings', COUNT(*) FROM site_settings
  UNION ALL SELECT 'admin_users', COUNT(*) FROM admin_users
  UNION ALL SELECT 'bookings', COUNT(*) FROM bookings;
"
```

Expected output:
```
  table_name   | records
---------------+---------
 translations  |     258
 about_content |       5
 services      |       6
 media_files   |      12
 site_settings |      15
 admin_users   |       1
 bookings      |       0
```

---

## ⚠️ Important Notes

1. **Change Admin Password** - Default password is `admin123` (not secure!)
2. **Update Settings** - Review and update contact information in `site_settings`
3. **Test Services** - Verify all services display correctly with images
4. **Check Translations** - Test website in all 5 languages
5. **Backup Immediately** - Create first backup after deployment:
   ```bash
   docker-compose run --rm db-backup /backup.sh
   ```

---

## 📞 Support

For questions about initial data:
- See [README.md](README.md) for deployment guide
- See [PRODUCTION_SUMMARY.md](PRODUCTION_SUMMARY.md) for complete features

---

**Generated:** 2025-12-07
**Data Source:** develop environment
**Total Records:** 297
**Total Images:** 12 files (3.7 MB)
