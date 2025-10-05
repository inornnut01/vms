#!/bin/bash

# Update system packages
echo "Updating system packages..."
apt-get update
apt-get upgrade -y

# Install Apache web server
echo "Installing Apache web server..."
apt-get install -y apache2

# Install wget and unzip for downloading and extracting files
echo "Installing wget and unzip..."
apt-get install -y wget unzip

# Enable Apache service
systemctl enable apache2
systemctl start apache2

# Create web directory for tooplate website
echo "Setting up website directory..."
mkdir -p /var/www/tooplate-website
cd /var/www/tooplate-website

# Download a sample template from tooplate.com
# Using a popular free template - "Minimalist"
echo "Downloading website template from tooplate.com..."
wget -O minimalist-template.zip "https://www.tooplate.com/zip-templates/2109_minimalist.zip"

# Extract the template
echo "Extracting template..."
unzip minimalist-template.zip

# Move template files to web root
mv 2109_minimalist/* .
rm -rf 2109_minimalist minimalist-template.zip

# Set proper permissions
chown -R www-data:www-data /var/www/tooplate-website
chmod -R 755 /var/www/tooplate-website

# Create Apache virtual host configuration
echo "Creating Apache virtual host..."
cat > /etc/apache2/sites-available/tooplate-website.conf << 'EOF'
<VirtualHost *:80>
    ServerName tooplate-website.local
    ServerAlias www.tooplate-website.local
    DocumentRoot /var/www/tooplate-website
    
    <Directory /var/www/tooplate-website>
        AllowOverride All
        Require all granted
    </Directory>
    
    ErrorLog ${APACHE_LOG_DIR}/tooplate-website_error.log
    CustomLog ${APACHE_LOG_DIR}/tooplate-website_access.log combined
</VirtualHost>
EOF

# Enable the site and disable default site
echo "Enabling website..."
a2ensite tooplate-website.conf
a2dissite 000-default.conf

# Enable Apache modules
a2enmod rewrite

# Restart Apache
systemctl restart apache2

# Install PHP (optional - for dynamic content)
echo "Installing PHP..."
apt-get install -y php libapache2-mod-php php-cli

# Restart Apache after PHP installation
systemctl restart apache2

# Create a simple info page
echo "Creating info page..."
cat > /var/www/tooplate-website/info.php << 'EOF'
<?php
phpinfo();
?>
EOF

# Set up firewall (if ufw is available)
echo "Configuring firewall..."
if command -v ufw &> /dev/null; then
    ufw allow 22/tcp
    ufw allow 80/tcp
    ufw allow 443/tcp
    ufw --force enable
fi

# Display completion message
echo "=========================================="
echo "Website setup completed!"
echo "=========================================="
echo "Website URL: http://192.168.56.78"
echo "Website URL: http://tooplate-website.local"
echo "Info page: http://192.168.56.78/info.php"
echo "Document Root: /var/www/tooplate-website"
echo "=========================================="
echo "You can access the website using:"
echo "- Private IP: 192.168.56.78"
echo "- Public IP: (check with 'ip addr show')"
echo "=========================================="
