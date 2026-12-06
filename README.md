# weblab-04: Pruebas de monitorización
- Máquinas: dns (ns1.olimpo.test, 192.168.57.10) y web (mercurio.olimpo.test, 192.168.57.11).

## 1. Configuración inicial
Se parte de la configuración de red y del servidor web de la actividad previa
(weblab-03). Se copió la carpeta a weblab-04, se creó un repositorio nuevo y se
levantaron las máquinas con vagrant up.

## 2.1. Rendimiento de solicitudes

Al ejecutar el comando por primera vez no mostró ninguna salida, porque el log
apolo.olimpo.test.access.log estaba vacío: el servidor aún no había recibido
peticiones. Para poder comprobarlo generé tráfico con curl:

    curl -kL http://apolo.olimpo.test/
    curl -kL http://apolo.olimpo.test/no-existe

(-k acepta el certificado autofirmado y -L sigue la redirección de HTTP a HTTPS.)

Después volví a ejecutar el comando, ahora con sudo porque los logs
son root:adm:

    sudo awk '{print $9}' /var/log/apache2/apolo.olimpo.test.access.log | sort | uniq -c | sort -nr | head -10

![2.1 rendimiento](caps/1.png)

El resultado muestra los códigos de estado HTTP más frecuentes y cuántas veces aparece cada uno.

## 2.2. Tiempo de respuesta

Los tiempos de procesamiento se consultan con el módulo de estado de Apache,
configurado en el apartado 4.1:

    curl -k https://apolo.olimpo.test/server-status

## 2.3. Conexiones activas

    ss -tan state established '( sport = :80 or dport = :80 )' | tail -n +2 | wc -l

![2.3 conexiones](caps/2.png)

El comando cuenta las conexiones establecidas contra el puerto 80. El resultado
es 0 porque en ese instante no había ninguna conexión abierta (las conexiones
HTTP duran milisegundos).

## 2.4. Uso de CPU y memoria

    top -u www-data

![2.4 CPU y memoria](caps/3.png)

El comando muestra el consumo de CPU y memoria de los procesos de Apache, que se
ejecutan con el usuario www-data.

## 2.5. Tasas de error (4xx, 5xx)

    sudo grep " 5[0-9][0-9] " /var/log/apache2/apolo.olimpo.test.access.log | wc -l

![2.5 errores](caps/4.png)

El comando cuenta las peticiones que han terminado en error de servidor (5xx).
El resultado es 0 porque el servidor no ha devuelto ningún error 5xx.

## 2.6. Picos de tráfico y cuellos de botella

apachetop no viene instalado en Debian, así que lo instalé:

    sudo apt install -y apachetop

Lo ejecuté con sudo por los permisos del log:

    sudo apachetop -f /var/log/apache2/apolo.olimpo.test.access.log

Mientras estaba abierto, lancé una petición con curl desde otra terminal para
que mostrara tráfico:

![2.6 apachetop](caps/5.png)

En la captura, apachetop (izquierda) ha registrado la petición lanzada con
curl desde otra terminal (derecha): 1 petición con código 2xx. Esta herramienta
muestra en tiempo real las peticiones que recibe Apache, la tasa de peticiones y
los códigos de respuesta, lo que permite detectar picos de tráfico.

## 3. Registros de Apache

### 3.1. Registros de acceso (access.log)
Muestran cada solicitud realizada al servidor.

### 3.2. Registros de errores (error.log)
Contienen los errores del servidor, configuraciones incorrectas y problemas de seguridad.

### 3.3. tail en tiempo real

Para ver el registro de acceso en tiempo real, en una terminal ejecuté:

    sudo tail -f /var/log/apache2/apolo.olimpo.test.access.log

y desde otra terminal lancé peticiones con curl, que aparecen al instante en el log:

![3.3 tail access](caps/6.png)

Para el registro de errores:

    sudo tail -f /var/log/apache2/apolo.olimpo.test.error.log

