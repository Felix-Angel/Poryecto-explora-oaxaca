# Pruebas de la API en Postman

## Importar la API como colección

Si Postman rechaza el archivo de colección, importa la especificación OpenAPI que genera FastAPI:

1. Inicia FastAPI.
2. En Postman, selecciona **Import** y luego **File**.
3. Elige `explora_oaxaca.openapi.json` de esta carpeta.
4. En la vista previa, selecciona la opción para generar una colección a partir de la especificación.
5. Importa la colección generada. Sus solicitudes usan `http://127.0.0.1:8000`.

También puedes importar desde **Link** usando `http://127.0.0.1:8000/openapi.json` mientras FastAPI esté activo. El archivo `Explora Oaxaca API.postman_collection.json` sigue disponible como alternativa directa.

## Preparación

1. Inicia MySQL Server.
2. Inicia FastAPI desde la raíz del proyecto:

   ```powershell
   backend\.venv\Scripts\python.exe -m uvicorn app.main:app --app-dir backend --reload
   ```

3. En Postman, selecciona **Import** y carga `Explora Oaxaca API.postman_collection.json`.
4. Abre la colección y confirma que `base_url` tenga el valor `http://127.0.0.1:8000`.

## Ejecución manual recomendada

Envía las solicitudes de la colección de la 1 a la 10, en orden, y revisa el código HTTP y el cuerpo de cada respuesta. El destino de prueba usa el ID fijo `postman-prueba-destino` para facilitar su consulta desde Workbench.

Después de la solicitud 10, antes de borrar el destino, consulta los registros desde MySQL Workbench:

```sql
USE explora_oaxaca;

SELECT id, nombre, categoria
FROM destinos
WHERE id = 'postman-prueba-destino';

SELECT id, destino_id, nombre, calificacion, comentario
FROM resenas
WHERE destino_id = 'postman-prueba-destino';
```

Debes ver el destino temporal actualizado y una reseña con calificación 5. Después vuelve a Postman y ejecuta la solicitud 11, que elimina el destino temporal. La clave foránea borra también su reseña. La solicitud 12 debe responder `404`. Comprueba la limpieza repitiendo las consultas: ambas deben devolver cero filas para ese ID.

No ejecutes la solicitud 11 antes de revisar los datos en Workbench, porque elimina el registro temporal y su reseña. Si Postman responde `409` al crear el destino, ejecuta primero la solicitud 11 para limpiar una prueba anterior y vuelve a intentar la solicitud 7.

## Resultados esperados

| Operación | Código esperado |
|---|---:|
| Comprobar conexión | 200 |
| Consultar, buscar, filtrar y detalle | 200 |
| Crear destino | 201 |
| Actualizar destino | 200 |
| Crear reseña | 201 |
| Consultar reseñas | 200 |
| Eliminar destino temporal | 204 |
| Consultar destino eliminado | 404 |
