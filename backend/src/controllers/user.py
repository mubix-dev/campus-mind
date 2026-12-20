from src.schemas.user import UserCreateSchema,UserLoginSchema,UserUpdateSchema
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from src.models.user import UserModel
from fastapi import HTTPException,status,Response,UploadFile
from pwdlib import PasswordHash
import jwt
from datetime import datetime,timezone,timedelta
from src.utils.settings import settings
from src.services.profile_pic import upload_profile_pic,delete_profile_pic

password_hash = PasswordHash.recommended()

ALLOWED_IMAGE_TYPES = {"image/jpeg", "image/png", "image/webp"}
MAX_IMAGE_SIZE = 5 * 1024 * 1024

def get_hashed_password(password):
    return password_hash.hash(password)

def verify_password(plain_password,hashed_password):
    return password_hash.verify(plain_password,hashed_password)

def create_token(user_id:int) -> str:
    expires_in = datetime.now(timezone.utc) + timedelta(minutes=settings.EXP_TIME)
    return jwt.encode(
        {"_id":user_id,"exp":expires_in},
        settings.SECRET_KEY,
        settings.ALGORITHM
    )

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

    token = create_token(user.id)

    response.set_cookie(
        key="token",
        value=token,
        httponly=True,
        samesite="none",
        secure=False,
        max_age=settings.EXP_TIME * 60
    )


    return {"token":token,"token_type":"bearer"}


async def update_user(body:UserUpdateSchema,current_user:UserModel,db:AsyncSession):
    for field,value in body.model_dump().items():
        setattr(current_user,field,value)
    await db.commit()
    await db.refresh(current_user)
    return current_user


async def update_profile_pic(file:UploadFile,current_user:UserModel,db:AsyncSession):
    if file.content_type not in ALLOWED_IMAGE_TYPES:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Only JPG, PNG or WEBP images are allowed"
        )

    data = await file.read()
    if len(data) > MAX_IMAGE_SIZE:
        raise HTTPException(
            status_code=status.HTTP_413_CONTENT_TOO_LARGE,
            detail="Image must be 5 MB or smaller"
        )

    await db.commit()
    try:
        url = await upload_profile_pic(current_user.id, data)
    except Exception as e:
        print("Profile pic upload failed:", e)
        raise HTTPException(
            status_code=status.HTTP_502_BAD_GATEWAY,
            detail="Could not upload the image, please try again"
        )

    current_user.profile_pic_url = url
    await db.commit()
    await db.refresh(current_user)
    return current_user


async def delete_user(current_user:UserModel,db:AsyncSession):
    try:
        await db.delete(current_user)
        await db.commit()
    except Exception:
        await db.rollback()
        raise

    if current_user.profile_pic_url:
        try:
            await delete_profile_pic(current_user.id)
        except Exception as e:
            print("Profile pic delete failed:", e)

