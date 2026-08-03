#!/bin/bash

# Script to test image accessibility
echo "=========================================="
echo "🖼️  Image Accessibility Test"
echo "=========================================="
echo ""

# Test 1: Check if uploads directory exists
echo "📁 Test 1: Checking uploads directory..."
if [ -d "backend/uploads/media" ]; then
    FILE_COUNT=$(ls backend/uploads/media/*.{jpg,png,jpeg} 2>/dev/null | wc -l)
    echo "✅ Directory exists with $FILE_COUNT image files"
    echo ""
    echo "Sample files:"
    ls -lh backend/uploads/media/*.{jpg,png} 2>/dev/null | head -3
else
    echo "❌ Uploads directory not found!"
    exit 1
fi

echo ""
echo "=========================================="

# Test 2: Check nginx is serving images
echo "📡 Test 2: Testing image via localhost..."
TEST_IMAGE=$(ls backend/uploads/media/*.jpg 2>/dev/null | head -1 | xargs basename)

if [ -n "$TEST_IMAGE" ]; then
    echo "Testing: /uploads/media/$TEST_IMAGE"
    RESULT=$(curl -s -o /dev/null -w "%{http_code}" http://localhost/uploads/media/$TEST_IMAGE)

    if [ "$RESULT" = "200" ]; then
        echo "✅ Image accessible via localhost (HTTP $RESULT)"
    else
        echo "❌ Image NOT accessible via localhost (HTTP $RESULT)"
    fi
else
    echo "⚠️  No test images found"
fi

echo ""
echo "=========================================="

# Test 3: Check via IP
echo "📡 Test 3: Testing image via IP (192.168.0.13)..."
if [ -n "$TEST_IMAGE" ]; then
    RESULT=$(curl -s -o /dev/null -w "%{http_code}" http://192.168.0.13/uploads/media/$TEST_IMAGE)

    if [ "$RESULT" = "200" ]; then
        echo "✅ Image accessible via IP (HTTP $RESULT)"

        # Check Content-Type
        CONTENT_TYPE=$(curl -s -I http://192.168.0.13/uploads/media/$TEST_IMAGE | grep -i "content-type:" | cut -d' ' -f2-)
        echo "   Content-Type: $CONTENT_TYPE"
    else
        echo "❌ Image NOT accessible via IP (HTTP $RESULT)"
    fi
fi

echo ""
echo "=========================================="

# Test 4: Check via domain (if DNS is set)
echo "📡 Test 4: Testing image via domain..."
echo "Checking DNS for www.porjaimassage.com..."

DNS_IP=$(nslookup www.porjaimassage.com 2>/dev/null | grep "Address:" | tail -1 | awk '{print $2}')

if [ -n "$DNS_IP" ] && [ "$DNS_IP" != "127.0.0.53#53" ]; then
    echo "✅ DNS resolved to: $DNS_IP"

    if [ -n "$TEST_IMAGE" ]; then
        echo "Testing HTTP..."
        RESULT=$(curl -s -o /dev/null -w "%{http_code}" http://www.porjaimassage.com/uploads/media/$TEST_IMAGE 2>/dev/null)

        if [ "$RESULT" = "200" ]; then
            echo "✅ Image accessible via domain HTTP (HTTP $RESULT)"
        else
            echo "❌ Image NOT accessible via domain HTTP (HTTP $RESULT)"
        fi

        echo "Testing HTTPS..."
        RESULT_HTTPS=$(curl -s -o /dev/null -w "%{http_code}" https://www.porjaimassage.com/uploads/media/$TEST_IMAGE 2>/dev/null)

        if [ "$RESULT_HTTPS" = "200" ]; then
            echo "✅ Image accessible via domain HTTPS (HTTP $RESULT_HTTPS)"
        else
            echo "⚠️  Image NOT accessible via domain HTTPS (HTTP $RESULT_HTTPS)"
            echo "   This is normal if Cloudflare is not set up yet"
        fi
    fi
else
    echo "⚠️  DNS not set up yet for www.porjaimassage.com"
    echo "   Configure DNS in Cloudflare first"
fi

echo ""
echo "=========================================="

# Test 5: Check nginx config
echo "🔧 Test 5: Checking nginx configuration..."
docker exec thaimassage-prod-nginx nginx -t 2>&1 | grep -E "test|successful|ok"

echo ""
echo "=========================================="

# Test 6: Check container status
echo "📦 Test 6: Checking container status..."
docker compose ps --format "table {{.Name}}\t{{.Status}}\t{{.Ports}}" 2>/dev/null | grep nginx

echo ""
echo "=========================================="
echo ""
echo "📋 Summary:"
echo ""
echo "✅ = Working correctly"
echo "❌ = Problem found"
echo "⚠️  = Warning or not applicable"
echo ""
echo "If images work via IP but not via domain:"
echo "1. Check DNS is set up in Cloudflare"
echo "2. Purge Cloudflare cache"
echo "3. Set SSL/TLS mode to Flexible"
echo ""
echo "See IMAGE_TROUBLESHOOTING.md for detailed solutions"
echo "=========================================="
