import secrets
from src.utils.redis import redis_client

CODE_MINUTES = 15
MAX_TRIES = 5


async def new_code(purpose: str, email: str) -> str:
    code = f"{secrets.randbelow(1_000_000):06d}"
    await redis_client.set(f"code:{purpose}:{email}", code, ex=CODE_MINUTES * 60)
    await redis_client.delete(f"tries:{purpose}:{email}")
    return code


async def check_code(purpose: str, email: str, code: str) -> bool:
    tries_key = f"tries:{purpose}:{email}"
    tries = await redis_client.incr(tries_key)
    await redis_client.expire(tries_key, CODE_MINUTES * 60)

    saved = await redis_client.get(f"code:{purpose}:{email}")
    if saved is None or tries > MAX_TRIES or not secrets.compare_digest(saved.decode(), code):
        return False

    await redis_client.delete(f"code:{purpose}:{email}", tries_key)
    return True
