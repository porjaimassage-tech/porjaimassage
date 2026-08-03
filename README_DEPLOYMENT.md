# Thai Massage Website - Production Deployment Guide

## System Requirements

- **Ubuntu Server** 20.04 LTS or later
- **Minimum Specs:**
  - 2 CPU cores
  - 4GB RAM
  - 20GB disk space
- **Docker** and **Docker Compose** (will be installed automatically)
- **Port 80** available (for web server)

## Quick Start Deployment

### Option 1: Automated Deployment (Recommended)

1. **Upload files to Ubuntu server**
   ```bash
   # On your local machine, create a zip file
   cd production
   zip -r thaimassage-prod.zip .

   # Upload to server (replace with your server IP)
   scp thaimassage-prod.zip user@your-server-ip:/home/user/
   ```

2. **SSH into your Ubuntu server**
   ```bash
   ssh user@your-server-ip
   ```

3. **Extract and deploy**
   ```bash
   # Extract files
   unzip thaimassage-prod.zip -d thaimassage
   cd thaimassage

   # Make deploy script executable
   chmod +x deploy.sh

   # Run deployment (requires sudo)
   sudo ./deploy.sh
   ```

The script will automatically:
- Install Docker and Docker Compose if not present
- Build and start all containers
- Initialize the database with your current data
- Display access URLs and credentials

### Option 2: Manual Deployment

1. **Install Docker and Docker Compose**
   ```bash
   # Update system
   sudo apt-get update
   sudo apt-get upgrade -y

   # Install Docker
   curl -fsSL https://get.docker.com -o get-docker.sh
   sudo sh get-docker.sh

   # Install Docker Compose plugin
   sudo apt-get install docker-compose-plugin

   # Add your user to docker group (optional, to run without sudo)
   sudo usermod -aG docker $USER
   newgrp docker
   ```

2. **Upload project files**
   ```bash
   # Extract uploaded zip
   unzip thaimassage-prod.zip -d thaimassage
   cd thaimassage
   ```

3. **Start services**
   ```bash
   # Build and start containers
   sudo docker compose up -d --build

   # Check status
   sudo docker compose ps

   # View logs
   sudo docker compose logs -f
   ```

## Post-Deployment Configuration

### 1. Change Default Admin Password

**IMPORTANT:** Change the default password immediately after deployment!

1. Access admin panel: `http://your-server-ip/admin`
2. Login with default credentials:
   - Username: `admin`
   - Password: `admin123`
3. Go to Settings and change your password

### 2. Configure Domain Name (Optional)

If you have a domain name, configure it to point to your server:

1. **Update DNS records**
   - Add an A record pointing to your server IP
   - Wait for DNS propagation (5-60 minutes)

2. **Update nginx configuration** (optional, for HTTPS)
   ```bash
   # Edit nginx config to use your domain
   sudo nano nginx/nginx.conf

   # Add SSL certificate using Let's Encrypt (recommended)
   # Install certbot
   sudo apt-get install certbot python3-certbot-nginx

   # Get SSL certificate
   sudo certbot --nginx -d yourdomain.com
   ```

### 3. Configure Firewall

```bash
# Allow HTTP traffic
sudo ufw allow 80/tcp

# Allow HTTPS (if using SSL)
sudo ufw allow 443/tcp

# Allow SSH (important!)
sudo ufw allow 22/tcp

# Enable firewall
sudo ufw enable
```

## Database Management

### Backup Database

```bash
# Create backup
sudo docker compose exec db pg_dump -U thaimassage_user thaimassage > backup_$(date +%Y%m%d_%H%M%S).sql
```

### Restore Database

```bash
# Restore from backup
sudo docker compose exec -T db psql -U thaimassage_user thaimassage < backup_file.sql
```

### Access Database CLI

```bash
# Connect to PostgreSQL
sudo docker compose exec db psql -U thaimassage_user -d thaimassage
```

## Container Management

### View Logs

```bash
# All services
sudo docker compose logs -f

# Specific service
sudo docker compose logs -f backend
sudo docker compose logs -f nginx
sudo docker compose logs -f db
```

### Restart Services

```bash
# Restart all
sudo docker compose restart

# Restart specific service
sudo docker compose restart backend
```

### Stop Services

```bash
# Stop all containers
sudo docker compose stop

# Start stopped containers
sudo docker compose start
```

