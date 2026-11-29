# Etapa 7. Instalación, configuración local y colaboración

## Objetivo

Dejar el proyecto listo para que otra persona pueda obtenerlo desde Git, configurar sus propias credenciales de MySQL y ejecutar Flutter y FastAPI en su computadora. Las credenciales y la base de datos son locales a cada computadora; Git comparte el código y los archivos de inicialización, no la contraseña ni los registros creados durante el uso.

## Archivos que se comparten

- `backend/.env.example`: plantilla de configuración de la conexión con MySQL, sin la contraseña real.
- `backend/database/schema.sql`: crea la base `explora_oaxaca`, las tablas y carga los datos iniciales.
- `backend/requirements.txt`: dependencias de Python para la API.
- `pubspec.yaml` y `pubspec.lock`: dependencias de Flutter y versiones resueltas.
- `README.md`, `backend/README.md` y este documento: instrucciones de instalación y ejecución.

## Archivos que no se deben subir

- `backend/.env`: contiene la contraseña que cada persona usa en su MySQL local.
- `backend/.venv/`: entorno virtual de Python, que debe crearse en cada computadora.
- `.dart_tool/`, `build/` y otros artefactos temporales de Flutter.

El `.gitignore` excluye esos archivos. La plantilla `.env.example` sí se comparte. No se debe copiar la contraseña de una persona a esa plantilla ni agregar `.env` a Git con `git add -f`.

## Instalación en una computadora nueva con Windows

### 1. Obtener los cambios del repositorio

Después de que quien desarrolla confirme y suba los cambios a Git, clonar el repositorio:

```powershell
git clone <URL-del-repositorio>
cd Poryecto-explora-oaxaca
```

Si el trabajo se subió a una rama específica, cambiar a esa rama después de clonar:

```powershell
git switch <nombre-de-la-rama>
```

Se requieren Git, Flutter, Python y MySQL Server 8.0. MySQL Workbench se utiliza para ejecutar y consultar SQL. Postman es opcional para esta instalación; sirve para probar la API por separado.

### 2. Crear la base local en MySQL Workbench

1. Iniciar el servicio **MySQL80** desde Windows si no está activo.
2. Abrir MySQL Workbench y conectarse al servidor local con la cuenta y contraseña propias.
3. Abrir `backend/database/schema.sql` desde **File > Open SQL Script**.
4. Ejecutar el script con el botón del rayo.
5. Actualizar el panel **Schemas** y confirmar que aparezca `explora_oaxaca`, con las tablas `destinos` y `resenas`.

El script incluye destinos iniciales. Se puede ejecutar más de una vez: usa `CREATE TABLE IF NOT EXISTS` e `INSERT IGNORE` para no duplicar los IDs existentes.

### 3. Configurar las credenciales de la API

Desde la raíz del repositorio, crear el archivo local a partir de la plantilla:

```powershell
Copy-Item backend/.env.example backend/.env
```

Editar `backend/.env` con los datos del MySQL de esa computadora. Por ejemplo:

```dotenv
DATABASE_HOST=127.0.0.1
DATABASE_PORT=3306
DATABASE_NAME=explora_oaxaca
DATABASE_USER=root
DATABASE_PASSWORD=CONTRASEÑA_LOCAL_DE_MYSQL
```

`DATABASE_PASSWORD` debe ser la contraseña local del usuario indicado en `DATABASE_USER`. No se cambia ni se sube el archivo `.env.example`; cada desarrollador conserva su propio `backend/.env`.

### 4. Instalar y ejecutar FastAPI

Desde la raíz del proyecto, crear un entorno virtual e instalar las dependencias:

```powershell
py -m venv backend/.venv
backend\.venv\Scripts\python.exe -m pip install -r backend/requirements.txt
```

Iniciar la API:

```powershell
backend\.venv\Scripts\python.exe -m uvicorn app.main:app --app-dir backend --reload
```

En el navegador, comprobar:

- `http://127.0.0.1:8000/api/v1/health` debe responder con estado `ok` y base de datos `conectada`.
- `http://127.0.0.1:8000/docs` debe mostrar la documentación interactiva.

La terminal de FastAPI debe permanecer abierta mientras Flutter use la API. Workbench puede cerrarse después de iniciar el servicio MySQL; la API se conecta directamente a MySQL Server.

### 5. Instalar e iniciar Flutter

Abrir una segunda terminal en la raíz del proyecto:

```powershell
flutter pub get
flutter devices
flutter run -d <id-del-emulador>
```

Para Chrome, se puede usar `flutter run -d chrome`. En el emulador Android, la configuración predeterminada de la aplicación apunta a `http://10.0.2.2:8000`, que permite al emulador alcanzar FastAPI en la computadora anfitriona. Para navegador o escritorio se usa `http://127.0.0.1:8000`.

La terminal donde se ejecuta Flutter también debe seguir abierta durante la sesión.

### 6. Usar un teléfono Android físico (opcional)

El teléfono y la computadora deben estar conectados a la misma red. Iniciar FastAPI para aceptar conexiones de la red local:

```powershell
backend\.venv\Scripts\python.exe -m uvicorn app.main:app --app-dir backend --reload --host 0.0.0.0
```

Obtener la IPv4 de la computadora con `ipconfig` y pasarla a Flutter:

```powershell
flutter run --dart-define=API_BASE_URL=http://192.168.1.25:8000
```

Reemplazar `192.168.1.25` por la dirección IPv4 real. Si el Firewall de Windows lo solicita, permitir Python en redes privadas.

## Verificación de funcionamiento

1. Confirmar que `/api/v1/health` responda indicando conexión con MySQL.
2. Abrir Flutter y comprobar que aparezca el catálogo inicial.
3. Crear un destino desde administración y confirmar que aparece en la app.
4. En Workbench, consultar el registro:

   ```sql
   USE explora_oaxaca;
   SELECT id, nombre, categoria FROM destinos ORDER BY nombre;
   ```

5. Publicar una reseña y consultarla en la pantalla de reseñas o en Workbench:

   ```sql
   SELECT id, destino_id, nombre, calificacion
   FROM resenas
   ORDER BY id DESC;
   ```

## Flujo de colaboración con Git

Antes de subir cambios, revisar qué archivos se incluirán:

```powershell
git status --short
git check-ignore backend/.env backend/.venv
```

La segunda orden debe mostrar que `backend/.env` y `backend/.venv` están ignorados. Agregar, confirmar y subir el código, documentación, esquema SQL y archivos de dependencias:

```powershell
git add .gitignore README.md backend docs lib android pubspec.yaml pubspec.lock
git status --short
git commit -m "Completar integracion Flutter con FastAPI"
git push -u origin <nombre-de-la-rama>
```

Revisar el segundo `git status --short` antes de confirmar para comprobar que `backend/.env` no aparezca entre los archivos preparados. No usar `git add -f` para ese archivo.

Después de que los cambios estén en Git, el compañero clona el repositorio o actualiza su copia con `git pull`. Luego ejecuta los pasos de instalación: crea su propia base, copia y edita `.env.example`, instala las dependencias y arranca ambos servicios.

## Qué se comparte y qué queda separado

Git sincroniza el código, el esquema y los destinos iniciales incluidos en `schema.sql`. La contraseña de MySQL y los destinos o reseñas añadidos desde la aplicación permanecen en la computadora donde se crearon. El compañero tendrá una base local independiente. Para transferir registros nuevos, se requiere exportarlos e importarlos mediante un respaldo SQL; no se comparten al hacer `git pull`.
