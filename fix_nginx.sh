#!/bin/bash

echo "==> Fixing NGINX config for Trojan-Go..."

cat > /etc/nginx/sites-available/default <<EOF
server {
    listen 80 default_server;
    return 200 'OK';
}

server {
    listen 443 ssl http2;

    ssl_certificate /etc/trojan-go/server.crt;
    ssl_certificate_key /etc/trojan-go/server.key;

    location /telegram {
        proxy_pass http://127.0.0.1:8080;
        proxy_http_version 1.1;
        proxy_set_header Host \$host;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
    }

    location / {
        return 200 'OK';
    }
}
EOF

echo "==> Restarting NGINX..."
systemctl restart nginx

echo "==> Checking NGINX status..."
systemctl status nginx --no-pager

echo "==> Restarting Trojan-Go..."
systemctl restart trojan-go

echo "==> Checking Trojan-Go status..."
systemctl status trojan-go --no-pager

echo "==> Checking open ports..."
ss -tlnp | grep -E '80|443|8080' || echo "No ports found!"

echo "==> Done!"
