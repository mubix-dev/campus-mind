import asyncio
import cloudinary
import cloudinary.uploader
from src.utils.settings import settings

cloudinary.config(
    cloud_name = settings.CLOUDINARY_CLOUD_NAME,
    api_key = settings.CLOUDINARY_API_KEY,
    api_secret = settings.CLOUDINARY_API_SECRET,
    secure = True,
)

def _public_id(user_id: int) -> str:
    # One image per user: a new upload overwrites the old one, so nothing is left behind.
    return f"campusmind/profile_pics/user_{user_id}"

async def upload_profile_pic(user_id: int, data: bytes) -> str:
    # The Cloudinary SDK is blocking, so run it in a thread to keep the server responsive.
    result = await asyncio.to_thread(
        cloudinary.uploader.upload,
        data,
        public_id = _public_id(user_id),
        asset_folder = "campusmind/profile_pics",   # folder shown in the Cloudinary Media Library
        overwrite = True,
        invalidate = True,
        transformation = [{"width": 400, "height": 400, "crop": "fill", "gravity": "face"}],
    )
    return result["secure_url"]

async def delete_profile_pic(user_id: int) -> None:
    await asyncio.to_thread(cloudinary.uploader.destroy, _public_id(user_id), invalidate=True)
