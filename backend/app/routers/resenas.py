from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.database import get_db
from app.models import Destino, Resena
from app.schemas import ResenaCrear, ResenaRespuesta


router = APIRouter(prefix="/api/v1/destinos/{destino_id}/resenas", tags=["Reseñas"])


@router.get("", response_model=list[ResenaRespuesta])
def listar_resenas(destino_id: str, db: Session = Depends(get_db)) -> list[Resena]:
    if db.get(Destino, destino_id) is None:
        raise HTTPException(status_code=404, detail="No se encontró el destino.")
    consulta = (
        select(Resena)
        .where(Resena.destino_id == destino_id)
        .order_by(Resena.creada_en.desc(), Resena.id.desc())
    )
    return list(db.scalars(consulta).all())


@router.post(
    "",
    response_model=ResenaRespuesta,
    status_code=status.HTTP_201_CREATED,
)
def crear_resena(
    destino_id: str,
    datos: ResenaCrear,
    db: Session = Depends(get_db),
) -> Resena:
    if db.get(Destino, destino_id) is None:
        raise HTTPException(status_code=404, detail="No se encontró el destino.")
    resena = Resena(destino_id=destino_id, **datos.model_dump())
    db.add(resena)
    db.commit()
    db.refresh(resena)
    return resena
