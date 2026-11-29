import os
from pathlib import Path

from dotenv import load_dotenv
from sqlalchemy import URL


BACKEND_DIR = Path(__file__).resolve().parents[1]
load_dotenv(BACKEND_DIR / ".env")


class Settings:
    database_host = os.getenv("DATABASE_HOST", "127.0.0.1")
    database_port = int(os.getenv("DATABASE_PORT", "3306"))
    database_name = os.getenv("DATABASE_NAME", "explora_oaxaca")
    database_user = os.getenv("DATABASE_USER", "root")
    database_password = os.getenv("DATABASE_PASSWORD", "")
    cors_origins = [
        origin.strip()
        for origin in os.getenv("CORS_ORIGINS", "*").split(",")
        if origin.strip()
    ]

    @property
    def database_url(self) -> URL:
        return URL.create(
            drivername="mysql+pymysql",
            username=self.database_user,
            password=self.database_password,
            host=self.database_host,
            port=self.database_port,
            database=self.database_name,
            query={"charset": "utf8mb4"},
        )


settings = Settings()
