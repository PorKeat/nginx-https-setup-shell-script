#!/bin/bash

set -e

# ------------------------------
# Usage check
# ------------------------------
if [ "$#" -lt 3 ]; then
    echo "Usage: $0 <DOMAIN> <CONTAINER_NAME> <CONTAINER_PORT>"
    echo "Example: $0 myapp.example.com myapp 8080"
    exit 1
fi

# ------------------------------
# Variables
# -------------------------------
DOMAIN="$1"
APP_CONTAINER_NAME="$2"
APP_PORT="$3"

NGINX_CONF="/etc/nginx/sites-available/$APP_CONTAINER_NAME.conf"

# -------------------------------
# Step 0: Check HTTP reachability
# -------------------------------
echo "Checking HTTP reachability for $DOMAIN..."
if ! curl -sSf http://$DOMAIN > /dev/null; then
    echo "WARNING: $DOMAIN is not publicly reachable over HTTP."
    echo "Make sure DNS points to this server and port 80 is open."
    exit 1
fi

# -------------------------------
# Step 1: Configure Nginx for HTTP only (before HTTPS)
# -------------------------------
echo "Configuring Nginx for HTTP (port 80) for $DOMAIN..."
sudo tee $NGINX_CONF > /dev/null <<EOF
server {
    listen 80;
    server_name $DOMAIN;

    location / {
        proxy_pass http://127.0.0.1:$APP_PORT;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
    }
}
EOF

# Enable site and reload Nginx
sudo ln -sf $NGINX_CONF /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl reload nginx
echo "Nginx HTTP config applied successfully."

# -------------------------------
# Step 2: Obtain HTTPS certificate with Certbot (no email)
# -------------------------------
echo "Obtaining HTTPS certificate via Certbot..."
sudo certbot --nginx -d $DOMAIN --non-interactive --agree-tos --redirect --register-unsafely-without-email

# -------------------------------
# Step 3: Enable automatic certificate renewal
# -------------------------------
sudo systemctl enable certbot.timer

# -------------------------------
# Done
# -------------------------------
echo "======================================"
echo "$APP_CONTAINER_NAME is now accessible via HTTPS at https://$DOMAIN"
echo "Internal container port $APP_PORT is handled by Nginx reverse proxy"
echo "HTTP automatically redirects to HTTPS"
echo "Certificates auto-renewed via certbot.timer"
echo "======================================"
