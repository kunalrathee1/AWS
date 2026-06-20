#!/bin/bash
# setup_server.sh - Automated infrastructure setup for VetCare Cloud
# Purpose: Configure Linux VM with necessary services and security

# 1. Update and Install Core Packages
echo "Updating system and installing dependencies..."
sudo apt-get update -y
sudo apt-get install -y nginx docker.io docker-compose git curl mariadb-client

# 2. Linux Administration: Users and Groups
echo "Configuring enterprise user groups..."
sudo groupadd -f vet_admins
sudo groupadd -f vet_staff
sudo groupadd -f vet_devops

# Create a sample devops user
sudo useradd -m -g vet_devops -s /bin/bash vetadmin
echo "vetadmin:VetCare2026!" | sudo chpasswd

# 3. File Permissions and Directory Structure
echo "Setting up secure application directories..."
sudo mkdir -p /var/www/vetcare/logs /var/www/vetcare/backups
sudo chown -R vetadmin:vet_devops /var/www/vetcare
sudo chmod -R 775 /var/www/vetcare

# 4. Web Server Configuration (Nginx)
echo "Deploying Nginx configuration..."
cat <<EOF | sudo tee /etc/nginx/sites-available/vetcare
server {
    listen 80;
    server_name care.vetcare.cloud;

    location / {
        proxy_pass http://localhost:8080;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
    }

    access_log /var/www/vetcare/logs/access.log;
    error_log /var/www/vetcare/logs/error.log;
}
EOF

sudo ln -sf /etc/nginx/sites-available/vetcare /etc/nginx/sites-enabled/
sudo nginx -t && sudo systemctl restart nginx

# 5. Process Monitoring & Service Management
echo "Enabling core services..."
sudo systemctl enable docker
sudo systemctl enable nginx

# 6. Documentation of Success
echo "------------------------------------------------"
echo "VetCare Infrastructure Setup Complete!"
echo "User: vetadmin | Group: vet_devops"
echo "Web Service: Nginx | Port: 80"
echo "------------------------------------------------"
