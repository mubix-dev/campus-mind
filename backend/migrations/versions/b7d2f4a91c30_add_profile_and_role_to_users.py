"""add role, personal details and goals to users

Revision ID: b7d2f4a91c30
Revises: 86da84eac359
Create Date: 2026-12-20

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa
from sqlalchemy.dialects import postgresql


revision: str = 'b7d2f4a91c30'
down_revision: Union[str, Sequence[str], None] = '86da84eac359'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    op.add_column('users', sa.Column('role', sa.String(), server_default='student', nullable=False))
    op.add_column('users', sa.Column('age', sa.Integer(), nullable=True))
    op.add_column('users', sa.Column('gender', sa.String(), nullable=True))
    op.add_column('users', sa.Column('country', sa.String(), nullable=True))
    op.add_column('users', sa.Column('goals', postgresql.JSONB(), nullable=True))


def downgrade() -> None:
    for column in ('goals', 'country', 'gender', 'age', 'role'):
        op.drop_column('users', column)
