# Backend local de Explora Oaxaca

API REST hecha con FastAPI y MySQL. El archivo `database/schema.sql` crea la base local y carga los destinos iniciales. `alembic/` contiene la configuración para registrar cambios futuros del esquema.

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

Para configurar una copia del repositorio en otra computadora y coordinar los cambios con Git, consulta [`../docs/etapa_7_instalacion_y_colaboracion.md`](../docs/etapa_7_instalacion_y_colaboracion.md).
