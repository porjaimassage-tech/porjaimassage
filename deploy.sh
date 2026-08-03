#!/bin/bash

# Thai Massage Website - Production Deployment Script for Ubuntu Server
# This script automates the deployment process

set -e  # Exit on error

echo "========================================="
echo "Thai Massage Production Deployment"
echo "========================================="
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    echo -e "${RED}Please run as root (use sudo)${NC}"
    exit 1
fi

echo -e "${YELLOW}Step 1: Checking system requirements...${NC}"

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo -e "${RED}Docker is not installed!${NC}"
    echo "Installing Docker..."

    # Update package list
    apt-get update

    # Install prerequisites
    apt-get install -y ca-certificates curl gnupg lsb-release

    # Add Docker's official GPG key
    mkdir -p /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg

    # Set up repository
    echo \
      "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
      $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null

    # Install Docker Engine
    apt-get update
    apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin

    echo -e "${GREEN}Docker installed successfully!${NC}"
else
    echo -e "${GREEN}Docker is already installed${NC}"
fi

# Check if Docker Compose is installed
if ! command -v docker compose &> /dev/null; then
    echo -e "${RED}Docker Compose is not installed!${NC}"
    echo "Please install Docker Compose plugin"
    exit 1
else
    echo -e "${GREEN}Docker Compose is installed${NC}"
fi

echo ""
echo -e "${YELLOW}Step 2: Stopping existing containers (if any)...${NC}"
docker compose down 2>/dev/null || true

echo ""
echo -e "${YELLOW}Step 3: Building and starting containers...${NC}"
docker compose up -d --build

echo ""
echo -e "${YELLOW}Step 4: Waiting for services to be ready...${NC}"
echo "Waiting for database to be healthy..."
sleep 10

# Wait for database to be ready
MAX_TRIES=30
COUNTER=0
until docker compose exec -T db pg_isready -U thaimassage_user > /dev/null 2>&1; do
    COUNTER=$((COUNTER+1))
    if [ $COUNTER -gt $MAX_TRIES ]; then
        echo -e "${RED}Database failed to start after $MAX_TRIES attempts${NC}"
        exit 1
    fi
    echo "Waiting for database... ($COUNTER/$MAX_TRIES)"
    sleep 2
done

echo -e "${GREEN}Database is ready!${NC}"

echo ""
echo -e "${YELLOW}Step 5: Checking service status...${NC}"
docker compose ps

echo ""
echo -e "${GREEN}=========================================${NC}"
echo -e "${GREEN}Deployment completed successfully!${NC}"
echo -e "${GREEN}=========================================${NC}"
echo ""
echo "Your Thai Massage website is now running:"
echo ""
echo "  🌐 Website:       http://localhost"
echo "  🔧 Admin Panel:   http://localhost/admin"
echo "  📊 API:           http://localhost/api"
echo ""
echo "Default admin credentials:"
echo "  Username: admin"
echo "  Password: admin123"
echo ""
echo -e "${YELLOW}⚠️  IMPORTANT: Change the default admin password immediately!${NC}"
echo ""
echo "Useful commands:"
echo "  - View logs:           docker compose logs -f"
echo "  - Stop services:       docker compose stop"
echo "  - Start services:      docker compose start"
echo "  - Restart services:    docker compose restart"
echo "  - Remove everything:   docker compose down -v"
echo ""
