# Etapa 8. Despliegue en Railway: FastAPI + MySQL + Flutter

## Objetivo

Publicar la API de Explora Oaxaca y su base MySQL en Railway, dentro del mismo proyecto, para que la aplicación Flutter consuma la API por HTTPS sin depender de que una computadora permanezca encendida.

La configuración usa únicamente variables de entorno. Las contraseñas, tokens y cadenas de conexión se configuran en Railway y nunca se guardan en el repositorio.

## Arquitectura

```text
Flutter APK / Flutter Web
          │
          │ HTTPS (443)
          ▼
FastAPI + Uvicorn en Railway
          │
          │ Red privada de Railway
          │ <servicio-mysql>.railway.internal:3306
          ▼
MySQL en Railway (con volumen persistente)
```

- Railway termina el TLS. Uvicorn escucha HTTP interno en el puerto que Railway asigna con `$PORT`.
- La API se conecta a MySQL por la red privada; MySQL no necesita estar expuesto a Internet.
- El APK solo necesita conexión a Internet. No necesita estar en la misma red que la computadora de desarrollo.

## Archivos relevantes

- `backend/app/config.py`: lee `DATABASE_*` y `CORS_ORIGINS` desde variables de entorno.
- `backend/requirements.txt`: dependencias de Python.
- `backend/database/schema.sql`: esquema y datos iniciales para una instalación local.
- `backend/database/railway_schema.sql`: esquema y datos iniciales para una base MySQL que ya existe en Railway.
- `backend/Procfile`: comando de inicio de Uvicorn para Nixpacks.
- `backend/.python-version`: versión de Python sugerida para el build.
- `lib/core/network/api_config.dart`: lee `API_BASE_URL` en tiempo de compilación.

## 1. Crear el proyecto y el servicio MySQL

1. En Railway, crear **New Project → Empty Project**. Nombre sugerido: `explora-oaxaca`.
2. En el lienzo del proyecto, pulsar **+ New → Database → MySQL**.
3. Renombrar el servicio a `MySQL`, sin espacios. El nombre se usa en las referencias de variables.
4. Esperar a que el servicio esté activo.
5. Abrir `MySQL → Variables` y localizar:
   - `MYSQLHOST`
   - `MYSQLPORT`
   - `MYSQLUSER`
   - `MYSQLPASSWORD`
   - `MYSQLDATABASE`
   - `MYSQL_URL`
   - `MYSQL_PUBLIC_URL`, si se habilita acceso público

No copiar contraseñas al repositorio, al chat ni a capturas públicas.

## 2. Cargar el esquema

Hay dos rutas. La recomendada no necesita permisos para crear bases de datos.

### Ruta recomendada: usar la base que Railway ya creó

Railway crea una base cuyo nombre está en `MYSQLDATABASE`, normalmente `railway`. La API puede usar esa base.

1. Conectarse a MySQL con Workbench siguiendo la sección 3.
2. Seleccionar la base:
   ```sql
   USE `railway`; -- sustituir por el valor real de MYSQLDATABASE
   ```
3. Abrir `backend/database/railway_schema.sql` y ejecutarlo completo.
4. Verificar:
   ```sql
   SHOW TABLES;
   SELECT COUNT(*) FROM destinos;
   SELECT COUNT(*) FROM resenas;
   ```
   Deben aparecer `destinos` y `resenas`. Con los datos iniciales, `destinos` tiene 3 registros y `resenas` 0.

Este archivo no contiene `CREATE DATABASE` ni `USE`; crea las tablas en la base que esté seleccionada.

### Ruta alternativa: crear `explora_oaxaca`

Solo si el usuario de MySQL tiene permiso `CREATE DATABASE`, por ejemplo `root` con `MYSQL_ROOT_PASSWORD`.

1. Conectarse como root.
2. Ejecutar `backend/database/schema.sql` completo.
3. Configurar `DATABASE_NAME=explora_oaxaca`.

Si aparece un error de permisos (`1044`), usar la ruta recomendada.

### Migrar datos locales existentes

