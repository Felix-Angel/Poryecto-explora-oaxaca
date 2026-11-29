from datetime import datetime

from pydantic import BaseModel, ConfigDict, Field


class DestinoBase(BaseModel):
    nombre: str = Field(min_length=1, max_length=150)
    municipio: str = Field(min_length=1, max_length=150)
    ubicacion: str = Field(min_length=1, max_length=150)
    categoria: str = Field(min_length=1, max_length=100)
    descripcion: str = Field(min_length=1)
    historia: str = ""
    actividades: list[str] = Field(default_factory=list)
    recomendaciones: list[str] = Field(default_factory=list)
    imagen: str = Field(min_length=1, max_length=2048)


class DestinoCrear(DestinoBase):
    id: str | None = Field(default=None, min_length=1, max_length=100)


class DestinoActualizar(DestinoBase):
    pass


class DestinoRespuesta(DestinoBase):
    model_config = ConfigDict(from_attributes=True)

    id: str


class CategoriaRespuesta(BaseModel):
    categoria: str
    cantidad_destinos: int


class ResenaCrear(BaseModel):
    nombre: str = Field(min_length=1, max_length=100)
    comentario: str = Field(min_length=1)
    calificacion: int = Field(ge=1, le=5)


class ResenaRespuesta(ResenaCrear):
    model_config = ConfigDict(from_attributes=True)

    id: int
    destino_id: str
    creada_en: datetime
