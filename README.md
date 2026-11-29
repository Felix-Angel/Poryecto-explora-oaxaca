# Explora Oaxaca

Aplicación Flutter para explorar destinos turísticos de Oaxaca. El catálogo, la búsqueda, las categorías, el detalle, la administración y las reseñas consultan la API local desarrollada con FastAPI y almacenan la información en MySQL.

## Estructura principal

- `lib/`: aplicación Flutter, organizada por funciones y pantallas.
- `lib/data/`: repositorio que consulta los endpoints de destinos.
- `lib/core/network/`: configuración de la URL base de la API.
- `lib/features/resenas/`: modelo, repositorio y pantallas de reseñas.
- `backend/`: API FastAPI, modelos SQLAlchemy, configuración y esquema SQL.
- `backend/postman/`: colección Postman y especificación OpenAPI.

## Requisitos

- Flutter y Dart instalados.
- Python instalado y las dependencias de `backend/requirements.txt`.
- MySQL Server iniciado, con la base `explora_oaxaca` creada y configurada en `backend/.env`.
- MySQL Workbench sirve para administrar la base; no necesita permanecer abierto para que la API use MySQL.

## Iniciar la aplicación en Windows

Abre dos terminales en la raíz del proyecto.

En la primera, inicia la API:

```powershell
backend\.venv\Scripts\python.exe -m uvicorn app.main:app --app-dir backend --reload
```

Confirma que la API esté disponible en `http://127.0.0.1:8000/docs` y que `http://127.0.0.1:8000/api/v1/health` reporte la conexión con MySQL.

En la segunda, prepara Flutter e inicia la app para navegador:

```powershell
flutter pub get
flutter run -d chrome
```

La configuración predeterminada usa `http://127.0.0.1:8000` para navegador y escritorio, y `http://10.0.2.2:8000` para el emulador Android.

### Teléfono físico

El teléfono y la computadora deben estar en la misma red. Inicia Uvicorn escuchando en la red local:

```powershell
backend\.venv\Scripts\python.exe -m uvicorn app.main:app --app-dir backend --reload --host 0.0.0.0
```

Después ejecuta Flutter sustituyendo la dirección por la IPv4 local de la computadora:

```powershell
flutter run --dart-define=API_BASE_URL=http://192.168.1.25:8000
```

Si Windows solicita permitir Python en redes privadas, autoriza el acceso para poder conectar el teléfono.

## Endpoints usados por Flutter

- `GET /api/v1/destinos` y `GET /api/v1/destinos?buscar=...`
- `GET /api/v1/destinos?categoria=...` y `GET /api/v1/categorias`
- `GET /api/v1/destinos/{id}`
- `POST`, `PUT` y `DELETE /api/v1/destinos/{id}` (el alta usa `POST /api/v1/destinos`)
- `GET` y `POST /api/v1/destinos/{id}/resenas`

La documentación completa de la API está en `backend/README.md`; la documentación interactiva se publica en `/docs` mientras FastAPI está iniciado.

La guía para instalar el proyecto en otra computadora, configurar credenciales locales y compartir cambios mediante Git está en [`docs/etapa_7_instalacion_y_colaboracion.md`](docs/etapa_7_instalacion_y_colaboracion.md).