### Update Application

```bash
# Pull new changes
git pull  # if using git

# Rebuild and restart
sudo docker compose up -d --build

# Or without downtime
sudo docker compose up -d --no-deps --build backend
```

## Monitoring and Maintenance

### Check Service Status

```bash
# View running containers
sudo docker compose ps

# Check resource usage
sudo docker stats
```

### View Container Health

```bash
# Check database health
sudo docker compose exec db pg_isready -U thaimassage_user

# Check backend health
curl http://localhost:3000/health
```

### Disk Space Management

```bash
# Remove unused images
sudo docker image prune -a

# Remove unused volumes
sudo docker volume prune

# Full cleanup (careful!)
sudo docker system prune -a --volumes
```

## Troubleshooting

### Services Not Starting

```bash
# Check logs for errors
sudo docker compose logs

# Restart services
sudo docker compose restart

# Rebuild from scratch
sudo docker compose down -v
sudo docker compose up -d --build
```

### Database Connection Issues

```bash
# Check database is running
sudo docker compose ps db

# Check database logs
sudo docker compose logs db

# Verify database health
sudo docker compose exec db pg_isready -U thaimassage_user
```

### Port Already in Use

```bash
# Check what's using port 80
sudo lsof -i :80

# Stop conflicting service (e.g., Apache)
sudo systemctl stop apache2
sudo systemctl disable apache2
```

### Cannot Access Website

```bash
# Check nginx is running
sudo docker compose ps nginx

# Check nginx logs
sudo docker compose logs nginx

# Test nginx configuration
sudo docker compose exec nginx nginx -t

# Check firewall
sudo ufw status
```

## Security Recommendations

1. **Change default admin password immediately**
2. **Keep system updated**
   ```bash
   sudo apt-get update
   sudo apt-get upgrade
   ```
3. **Enable firewall (UFW)**
4. **Use SSL/HTTPS** (with Let's Encrypt)
5. **Regular backups** of database
6. **Limit SSH access** (use SSH keys, disable password auth)
7. **Monitor logs regularly**
8. **Keep Docker images updated**

## Backup Strategy

### Automated Daily Backups

Create a cron job for daily backups:

```bash
# Edit crontab
crontab -e

# Add this line (backup daily at 2 AM)
0 2 * * * cd /path/to/thaimassage && docker compose exec -T db pg_dump -U thaimassage_user thaimassage > /path/to/backups/backup_$(date +\%Y\%m\%d).sql
```

## Performance Optimization

### Enable Gzip Compression

Already configured in nginx.conf

### Database Optimization

```bash
# Run VACUUM to optimize database
sudo docker compose exec db psql -U thaimassage_user -d thaimassage -c "VACUUM ANALYZE;"
```

### Monitor Resource Usage

```bash
# Real-time monitoring
sudo docker stats

# Check disk usage
df -h
du -sh /var/lib/docker
```

## Contact & Support

For issues or questions about deployment:

1. Check logs: `sudo docker compose logs`
2. Review this documentation
3. Check Docker and system logs: `journalctl -u docker`

## Initial Data Included

This production build includes all current data from your development database:

- ✅ All translations (Thai, English, Chinese, Korean, Japanese)
- ✅ All services configurations
- ✅ All media files and image slots
- ✅ All site settings
- ✅ Admin user account (username: admin, password: admin123)
- ✅ All bookings data
- ✅ About content for all languages

**Total database size:** ~77KB

## Deployment Checklist

- [ ] Upload files to Ubuntu server
- [ ] Run deploy.sh script
- [ ] Verify all containers are running (`docker compose ps`)
- [ ] Access website at `http://your-server-ip`
- [ ] Login to admin panel
- [ ] **Change default admin password**
- [ ] Configure domain name (optional)
- [ ] Set up SSL certificate (recommended)
- [ ] Configure firewall
- [ ] Set up automated backups
- [ ] Test all functionality
- [ ] Monitor logs for errors

## Default Access Information

- **Website URL:** `http://your-server-ip`
- **Admin Panel:** `http://your-server-ip/admin`
- **API Endpoint:** `http://your-server-ip/api`

**Default Admin Credentials:**
- Username: `admin`
- Password: `admin123`

⚠️ **CHANGE THESE IMMEDIATELY AFTER FIRST LOGIN!**
