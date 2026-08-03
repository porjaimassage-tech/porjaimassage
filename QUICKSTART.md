# Thai Massage Website - Quick Start Guide

## 🚀 For Ubuntu Server Deployment

### Step 1: Upload Files
```bash
# On your local machine, create deployment package
cd production
tar -czf thaimassage-prod.tar.gz .

# Upload to server (replace with your server IP)
scp thaimassage-prod.tar.gz user@your-server-ip:/home/user/
```

### Step 2: Extract and Deploy
```bash
# SSH into server
ssh user@your-server-ip

# Extract files
mkdir -p thaimassage
tar -xzf thaimassage-prod.tar.gz -C thaimassage
cd thaimassage

# Make deploy script executable
chmod +x deploy.sh

# Run deployment
sudo ./deploy.sh
```

### Step 3: Access Website
- Website: `http://your-server-ip`
- Admin: `http://your-server-ip/admin`
  - Username: `admin`
  - Password: `admin123` ⚠️ **CHANGE THIS!**

---

## 🖥️ For Local Testing (Windows/Mac/Linux)

### Prerequisites
- Docker Desktop installed
- Port 80 available

### Quick Start
```bash
# Navigate to production directory
cd production

# Start services
docker compose up -d --build

# Check status
docker compose ps

# View logs
docker compose logs -f
```

### Access
- Website: http://localhost
- Admin: http://localhost/admin

### Stop Services
```bash
docker compose down
```

---

## 📦 What's Included

✅ Complete website with all features
✅ Admin panel
✅ Database with all translations (5 languages)
✅ All current data and settings
✅ Automated deployment script
✅ Backup system

---

## 🔒 Security Checklist

After deployment:
- [ ] Change admin password
- [ ] Update database password in `.env`
- [ ] Update JWT secret in `backend/.env.production`
- [ ] Configure firewall (allow port 80, 443, 22)
- [ ] Set up SSL certificate (Let's Encrypt)
- [ ] Test backup script

---

## 📚 Documentation

- **Full Deployment Guide:** `README_DEPLOYMENT.md`
- **Initial Data Info:** `INITIAL_DATA_SUMMARY.md`
- **Docker Compose Config:** `docker-compose.yml`

---

## 🆘 Common Issues

**Port 80 already in use:**
```bash
sudo systemctl stop apache2
sudo systemctl disable apache2
```

**Services not starting:**
```bash
docker compose logs
docker compose restart
```

**Database not connecting:**
```bash
docker compose exec db pg_isready -U thaimassage_user
```

---

## 💡 Quick Commands

```bash
# View logs
docker compose logs -f [service_name]

# Restart service
docker compose restart [service_name]

# Stop all
docker compose down

# Remove everything (including data)
docker compose down -v

# Backup database
docker compose exec db pg_dump -U thaimassage_user thaimassage > backup.sql

# Access database CLI
docker compose exec db psql -U thaimassage_user -d thaimassage
```

---

**Need help?** Check `README_DEPLOYMENT.md` for detailed instructions.
