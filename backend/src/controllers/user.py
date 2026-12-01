from src.schemas.user import UserCreateSchema,UserLoginSchema
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from src.models.user import UserModel
from fastapi import HTTPException,status,Response,Request,Depends
from pwdlib import PasswordHash
import jwt
from datetime import datetime,timezone,timedelta
from src.utils.settings import settings
from src.utils.db import get_db

password_hash = PasswordHash.recommended()

def get_hashed_password(password):
    return password_hash.hash(password)

def verify_password(plain_password,hashed_password):
    return password_hash.verify(plain_password,hashed_password)

async def register(body:UserCreateSchema,db:AsyncSession):

    result = await db.execute(
        select(UserModel).where(
            UserModel.email == body.email.lower()
        )
    )

    is_user_exist = result.scalars().first()

    if is_user_exist:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="User already exists!"
        )

    if len(body.name) < 4:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Username must be at least 4 characters long!"
        )

    if len(body.password) < 8:
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_CONTENT,
            detail="Password must be atleast 8 characters long!"
        )


    hashed_password = get_hashed_password(body.password)

    try:
        new_user = UserModel(
            name = body.name,
            email = body.email.lower(),
            password = hashed_password
        )

        db.add(new_user)
        await db.commit()
        await db.refresh(new_user)


    except Exception:
        await db.rollback()
        raise

    return new_user


async def login(body:UserLoginSchema,response:Response,db:AsyncSession):

    result = await db.execute(
        select(UserModel).where(
            UserModel.email == body.email.lower()
        )
    )

    user = result.scalars().first()

    if not user or not verify_password(body.password,user.password):
        raise HTTPException(
            status_code= status.HTTP_401_UNAUTHORIZED,
            detail="Invalid Credentials"
        )

    expires_in = datetime.now(timezone.utc) + timedelta(minutes=settings.EXP_TIME)

    token = jwt.encode(
        {"_id":user.id,"exp":expires_in},
        settings.SECRET_KEY,
        settings.ALGORITHM
    )

    response.set_cookie(
        key="token",
        value=token,
        httponly=True,
        samesite="none",
        secure=False,
        max_age=settings.EXP_TIME * 60
    )


    return {"token":token,"token_type":"bearer"}


async def get_curr_user(request:Request,db:AsyncSession=Depends(get_db)):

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
    except jwt.InvalidTokenError:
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


async def delete_user(current_user:UserModel,db:AsyncSession):
    try:
        await db.delete(current_user)
        await db.commit()
    except Exception:
        await db.rollback()
        raise

