from datetime import datetime

from sqlalchemy import CheckConstraint, ForeignKey, Index, String, Text, func
from sqlalchemy.dialects.mysql import BIGINT, JSON, TIMESTAMP, TINYINT
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column, relationship


class Base(DeclarativeBase):
    pass


class Destino(Base):
    __tablename__ = "destinos"
    __table_args__ = (
        Index("idx_destinos_nombre", "nombre"),
        Index("idx_destinos_categoria", "categoria"),
    )

    id: Mapped[str] = mapped_column(String(100), primary_key=True)
    nombre: Mapped[str] = mapped_column(String(150), nullable=False)
    municipio: Mapped[str] = mapped_column(String(150), nullable=False)
    ubicacion: Mapped[str] = mapped_column(String(150), nullable=False)
    categoria: Mapped[str] = mapped_column(String(100), nullable=False)
    descripcion: Mapped[str] = mapped_column(Text, nullable=False)
    historia: Mapped[str] = mapped_column(Text, nullable=False)
    actividades: Mapped[list[str]] = mapped_column(JSON, nullable=False)
    recomendaciones: Mapped[list[str]] = mapped_column(JSON, nullable=False)
    imagen: Mapped[str] = mapped_column(String(2048), nullable=False)
    creado_en: Mapped[datetime] = mapped_column(
        TIMESTAMP, server_default=func.current_timestamp(), nullable=False
    )
    actualizado_en: Mapped[datetime] = mapped_column(
        TIMESTAMP,
        server_default=func.current_timestamp(),
        onupdate=func.current_timestamp(),
        nullable=False,
    )

    resenas: Mapped[list["Resena"]] = relationship(
        back_populates="destino", cascade="all, delete-orphan"
    )


class Resena(Base):
    __tablename__ = "resenas"
    __table_args__ = (
        Index("idx_resenas_destino", "destino_id"),
        CheckConstraint(
            "calificacion BETWEEN 1 AND 5", name="chk_resenas_calificacion"
        ),
    )

    id: Mapped[int] = mapped_column(
        BIGINT(unsigned=True), primary_key=True, autoincrement=True
    )
    destino_id: Mapped[str] = mapped_column(
        String(100),
        ForeignKey("destinos.id", ondelete="CASCADE", onupdate="CASCADE"),
        nullable=False,
    )
    nombre: Mapped[str] = mapped_column(String(100), nullable=False)
    comentario: Mapped[str] = mapped_column(Text, nullable=False)
    calificacion: Mapped[int] = mapped_column(TINYINT(unsigned=True), nullable=False)
    creada_en: Mapped[datetime] = mapped_column(
        TIMESTAMP, server_default=func.current_timestamp(), nullable=False
    )

    destino: Mapped[Destino] = relationship(back_populates="resenas")