`schema.sql` solo contiene los 3 destinos iniciales. Los destinos y reseñas creados desde la app no están en Git. Para conservarlos:

```powershell
mysqldump -u root -p --databases explora_oaxaca > explora_oaxaca_backup.sql
```

Después importar el respaldo en Workbench sobre la base de Railway. No subir el archivo de respaldo a Git si contiene datos personales.

## 3. Conectar MySQL Workbench

Workbench se ejecuta en la computadora, así que no puede usar el host privado `MYSQLHOST`. Se necesita el TCP Proxy de Railway:

1. Abrir el servicio `MySQL`.
2. Ir a **Settings → Networking**.
3. En **TCP Proxy**, indicar el puerto interno `3306` y activarlo.
4. Railway muestra un host y un puerto públicos, por ejemplo:
   ```text
   xxxxx.proxy.rlwy.net
   12345
   ```
5. En MySQL Workbench crear una conexión **Standard (TCP/IP)**:
   - **Hostname:** host del TCP Proxy.
   - **Port:** puerto del TCP Proxy, no 3306.
   - **Username:** valor de `MYSQLUSER`, o `root` si se va a crear la base.
   - **Password:** valor de `MYSQLPASSWORD`, o `MYSQL_ROOT_PASSWORD` si se usa root.
   - **Default Schema:** vacío o el valor de `MYSQLDATABASE`.
   - **SSL:** `If available`; si falla, `Disabled` para la conexión temporal.
6. Probar la conexión. Si Railway está dormido, el primer intento puede tardar; reintentar.

Al terminar de cargar el esquema, desactivar el **TCP Proxy**. La API no lo necesita y MySQL no debe quedar expuesto a Internet.

## 4. Variables del servicio backend

En el servicio de FastAPI, abrir **Variables → Raw Editor** y agregar:

```text
DATABASE_HOST=${{MySQL.MYSQLHOST}}
DATABASE_PORT=${{MySQL.MYSQLPORT}}
DATABASE_NAME=${{MySQL.MYSQLDATABASE}}
DATABASE_USER=${{MySQL.MYSQLUSER}}
DATABASE_PASSWORD=${{MySQL.MYSQLPASSWORD}}
CORS_ORIGINS=*
NIXPACKS_PYTHON_VERSION=3.13
```

Notas:

- Cambiar `MySQL` por el nombre exacto del servicio si se llama distinto.
- No escribir la contraseña a mano: la referencia toma el valor del servicio MySQL.
- `DATABASE_PORT` llega como texto, pero `config.py` lo convierte a entero.
- `DATABASE_NAME` debe coincidir con la base donde se cargó el esquema:
  - Ruta recomendada: `${{MySQL.MYSQLDATABASE}}`.
  - Ruta alternativa: `explora_oaxaca`.
- No crear `PORT` manualmente. Railway lo asigna.
- `CORS_ORIGINS=*` sirve para la APK y para pruebas. Para Flutter Web en producción, usar el origen exacto, por ejemplo:
  ```text
  CORS_ORIGINS=https://tu-frontend.up.railway.app
  ```
  Se pueden separar varios orígenes con comas.
- `NIXPACKS_PYTHON_VERSION=3.13` es opcional si Railway respeta `backend/.python-version`. Sirve para forzar una versión compatible con las dependencias.

## 5. Desplegar el backend desde `backend/`

1. En el proyecto, pulsar **+ New → GitHub Repo**.
2. Seleccionar el repositorio `Felix-Angel/Poryecto-explora-oaxaca`.
3. Usar la rama `main`.
4. Renombrar el servicio a `Explora API`.
5. En **Settings → Source**, configurar **Root Directory**:
   ```text
   /backend
   ```
6. En **Settings → Build**, configurar el comando de instalación:
   ```bash
   pip install -r requirements.txt
   ```
   Si Nixpacks ya instala las dependencias automáticamente, se puede dejar vacío.
7. En **Settings → Deploy**, configurar el comando de inicio:
   ```bash
   python -m uvicorn app.main:app --host 0.0.0.0 --port $PORT
   ```
   También funciona:
   ```bash
   uvicorn app.main:app --host 0.0.0.0 --port $PORT
   ```
   No usar `--reload` en producción.
