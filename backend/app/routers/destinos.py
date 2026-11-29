import re
import unicodedata

from fastapi import APIRouter, Depends, HTTPException, Query, Response, status
from sqlalchemy import func, or_, select
from sqlalchemy.orm import Session

from app.database import get_db
from app.models import Destino
from app.schemas import (
    CategoriaRespuesta,
    DestinoActualizar,
    DestinoCrear,
    DestinoRespuesta,
)


router = APIRouter(prefix="/api/v1", tags=["Destinos"])


def _crear_id(nombre: str, db: Session) -> str:
    normalizado = unicodedata.normalize("NFKD", nombre)
    sin_acentos = "".join(
        caracter for caracter in normalizado if not unicodedata.combining(caracter)
    )
    base = re.sub(r"[^a-z0-9]+", "-", sin_acentos.lower()).strip("-") or "destino"
    candidato = base
    consecutivo = 2
    while db.get(Destino, candidato) is not None:
        candidato = f"{base}-{consecutivo}"
        consecutivo += 1
    return candidato


@router.get("/destinos", response_model=list[DestinoRespuesta])
def listar_destinos(
    buscar: str | None = Query(default=None, min_length=1),
    categoria: str | None = Query(default=None, min_length=1),
    db: Session = Depends(get_db),
) -> list[Destino]:
    consulta = select(Destino)
    if buscar:
        termino = f"%{buscar.strip()}%"
        consulta = consulta.where(
            or_(
                Destino.nombre.like(termino),
                Destino.municipio.like(termino),
                Destino.ubicacion.like(termino),
                Destino.descripcion.like(termino),
            )
        )
    if categoria:
        consulta = consulta.where(Destino.categoria == categoria.strip())
    return list(db.scalars(consulta.order_by(Destino.nombre)).all())


@router.get("/categorias", response_model=list[CategoriaRespuesta])
def listar_categorias(db: Session = Depends(get_db)) -> list[dict[str, str | int]]:
    filas = db.execute(
        select(Destino.categoria, func.count(Destino.id).label("cantidad_destinos"))
        .group_by(Destino.categoria)
        .order_by(Destino.categoria)
    ).all()
    return [
        {"categoria": categoria, "cantidad_destinos": cantidad}
        for categoria, cantidad in filas
    ]


@router.get("/destinos/{destino_id}", response_model=DestinoRespuesta)
def obtener_destino(destino_id: str, db: Session = Depends(get_db)) -> Destino:
    destino = db.get(Destino, destino_id)
    if destino is None:
        raise HTTPException(status_code=404, detail="No se encontró el destino.")
    return destino


@router.post(
    "/destinos",
    response_model=DestinoRespuesta,
    status_code=status.HTTP_201_CREATED,
)
def crear_destino(datos: DestinoCrear, db: Session = Depends(get_db)) -> Destino:
    valores = datos.model_dump(exclude={"id"})
    destino_id = datos.id or _crear_id(datos.nombre, db)
    if db.get(Destino, destino_id) is not None:
        raise HTTPException(status_code=409, detail="Ya existe un destino con ese ID.")

    destino = Destino(id=destino_id, **valores)
    db.add(destino)
    db.commit()
    db.refresh(destino)
    return destino


@router.put("/destinos/{destino_id}", response_model=DestinoRespuesta)
def actualizar_destino(
    destino_id: str,
    datos: DestinoActualizar,
    db: Session = Depends(get_db),
) -> Destino:
    destino = db.get(Destino, destino_id)
    if destino is None:
        raise HTTPException(status_code=404, detail="No se encontró el destino.")
    for campo, valor in datos.model_dump().items():
        setattr(destino, campo, valor)
    db.commit()
    db.refresh(destino)
    return destino


@router.delete("/destinos/{destino_id}", status_code=status.HTTP_204_NO_CONTENT)
def eliminar_destino(destino_id: str, db: Session = Depends(get_db)) -> Response:
    destino = db.get(Destino, destino_id)
    if destino is None:
        raise HTTPException(status_code=404, detail="No se encontró el destino.")
    db.delete(destino)
    db.commit()
    return Response(status_code=status.HTTP_204_NO_CONTENT)
