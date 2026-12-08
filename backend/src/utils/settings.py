from pydantic_settings import BaseSettings,SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env",extra="ignore")

    DB_URI : str
    EXP_TIME : int
    SECRET_KEY:str
    ALGORITHM :str
    REDIS_URL :str
    LLM_API_KEY:str
    LLM_MODEL:str

settings = Settings()