8. Opcional: en **Settings → Source → Watch Paths**, usar `/backend/**` para evitar reconstruir la API cuando solo cambia Flutter.
9. Revisar las variables de la sección 4 y pulsar **Deploy**.

El repositorio incluye `backend/Procfile` con el mismo comando de inicio. Si se configura un Start Command en el panel, ese comando tiene prioridad.

En los logs debe aparecer algo similar a:

```text
Uvicorn running on http://0.0.0.0:<PUERTO>
Application startup complete.
```

No hace falta Dockerfile ni `--app-dir backend`, porque el Root Directory ya es `/backend`.

### Errores comunes del despliegue

| Síntoma | Causa probable | Solución |
|---|---|---|
| `can't open file 'main.py'` | No se configuró el Start Command | Usar el comando de Uvicorn. |
| `No module named app` | Root Directory incorrecto | Configurar `/backend`. |
| `invalid literal for int()` en `DATABASE_PORT` | Referencia vacía o nombre de servicio equivocado | Revisar `${{MySQL.MYSQLPORT}}`. |
| `Access denied for user` | Usuario o contraseña incorrectos | Revisar las referencias `MYSQLUSER` y `MYSQLPASSWORD`. |
| `Unknown database` | `DATABASE_NAME` no coincide | Usar la base correcta. |
| `502 Bad Gateway` | La app no escucha en `0.0.0.0:$PORT` | Corregir el Start Command. |

Railway despliega desde GitHub. Los cambios locales deben estar en un commit y subidos con `git push` antes de que Railway los vea.

## 6. Generar el dominio HTTPS y probar la API

1. Abrir el servicio `Explora API`.
2. Ir a **Settings → Networking → Public Networking**.
3. Pulsar **Generate Domain**.
4. Copiar el dominio generado, por ejemplo:
   ```text
   https://explora-api-production.up.railway.app
   ```
5. Esperar a que el deployment esté activo y el certificado HTTPS esté listo.
6. Probar:
   - `https://TU-DOMINIO/api/v1/health`
   - `https://TU-DOMINIO/docs`
   - `https://TU-DOMINIO/openapi.json`

Respuesta esperada de health:

```json
{"estado":"ok","base_de_datos":"conectada"}
```

Si `/docs` carga pero `/api/v1/health` devuelve 503, revisar la conexión con MySQL y el nombre de la base. Si `/docs` devuelve 502, revisar el arranque, el puerto y el Root Directory.

No configurar un healthcheck de Railway contra `/api/v1/health` si la base puede estar dormida: el healthcheck puede fallar mientras MySQL despierta. Es mejor dejarlo desactivado o usar una ruta que no consulte la base.

## 7. Compilar y probar Flutter

Desde la raíz del proyecto:

```powershell
flutter pub get
flutter build apk --release --dart-define=API_BASE_URL=https://TU-DOMINIO
```

El APK queda en:

```text
build\app\outputs\flutter-apk\app-release.apk
```

Instalarlo en un teléfono conectado por USB con depuración activada:

```powershell
adb install -r build\app\outputs\flutter-apk\app-release.apk
```

También se puede copiar el APK al teléfono y abrirlo, habilitando “Instalar apps desconocidas” para el explorador de archivos.

Para probar en debug contra la API remota:

```powershell
flutter run --dart-define=API_BASE_URL=https://TU-DOMINIO
```

Para Flutter Web:

```powershell
flutter build web --dart-define=API_BASE_URL=https://TU-DOMINIO
```

Notas:

- `--dart-define` es de compilación. Si cambia el dominio, hay que volver a compilar el APK.
- Usar `https://`, no `http://`. El manifiesto release de Android no permite tráfico sin cifrar.
- En la APK no aplica CORS. En Flutter Web sí; `CORS_ORIGINS` debe incluir el dominio del frontend.
- No poner secretos en `--dart-define`: son visibles dentro del APK.
- El release actual usa la firma de debug. Sirve para probar; para publicar en Play Store hay que configurar una keystore propia y no subirla a Git.

