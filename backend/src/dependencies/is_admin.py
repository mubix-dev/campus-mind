from fastapi import Depends, HTTPException, status
from src.dependencies.is_auth import is_authenticated
from src.models.user import UserModel


async def is_admin(user: UserModel = Depends(is_authenticated)):
    if user.role != "admin":
        raise HTTPException(status.HTTP_403_FORBIDDEN, "Admins only")
    return user
