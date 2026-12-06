# 1. Sin credenciales -> 401
GET https://192.168.57.11/privado/
Host: apolo.olimpo.test
HTTP 401

# 2. Con clave correcta -> 200
GET https://192.168.57.11/privado/
Host: apolo.olimpo.test
[BasicAuth]
alumno: {{ clave }}
HTTP 200
[Asserts]
body contains "Contenido privado de Apolo"

# 3. Con clave incorrecta -> 401
GET https://192.168.57.11/privado/
Host: apolo.olimpo.test
[BasicAuth]
alumno: incorrecta
HTTP 401

# 4. Restricción por IP: el host (192.168.57.1) está denegado -> 403
GET https://192.168.57.11/solo-ip/
Host: apolo.olimpo.test
HTTP 403

# 5. Restricción por dominio: el host no es de olimpo.test -> 200
GET https://192.168.57.11/solo-dominio/
Host: apolo.olimpo.test
HTTP 200
[Asserts]
body contains "Acceso permitido"

# 6. Redirección HTTP -> HTTPS en apolo.olimpo.test
GET http://apolo.olimpo.test/
HTTP 302
[Asserts]
header "Location" == "https://apolo.olimpo.test/"

# 7. Redirección HTTP -> HTTPS en atenea.olimpo.test
GET http://atenea.olimpo.test/
HTTP 302
[Asserts]
header "Location" == "https://atenea.olimpo.test/"