![3.3 tail error](caps/7.png)

El log muestra errores AH01630: client denied by server configuration sobre
/var/www/apolo.olimpo.test/solo-dominio/. Corresponden a la regla de acceso
solo-dominio de weblab-03: Apache deniega el acceso a esa carpeta y lo
registra en el log de errores.

### 3.4. grep para problemas específicos

    sudo grep " 5[0-9][0-9] " /var/log/apache2/apolo.olimpo.test.access.log

![3.4 grep 5xx](caps/8.png)

El comando busca en el registro de acceso las peticiones con error 5xx. No
devuelve ninguna línea porque el servidor no ha producido errores de ese tipo.

### 3.5. Tráfico de bots

Al ejecutar el comando por primera vez no salió nada, porque todas las
peticiones del log se habían hecho con curl y no con un bot. Para poder
comprobarlo simulé dos bots cambiando el User-Agent con -A:

    curl -kL -A "Googlebot/2.1" http://apolo.olimpo.test/
    curl -kL -A "bingbot/2.0" http://apolo.olimpo.test/

![3.5 curl bots](caps/9.png)

Después busqué las peticiones de bots en el log:

    sudo grep -i "bot" /var/log/apache2/apolo.olimpo.test.access.log

![3.5 grep bots](caps/10.png)

El comando muestra solo las líneas cuyo User-Agent contiene "bot", que son las
dos peticiones simuladas.

## 4.1. Módulo status de Apache

1. Habilité el módulo:

       sudo a2enmod status

   ![4.1 a2enmod](caps/11.png)

2. Añadí la ubicación /server-status en
   /etc/apache2/sites-available/apolo.olimpo.test.conf:

       <Location "/server-status">
           SetHandler server-status
           Require local
       </Location>

   Require local permite el acceso solo desde la propia máquina.

   ![4.1 location](caps/16.png)

3. Reinicié Apache:

       sudo systemctl restart apache2

   ![4.1 restart](caps/12.png)

4. Verifiqué la página de estado:

       curl http://apolo.olimpo.test/server-status?auto

   Devolvió una redirección 302 a HTTPS, por la regla de weblab-03 en el puerto 80:

   ![4.1 302](caps/13.png)

   Para solucionarlo añadí el mismo bloque Location al vhost :443
   (apolo.olimpo.test.ssl.conf):

   ![4.1 location ssl](caps/14.png)

   y lo probé por HTTPS:

       curl -k https://apolo.olimpo.test/server-status?auto

   ![4.1 status](caps/15.png)

   Muestra estadísticas del servidor: número de peticiones, tráfico y estado.

## Problemas encontrados
- **Permission denied al leer los logs:** los logs de Apache son root:adm y el
  usuario vagrant no puede leerlos. Solución: usar sudo.
- **Log vacío:** el comando del 2.1 no mostraba nada porque no había peticiones
  registradas. Solución: generar tráfico con curl.
- **Comando partido en dos líneas:** al copiar tail -n +2 del PDF, la línea se
  cortaba tras tail -n y Bash lo interpretaba como dos comandos. Solución:
  escribirlo en una sola línea.
- **apachetop no instalado:** hubo que instalarlo con sudo apt install -y apachetop.
- **server-status devolvía 302:** el puerto 80 redirige a HTTPS (weblab-03).
  Solución: añadir el bloque Location también al vhost :443.

## Automatización
Para que la práctica se reproduzca con git clone y vagrant up, se modificó el
script de provisión apache2-provision.sh:

- Se habilita el módulo status junto al resto de módulos (a2enmod ... ssl status).
- Se instala apachetop junto a curl.
- El bloque Location de /server-status se añadió a apolo.olimpo.test.conf y
  apolo.olimpo.test.ssl.conf (carpeta files/mercurio.olimpo.test/), que el
  script copia a /etc/apache2/sites-available/.