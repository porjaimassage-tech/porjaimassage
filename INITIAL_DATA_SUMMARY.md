# Initial Data Summary

This production build includes all data from the development database as of **December 7, 2025**.

## Database Contents

### 1. Translations (263 records)
Complete multilingual support for 5 languages:
- 🇹🇭 Thai (th)
- 🇬🇧 English (en)
- 🇨🇳 Chinese (zh)
- 🇰🇷 Korean (ko)
- 🇯🇵 Japanese (ja)

**Latest additions:**
- `btn_show_less` - "Show Less" button translations for all languages

### 2. Image Slots
Predefined image slots for website:
- `hero_background` - Hero section background
- `about_image` - About section image (deprecated, using gallery slider now)
- `about_gallery_1` to `about_gallery_5` - About section gallery slider (5 slots)
- `service_1` to `service_8` - Service images (8 slots)
- `logo` - Website logo
- `favicon` - Browser favicon
- `qr_line` - LINE QR Code
- `qr_wechat` - WeChat QR Code

### 3. Services
All service packages configured with:
- Multilingual titles and descriptions
- Duration and pricing
- Image slot assignments
- Active/inactive status
- Display order
- Popular service flags

### 4. Media Files
All uploaded media files with:
- File URLs and paths
- Original filenames
- File types (image/jpeg, image/png, etc.)
- Categories and slot assignments
- Alt text for accessibility
- Upload timestamps

**Note:** Media files are stored in `backend/uploads/` directory

### 5. Site Settings
Global website settings:
- Contact information (address, phone)
- Social media links (Facebook, Instagram, LINE, WeChat, Douyin, WhatsApp, YouTube)
- Google Maps integration
- QR codes for LINE and WeChat
- Social media enable/disable toggles

### 6. About Content
Custom about section content for each language:
- Multilingual HTML content
- Structured sections (title, paragraphs, bullet points)
- Editable from admin panel

### 7. Admin Users
Default admin account:
- **Username:** admin
- **Password:** admin123
- **⚠️ CHANGE THIS IMMEDIATELY AFTER DEPLOYMENT!**

### 8. Bookings
Sample booking records (if any from development/testing)

## Features Included

### Frontend Features
✅ Responsive design (mobile, tablet, desktop)
✅ Multilingual support (5 languages)
✅ Language switcher with auto-detection
✅ Gallery slider in About section (5 images)
✅ Services grid with toggle show more/less
✅ Booking form with validation
✅ Contact information display
✅ QR codes for LINE and WeChat
✅ Google Maps integration
✅ Social media links
✅ Smooth animations and transitions
✅ Touch/swipe support for gallery

### Admin Panel Features
✅ Secure login system
✅ Dashboard overview
✅ Services management (CRUD)
✅ Media library (upload, edit, delete, assign to slots)
✅ Image slots management
✅ Translations management
✅ Site settings configuration
✅ About content editor (WYSIWYG)
✅ Bookings management
✅ Admin user management

### Backend Features
✅ RESTful API
✅ PostgreSQL database
✅ File upload handling
✅ Image optimization
✅ JWT authentication
✅ CORS configuration
✅ Error handling
✅ Input validation
✅ Health check endpoint
✅ Logging

### DevOps Features
✅ Docker containerization
✅ Docker Compose orchestration
✅ Nginx reverse proxy
✅ Automatic database initialization
✅ Health checks for all services
✅ Log rotation
✅ Automated backup script
✅ Production-ready configuration

## Database Size
**Total size:** ~77KB (compressed)

## File Structure
```
production/
├── backend/              # Node.js API server
│   ├── server.js
│   ├── package.json
│   ├── Dockerfile
│   └── .env.production
├── frontend/             # Static HTML/CSS/JS
│   ├── index.html
│   ├── admin/
│   ├── css/
│   └── js/
├── nginx/               # Nginx configuration
│   └── nginx.conf
├── database/            # Database initialization
│   └── init.sql        # Current database dump (77KB)
├── scripts/             # Utility scripts
│   └── backup.sh       # Database backup script
├── backups/             # Database backups (created at runtime)
├── docker-compose.yml   # Docker services configuration
├── deploy.sh           # Automated deployment script
├── .env                # Environment variables
└── README_DEPLOYMENT.md # Deployment guide
```

## Deployment Notes

1. **Database:** PostgreSQL 15-alpine
2. **Backend:** Node.js with Express
3. **Frontend:** Static files served by Nginx
4. **Reverse Proxy:** Nginx
5. **Container Orchestration:** Docker Compose

## Security Considerations

⚠️ **IMPORTANT SECURITY ACTIONS AFTER DEPLOYMENT:**

1. **Change default admin password** (admin/admin123)
2. **Update database password** in `.env` file
3. **Generate strong JWT secret** in `backend/.env.production`
4. **Configure firewall** (UFW)
5. **Set up SSL/HTTPS** (recommended with Let's Encrypt)
6. **Limit SSH access**
7. **Regular security updates**

## Backup Strategy

Included automated backup script that:
- Creates daily database dumps
- Compresses backups (gzip)
- Retains backups for 30 days (configurable)
- Stores in `/backups` directory

## Migration from Development

This production build was created from:
- **Source:** `develop/` directory
- **Database:** Current development database dump
- **Date:** December 7, 2025
- **Includes:** All data, settings, translations, and media

## Support

For deployment issues:
1. Check `README_DEPLOYMENT.md` for detailed instructions
2. Review Docker logs: `docker compose logs`
3. Check service health: `docker compose ps`

---

**Last Updated:** December 7, 2025
**Database Version:** PostgreSQL 15
**Node.js Version:** Latest LTS
**Total Records:** 263+ (translations, services, settings, etc.)
