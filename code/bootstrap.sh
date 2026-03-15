#!/bin/bash

# Детальне логування
exec > >(tee -a /var/log/user-data.log | logger -t user-data -s 2>/dev/console) 2>&1

echo "[INFO] Start bootstrap - $(date)"

# 1. Ідемпотентне встановлення Apache
if ! command -v apache2 &> /dev/null; then
    echo "[INFO] Installing Apache..."
    apt-get update -y
    apt-get install -y apache2
else
    echo "[INFO] Apache already installed"
fi

# 2. Зміна порту Apache
echo "[INFO] Changing Apache port to ${WEB_PORT}"

sed -i "s/Listen 80/Listen ${WEB_PORT}/" /etc/apache2/ports.conf

# 3. Створення DocumentRoot
echo "[INFO] Creating document root ${DOC_ROOT}"

mkdir -p ${DOC_ROOT}

# HTML сторінка
cat <<EOF > ${DOC_ROOT}/index.html
<!DOCTYPE html>
<html>
<head>
<title>Terraform Lab3</title>
<style>
body {
font-family: Arial;
background:#f4f4f4;
text-align:center;
padding-top:100px;
}
.container{
background:white;
padding:30px;
border-radius:10px;
box-shadow:0 5px 10px rgba(0,0,0,0.1);
display:inline-block;
}
</style>
</head>

<body>

<div class="container">
<h1>AWS Infrastructure deployed with Terraform</h1>

<p><b>Student:</b> ${STUDENT}</p>
<p><b>Server Name:</b> ${SERVER_NAME}</p>
<p><b>Document Root:</b> ${DOC_ROOT}</p>
<p><b>Port:</b> ${WEB_PORT}</p>

<p>Generated at $(date)</p>

</div>

</body>
</html>
EOF

# Права доступу
chown -R www-data:www-data ${DOC_ROOT}
chmod -R 755 ${DOC_ROOT}

# 4. VirtualHost
VHOST_CONF="/etc/apache2/sites-available/custom-site.conf"

cat <<EOF > ${VHOST_CONF}
<VirtualHost *:${WEB_PORT}>
ServerName ${SERVER_NAME}
DocumentRoot ${DOC_ROOT}

ErrorLog \${APACHE_LOG_DIR}/custom_error.log
CustomLog \${APACHE_LOG_DIR}/custom_access.log combined

</VirtualHost>
EOF

# 5. Дозвіл доступу до директорії
if ! grep -q "<Directory ${DOC_ROOT}>" /etc/apache2/apache2.conf; then
cat <<EOF >> /etc/apache2/apache2.conf
<Directory ${DOC_ROOT}>
Options Indexes FollowSymLinks
AllowOverride None
Require all granted
</Directory>
EOF
fi

# 6. Активація сайту
a2dissite 000-default.conf
a2ensite custom-site.conf

systemctl restart apache2
systemctl enable apache2

echo "[INFO] Bootstrap finished - $(date)"
