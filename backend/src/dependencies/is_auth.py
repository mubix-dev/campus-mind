from fastapi import Request,HTTPException,status,Depends
from src.utils.db import get_db
from sqlalchemy.ext.asyncio import AsyncSession
from src.utils.settings import settings
from src.models.user import UserModel
import jwt

async def is_authenticated(request:Request,db:AsyncSession=Depends(get_db)):

    token = None
    auth_header = request.headers.get("authorization")
    cookie_token = request.cookies.get("token")

    if auth_header and auth_header.startswith("Bearer "):
        token = auth_header.split(" ")[1]
    elif cookie_token:
        token = cookie_token

    if not token:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Not authenticated. No token provided in headers or cookies.",
        )

    try:
        data = jwt.decode(
            token,settings.SECRET_KEY,[settings.ALGORITHM]
        )
        user_id = int(data.get("_id"))
    except (jwt.InvalidTokenError, TypeError, ValueError):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid or expired token",
        )

    user = await db.get(UserModel, user_id)

    if not user:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED, detail="User not found"
        )

    return user

