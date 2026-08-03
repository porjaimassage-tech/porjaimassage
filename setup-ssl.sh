#!/bin/bash

# SSL Setup Script for porjaimassage.com
# This script will help you setup SSL certificate using Let's Encrypt

echo "=========================================="
echo "SSL Setup for porjaimassage.com"
echo "=========================================="
echo ""

# Check if domain is accessible
echo "Step 1: Checking if domain points to this server..."
echo "Current server IP:"
hostname -I | awk '{print $1}'
echo ""
echo "Domain DNS lookup:"
nslookup porjaimassage.com | grep "Address:" | tail -1
echo ""

# Install certbot if not exists
if ! command -v certbot &> /dev/null; then
    echo "Step 2: Installing Certbot..."
    sudo apt update
    sudo apt install -y certbot python3-certbot-nginx
else
    echo "Step 2: Certbot is already installed"
fi

echo ""
echo "Step 3: Before obtaining certificate, please ensure:"
echo "  1. Domain porjaimassage.com points to this server IP"
echo "  2. Port 80 is open and accessible from internet"
echo "  3. Nginx is running"
echo ""
read -p "Press Enter to continue or Ctrl+C to cancel..."

# Stop nginx temporarily to allow certbot standalone
echo ""
echo "Stopping nginx temporarily..."
cd /home/porjai/thaimassage-production
docker compose stop nginx

# Obtain certificate
echo ""
echo "Obtaining SSL certificate..."
sudo certbot certonly --standalone \
  -d porjaimassage.com \
  -d www.porjaimassage.com \
  --non-interactive \
  --agree-tos \
  -m admin@porjaimassage.com \
  || {
    echo "Failed to obtain certificate. Please check:"
    echo "1. Domain DNS is correctly pointed to this server"
    echo "2. Port 80 is accessible from internet"
    echo "3. No firewall blocking"
    exit 1
  }

# Copy certificates to nginx directory
echo ""
echo "Copying certificates to nginx directory..."
sudo mkdir -p nginx/ssl
sudo cp /etc/letsencrypt/live/porjaimassage.com/fullchain.pem nginx/ssl/
sudo cp /etc/letsencrypt/live/porjaimassage.com/privkey.pem nginx/ssl/
sudo chmod 644 nginx/ssl/fullchain.pem
sudo chmod 644 nginx/ssl/privkey.pem
sudo chown porjai:porjai nginx/ssl/*.pem

# Start nginx
echo ""
echo "Starting nginx..."
docker compose up -d nginx

echo ""
echo "=========================================="
echo "SSL Certificate Setup Complete!"
echo "=========================================="
echo ""
echo "Certificate files are located at:"
echo "  - nginx/ssl/fullchain.pem"
echo "  - nginx/ssl/privkey.pem"
echo ""
echo "Next steps:"
echo "1. Update nginx/nginx.conf to enable HTTPS (see SETUP_DOMAIN.md)"
echo "2. Restart nginx: docker compose restart nginx"
echo "3. Setup auto-renewal: sudo certbot renew --dry-run"
echo ""
echo "Auto-renewal cron job (run this once):"
echo "  sudo crontab -e"
echo "  Add: 0 0 * * * certbot renew --quiet --deploy-hook 'cd /home/porjai/thaimassage-production && docker compose restart nginx'"
echo ""
