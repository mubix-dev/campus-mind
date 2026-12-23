import asyncio
import sys
from sqlalchemy import update
from src.models.user import UserModel
from src.utils.db import AsyncLocalSession, engine


async def main(email: str, role: str):
    async with AsyncLocalSession() as db:
        result = await db.execute(update(UserModel).where(UserModel.email == email.lower()).values(role=role))
        await db.commit()
    await engine.dispose()
    print(f"{email} is now {role}" if result.rowcount else f"No user with the email {email}")


if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit("Use: uv run python make_admin.py EMAIL [admin|student]")
    asyncio.run(main(sys.argv[1], sys.argv[2] if len(sys.argv) > 2 else "admin"))
