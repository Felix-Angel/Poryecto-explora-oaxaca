from fastapi import FastAPI, HTTPException, Request
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from sqlalchemy import text
from sqlalchemy.exc import SQLAlchemyError

from app.config import settings
from app.database import SessionLocal
from app.routers import destinos, resenas


app = FastAPI(
    title="Explora Oaxaca API",
    description=(
        "API para consultar y administrar destinos turísticos de Oaxaca "
        "y sus reseñas."
    ),
    version="1.0.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origins,
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(destinos.router)
app.include_router(resenas.router)


@app.get("/api/v1/health", tags=["Estado"])
def health_check() -> dict[str, str]:
    try:
        with SessionLocal() as db:
            db.execute(text("SELECT 1"))
    except SQLAlchemyError as error:
        raise HTTPException(
            status_code=503,
            detail=(
                "La API está activa, pero no puede conectarse a MySQL. "
                "Revisa las variables DATABASE_* del servicio y confirma que "
                "MySQL esté iniciado y disponible."
            ),
        ) from error
    return {"estado": "ok", "base_de_datos": "conectada"}


@app.exception_handler(SQLAlchemyError)
def error_de_base_de_datos(_request: Request, _error: SQLAlchemyError):
    return JSONResponse(
        status_code=503,
        content={
            "detail": (
                "No se pudo completar la operación en MySQL. "
                "Verifica la conexión, las variables DATABASE_* y que el "
                "esquema exista."
            )
        },
    )
