#!/bin/bash -ex
sudo su
apt install apache2 -y
echo "<h1>Hello World - Installed using Terraform</h1>" > /var/www/html/index.html
systemctl enable apache2
systemctl start apache2"