"""remove username from users table 

Revision ID: 86da84eac359
Revises: 
Create Date: 2026-10-21 02:00:26.721592

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


revision: str = '86da84eac359'
down_revision: Union[str, Sequence[str], None] = None
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    op.drop_constraint(op.f('users_username_key'), 'users', type_='unique')
    op.drop_column('users', 'username')


def downgrade() -> None:
    op.add_column('users', sa.Column('username', sa.VARCHAR(), autoincrement=False, nullable=False))
    op.create_unique_constraint(op.f('users_username_key'), 'users', ['username'], postgresql_nulls_not_distinct=False)
