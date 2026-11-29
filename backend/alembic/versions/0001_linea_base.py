"""Registra como línea base el esquema creado desde schema.sql.

Revision ID: 0001_linea_base
Revises:
"""

revision = "0001_linea_base"
down_revision = None
branch_labels = None
depends_on = None


def upgrade() -> None:
    # Las tablas iniciales se crean desde database/schema.sql en Workbench.
    pass


def downgrade() -> None:
    # No se eliminan las tablas base desde esta migración.
    pass
