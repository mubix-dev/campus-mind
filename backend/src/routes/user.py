from fastapi import APIRouter,status,Depends,Response,UploadFile,BackgroundTasks
from src.schemas.user import UserCreateSchema,UserOutputSchema,UserLoginSchema,UserUpdateSchema,EmailSchema,VerifySchema,ResetPasswordSchema
from sqlalchemy.ext.asyncio import AsyncSession
from src.utils.db import get_db
from src.controllers import user
from src.dependencies.rate_limit import rate_limiter
from src.dependencies.is_auth import is_authenticated
from src.models.user import UserModel

user_router = APIRouter(prefix="/users")

@user_router.post("/register",response_model=UserOutputSchema,status_code=status.HTTP_201_CREATED,dependencies=[Depends(rate_limiter)])
async def register(body:UserCreateSchema,db:AsyncSession=Depends(get_db)):
    return await user.register(body,db)

@user_router.post("/login",status_code=status.HTTP_200_OK,dependencies=[Depends(rate_limiter)])
async def login(body:UserLoginSchema,response:Response,db:AsyncSession=Depends(get_db)):
    return await user.login(body,response,db)

@user_router.post("/verify-email",status_code=status.HTTP_200_OK,dependencies=[Depends(rate_limiter)])
async def verify_email(body:VerifySchema,response:Response,background:BackgroundTasks,db:AsyncSession=Depends(get_db)):
    return await user.verify_email(body,response,background,db)

@user_router.post("/resend-code",status_code=status.HTTP_200_OK,dependencies=[Depends(rate_limiter)])
async def resend_code(body:EmailSchema,db:AsyncSession=Depends(get_db)):
    return await user.resend_code(body,db)

@user_router.post("/forgot-password",status_code=status.HTTP_200_OK,dependencies=[Depends(rate_limiter)])
async def forgot_password(body:EmailSchema,db:AsyncSession=Depends(get_db)):
    return await user.forgot_password(body,db)

@user_router.post("/reset-password",status_code=status.HTTP_200_OK,dependencies=[Depends(rate_limiter)])
async def reset_password(body:ResetPasswordSchema,db:AsyncSession=Depends(get_db)):
    return await user.reset_password(body,db)

@user_router.get("/me",response_model=UserOutputSchema, status_code=status.HTTP_200_OK)
async def get_me(current_user:UserModel=Depends(is_authenticated)):
    return current_user

@user_router.put("/me",response_model=UserOutputSchema,status_code=status.HTTP_200_OK)
async def update_me(body:UserUpdateSchema,current_user:UserModel=Depends(is_authenticated),db:AsyncSession=Depends(get_db)):
    return await user.update_user(body,current_user,db)

@user_router.put("/me/profile-pic",response_model=UserOutputSchema,status_code=status.HTTP_200_OK)
async def update_profile_pic(file:UploadFile,current_user:UserModel=Depends(is_authenticated),db:AsyncSession=Depends(get_db)):
    return await user.update_profile_pic(file,current_user,db)

@user_router.delete("/me",status_code=status.HTTP_204_NO_CONTENT)
async def delete_me(current_user:UserModel=Depends(is_authenticated),db:AsyncSession=Depends(get_db)):
    await user.delete_user(current_user,db)