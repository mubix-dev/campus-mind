"""add is_verified to users

Revision ID: c4a8e2d6f1b9
Revises: b7d2f4a91c30
Create Date: 2026-12-24

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


revision: str = 'c4a8e2d6f1b9'
down_revision: Union[str, Sequence[str], None] = 'b7d2f4a91c30'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    op.add_column('users', sa.Column('is_verified', sa.Boolean(), server_default='false', nullable=False))
    op.execute("UPDATE users SET is_verified = true")


def downgrade() -> None:
    op.drop_column('users', 'is_verified')
