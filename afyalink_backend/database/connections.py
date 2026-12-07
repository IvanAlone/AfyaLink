import os

from dotenv import load_dotenv
from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker, create_async_engine
from sqlalchemy.engine import URL
from sqlalchemy.orm import DeclarativeBase

load_dotenv()

DATABASE_URL = os.getenv("DATABASE_URL")
if not DATABASE_URL:
    required_settings = (
        "POSTGRES_USER",
        "POSTGRES_PASSWORD",
        "POSTGRES_HOST",
        "POSTGRES_PORT",
        "POSTGRES_DB",
    )
    missing_settings = [name for name in required_settings if not os.getenv(name)]
    if missing_settings:
        missing = ", ".join(missing_settings)
        raise RuntimeError(f"Missing PostgreSQL settings in afyalink_backend/.env: {missing}")

    DATABASE_URL = URL.create(
        drivername="postgresql+asyncpg",
        username=os.environ["POSTGRES_USER"],
        password=os.environ["POSTGRES_PASSWORD"],
        host=os.environ["POSTGRES_HOST"],
        port=int(os.environ["POSTGRES_PORT"]),
        database=os.environ["POSTGRES_DB"],
    )

engine = create_async_engine(DATABASE_URL, echo=False, future=True)

AsyncSessionLocal = async_sessionmaker(
    bind=engine,
    class_=AsyncSession,
    expire_on_commit=False,
)


class Base(DeclarativeBase):
    pass


async def init_db() -> None:
    """Verifies PostGIS and creates the application tables on startup."""
    async with engine.begin() as conn:
        postgis_installed = await conn.scalar(
            text("SELECT EXISTS (SELECT 1 FROM pg_extension WHERE extname = 'postgis')")
        )
        if not postgis_installed:
            raise RuntimeError(
                "PostGIS is not enabled in afyalink_db. Run "
                "'sudo -u postgres psql -d afyalink_db -f database/enable_postgis.sql' "
                "once, then restart the API."
            )

        await conn.run_sync(Base.metadata.create_all)
        await conn.execute(
            text(
                "ALTER TABLE health_facilities "
                "ADD COLUMN IF NOT EXISTS emergency_contact_numbers "
                "JSON NOT NULL DEFAULT '[]'::json"
            )
        )
        await conn.execute(
            text("ALTER TABLE users ALTER COLUMN phone_number DROP NOT NULL")
        )


async def get_db():
    """FastAPI dependency yielding an async PostgreSQL session."""
    async with AsyncSessionLocal() as session:
        yield session