### Probar desde otro dispositivo

1. Instalar el APK en un teléfono con datos móviles.
2. Abrir la app y confirmar que carga destinos, categorías, detalle y reseñas.
3. Abrir `https://TU-DOMINIO/api/v1/health` en el navegador del teléfono.
4. Esperar más de 10 minutos y volver a abrir la app para probar el arranque en frío.

En el plan gratuito, la primera petición puede tardar mientras despiertan la API y MySQL. La app tiene un timeout de 45 segundos para tolerar ese arranque.

## 8. Límites del plan gratuito de Railway

Según la documentación actual de Railway:

- $1 USD de uso al mes, sin tarjeta.
- 1 proyecto con hasta 3 servicios.
- 0.5 GB de RAM y 1 vCPU por servicio.
- 0.5 GB de volumen, usado por MySQL.
- Dominio `*.up.railway.app` con HTTPS por servicio.
- Los servicios duermen tras 5–10 minutos sin tráfico y despiertan con la siguiente petición.
- Las bases de datos también duermen, despiertan con la siguiente conexión y conservan los datos.
- Cuando se agota el $1, los servicios se detienen hasta el siguiente ciclo.
- No incluye dominios personalizados, elección de región, cron jobs ni alta disponibilidad.
- Los datos de volúmenes de Free/Trial se eliminan 30 días después de que expire la cuenta.
- El Trial inicial da $5 por 30 días y no duerme; después hay que elegir Free o Hobby.
- Hobby cuesta $5/mes, incluye $5 de uso, mantiene servicios siempre activos y permite dominios personalizados.

Para una aplicación que debe estar disponible sin arranques en frío, Hobby es la opción recomendada. Para una demo o uso ocasional, Free puede ser suficiente.

## 9. Seguridad antes de dejar la API pública

La API actual no tiene autenticación. Cualquiera con el dominio puede crear, editar o eliminar destinos y publicar reseñas. Antes de dejarla pública:

1. Agregar autenticación a los endpoints de escritura (`POST`, `PUT`, `DELETE`).
2. Usar JWT o una sesión de administrador; una API key dentro de una APK es extraíble.
3. Aplicar rate limiting a reseñas y login.
4. Restringir `CORS_ORIGINS` a los dominios reales de Flutter Web.
5. Proteger o desactivar `/docs` y `/openapi.json` en producción.
6. Mantener MySQL en la red privada y desactivar el TCP Proxy después de usarlo.
7. Usar un usuario de base con privilegios mínimos, no root para la API.
8. Configurar backups y probar la restauración.
9. Validar y limitar la longitud de comentarios, nombres e imágenes.
10. Agregar monitoreo, logs y alertas de errores o abuso.
11. Usar HTTPS obligatorio y, con dominio propio, HSTS en el proxy o CDN.
12. No incluir credenciales en Git, en el APK ni en variables de compilación de Flutter.

## 10. Lista de verificación

- [ ] Servicio MySQL creado y activo.
- [ ] Esquema cargado en la base correcta.
- [ ] TCP Proxy desactivado después de cargar el esquema.
- [ ] Variables `DATABASE_*` configuradas con referencias al servicio MySQL.
- [ ] Backend desplegado con Root Directory `/backend`.
- [ ] Start Command usa `0.0.0.0` y `$PORT`.
- [ ] `/api/v1/health` responde `ok`.
- [ ] `/docs` abre por HTTPS.
- [ ] APK compilado con `API_BASE_URL=https://...`.
- [ ] APK probado en otro dispositivo con datos móviles.
- [ ] Backups o exportación de la base configurados.
- [ ] Endpoints de escritura protegidos antes de difundir la API.

## Enlaces

- Documentación de Railway para MySQL: <https://docs.railway.com/guides/mysql>
- Red privada de Railway: <https://docs.railway.com/networking/private-networking>
- Variables y referencias: <https://docs.railway.com/variables>
- Plan gratuito: <https://docs.railway.com/pricing/free-plan>
- Despliegue de FastAPI: <https://docs.railway.com/guides/fastapi>
