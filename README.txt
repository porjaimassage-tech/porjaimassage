╔═══════════════════════════════════════════════════════════════╗
║  THAI MASSAGE WEBSITE - PRODUCTION DEPLOYMENT PACKAGE        ║
║  Build Date: December 7, 2025                                ║
╚═══════════════════════════════════════════════════════════════╝

📋 QUICK START FOR UBUNTU SERVER
─────────────────────────────────────────────────────────────────

1. Upload this folder to your Ubuntu server
2. Make deploy script executable:
   chmod +x deploy.sh
3. Run deployment:
   sudo ./deploy.sh
4. Access website at: http://your-server-ip
5. Login to admin: http://your-server-ip/admin
   Username: admin
   Password: admin123  ⚠️ CHANGE THIS!

─────────────────────────────────────────────────────────────────

📚 DOCUMENTATION
─────────────────────────────────────────────────────────────────

READ FIRST:
→ QUICKSTART.md              Quick deployment guide
→ README_DEPLOYMENT.md        Complete documentation

REFERENCE:
→ INITIAL_DATA_SUMMARY.md     Database contents
→ PRODUCTION_BUILD_SUMMARY.md Build overview

─────────────────────────────────────────────────────────────────

🔒 IMPORTANT SECURITY NOTES
─────────────────────────────────────────────────────────────────

After deployment, you MUST:

1. Change admin password immediately
2. Update database password in .env file
3. Update JWT secret in backend/.env.production
4. Configure firewall (ports 80, 443, 22)
5. Set up SSL certificate (recommended)

─────────────────────────────────────────────────────────────────

📦 PACKAGE CONTENTS
─────────────────────────────────────────────────────────────────

✓ Complete website (frontend/)
✓ Admin panel (frontend/admin/)
✓ Backend API (backend/)
✓ Database with all data (database/init.sql - 77KB)
✓ Nginx configuration (nginx/)
✓ Docker Compose setup (docker-compose.yml)
✓ Deployment script (deploy.sh)
✓ Backup script (scripts/backup.sh)

─────────────────────────────────────────────────────────────────

🌐 INCLUDED DATA
─────────────────────────────────────────────────────────────────

✓ 263 translations (5 languages: Thai, English, Chinese, Korean, Japanese)
✓ All services configurations
✓ All media files and image slots
✓ Site settings and social media links
✓ About content for all languages
✓ Admin user account
✓ All booking records

─────────────────────────────────────────────────────────────────

💻 SYSTEM REQUIREMENTS
─────────────────────────────────────────────────────────────────

Operating System: Ubuntu Server 20.04 LTS or later
Minimum Specs:
  - 2 CPU cores
  - 4GB RAM
  - 20GB disk space
  - Docker and Docker Compose (auto-installed by deploy.sh)
  - Port 80 available

─────────────────────────────────────────────────────────────────

🔧 DEPLOYMENT OPTIONS
─────────────────────────────────────────────────────────────────

Option 1: Automated (Recommended)
  sudo ./deploy.sh

Option 2: Manual
  docker compose up -d --build

─────────────────────────────────────────────────────────────────

📞 NEED HELP?
─────────────────────────────────────────────────────────────────

• Check logs: docker compose logs -f
• Restart: docker compose restart
• Stop: docker compose down
• Status: docker compose ps

For detailed troubleshooting, see README_DEPLOYMENT.md

─────────────────────────────────────────────────────────────────

✅ DEPLOYMENT CHECKLIST
─────────────────────────────────────────────────────────────────

Pre-Deployment:
[ ] Read QUICKSTART.md
[ ] Upload files to Ubuntu server
[ ] Verify server meets requirements

Deployment:
[ ] Run deploy.sh
[ ] Verify containers are running
[ ] Access website

Post-Deployment:
[ ] Change admin password (CRITICAL!)
[ ] Update .env passwords
[ ] Configure firewall
[ ] Set up SSL
[ ] Test backup script

─────────────────────────────────────────────────────────────────

🎯 DEFAULT ACCESS
─────────────────────────────────────────────────────────────────

Website:     http://your-server-ip
Admin Panel: http://your-server-ip/admin
  Username:  admin
  Password:  admin123  ⚠️ CHANGE IMMEDIATELY!

API:         http://your-server-ip/api

─────────────────────────────────────────────────────────────────

Build Version: 1.0.0
Last Updated: December 7, 2025
Environment: Production

═══════════════════════════════════════════════════════════════
