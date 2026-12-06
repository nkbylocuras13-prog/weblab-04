# Copiar ficheros de configuración de apache2 que incluyen:
#
# - apolo.olimpo.test.conf / apolo.olimpo.test.ssl.conf
# - atenea.olimpo.test.conf / atenea.olimpo.test.ssl.conf

cp /vagrant/files/mercurio.olimpo.test/apolo.olimpo.test.conf /etc/apache2/sites-available/
cp /vagrant/files/mercurio.olimpo.test/apolo.olimpo.test.ssl.conf /etc/apache2/sites-available/
cp /vagrant/files/mercurio.olimpo.test/atenea.olimpo.test.conf /etc/apache2/sites-available/
cp /vagrant/files/mercurio.olimpo.test/atenea.olimpo.test.ssl.conf /etc/apache2/sites-available/

# Habilitar los módulos de autenticación y SSL

a2enmod auth_basic authn_file authz_user ssl status

# Generar certificado autofirmado con SAN y asegurar permisos

openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout /etc/ssl/private/olimpo.test.key \
  -out /etc/ssl/certs/olimpo.test.crt \
  -config /vagrant/files/mercurio.olimpo.test/olimpo.cnf

chown root:ssl-cert /etc/ssl/private/olimpo.test.key
chmod 640 /etc/ssl/private/olimpo.test.key
chown root:root /etc/ssl/certs/olimpo.test.crt
chmod 644 /etc/ssl/certs/olimpo.test.crt

# Habilitar los servidores virtuales (HTTP y HTTPS)

a2ensite apolo.olimpo.test.conf
a2ensite apolo.olimpo.test.ssl.conf
a2ensite atenea.olimpo.test.conf
a2ensite atenea.olimpo.test.ssl.conf

# Crear el fichero de contraseñas (fuera del DocumentRoot y fuera del repo)

htpasswd -cbB /etc/apache2/.htpasswd-apolo alumno usuario
chown root:www-data /etc/apache2/.htpasswd-apolo
chmod 640 /etc/apache2/.htpasswd-apolo

# Configurar cortafuegos UFW (SSH y WWW Full)

apt-get update
apt-get install -y ufw
ufw allow ssh
ufw allow "WWW Full"
ufw --force enable


# Instalar herramientas: curl y apachetop (monitorización)

apt-get install -y curl apachetop

# Reiniciar el servicio

systemctl restart apache2