# Backend de Explora Oaxaca

API REST hecha con FastAPI y MySQL. El archivo `database/schema.sql` crea la base local `explora_oaxaca` y carga los destinos iniciales. Para Railway se usa `database/railway_schema.sql`, que crea las tablas sobre la base que Railway ya administra. `alembic/` contiene la configuración para registrar cambios futuros del esquema.

## Preparación en Windows

Desde la raíz del proyecto, crear el entorno e instalar dependencias:

```powershell
py -m venv backend/.venv
backend\.venv\Scripts\python.exe -m pip install -r backend/requirements.txt
```

Copiar `.env.example` como `.env` dentro de `backend/` y configurar `DATABASE_PASSWORD` con la contraseña de MySQL. Si se usa otro usuario, ajustar `DATABASE_USER`. No subir `.env` al repositorio.

Iniciar la API desde la raíz del proyecto:

```powershell
backend\.venv\Scripts\python.exe -m uvicorn app.main:app --app-dir backend --reload
```

La documentación interactiva queda en `http://127.0.0.1:8000/docs` y el estado de conexión con MySQL en `http://127.0.0.1:8000/api/v1/health`.

Para registrar la línea base de Alembic en la base ya creada desde Workbench, ejecutar desde `backend/`:

```powershell
.\.venv\Scripts\alembic.exe upgrade head
```

Para proponer una migración después de modificar los modelos, usar `alembic revision --autogenerate -m "descripcion del cambio"` y revisar el archivo generado antes de ejecutar `alembic upgrade head`.

## Despliegue en Railway

La guía completa está en [`../docs/etapa_8_despliegue_railway.md`](../docs/etapa_8_despliegue_railway.md). Resumen:

1. Crear un servicio MySQL en el mismo proyecto de Railway.
2. Cargar `database/railway_schema.sql` en la base indicada por `MYSQLDATABASE` (normalmente `railway`), usando el usuario `MYSQLUSER`. No se necesita crear otra base ni usar root.
3. Crear el servicio del backend desde GitHub y configurar **Root Directory** `/backend`.
4. Configurar las variables del servicio:
   ```text
   DATABASE_HOST=${{MySQL.MYSQLHOST}}
   DATABASE_PORT=${{MySQL.MYSQLPORT}}
   DATABASE_NAME=${{MySQL.MYSQLDATABASE}}
   DATABASE_USER=${{MySQL.MYSQLUSER}}
   DATABASE_PASSWORD=${{MySQL.MYSQLPASSWORD}}
   CORS_ORIGINS=*
   ```
   Cambiar `MySQL` por el nombre exacto del servicio de base de datos.
5. Usar como comandos:
   ```bash
   pip install -r requirements.txt
   python -m uvicorn app.main:app --host 0.0.0.0 --port $PORT
   ```
   El repositorio incluye `Procfile` con el mismo comando de inicio. Si se define un Start Command en Railway, ese tiene prioridad.
6. Generar el dominio HTTPS y comprobar `https://TU-DOMINIO/api/v1/health` y `https://TU-DOMINIO/docs`.

Si se prefiere crear la base `explora_oaxaca`, se puede ejecutar `schema.sql` como root y configurar `DATABASE_NAME=explora_oaxaca`. Si el usuario no tiene permiso `CREATE DATABASE`, usar `railway_schema.sql`.

No guardar contraseñas ni cadenas de conexión en el repositorio. Las credenciales se configuran únicamente en Railway.

## Endpoints

| Método | Ruta | Uso |
|---|---|---|
| GET | `/api/v1/health` | Comprueba la conexión con MySQL |
| GET | `/api/v1/destinos` | Lista destinos; admite `buscar` y `categoria` |
| GET | `/api/v1/categorias` | Lista categorías con conteo de destinos |
| GET | `/api/v1/destinos/{destino_id}` | Consulta un destino |
| POST | `/api/v1/destinos` | Crea un destino; el ID se genera si se omite |
| PUT | `/api/v1/destinos/{destino_id}` | Actualiza todos los datos del destino |
| DELETE | `/api/v1/destinos/{destino_id}` | Elimina el destino y sus reseñas asociadas |
| GET | `/api/v1/destinos/{destino_id}/resenas` | Lista las reseñas del destino |
| POST | `/api/v1/destinos/{destino_id}/resenas` | Agrega una reseña con calificación de 1 a 5 |

Los endpoints leen y escriben en MySQL. Si la conexión o el esquema no están disponibles, los endpoints de datos devuelven un error HTTP 503; la documentación `/docs` sigue siendo accesible para facilitar la configuración.

Para configurar una copia del repositorio en otra computadora y coordinar los cambios con Git, consulta [`../docs/etapa_7_instalacion_y_colaboracion.md`](../docs/etapa_7_instalacion_y_colaboracion.md). Para desplegar la API y MySQL en Railway, consulta [`../docs/etapa_8_despliegue_railway.md`](../docs/etapa_8_despliegue_railway.md).
