from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

# Import the models before startup so SQLAlchemy registers their metadata.
from database import modals  # noqa: F401
from database.connections import engine, init_db
from routes.consumer_routes import router as consumer_router


@asynccontextmanager
async def lifespan(_: FastAPI):
    await init_db()
    yield
    await engine.dispose()


app = FastAPI(
    title="AfyaLink Health & Emergency Dispatch API",
    version="1.0.0",
    lifespan=lifespan,
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(consumer_router)


@app.get("/health")
async def health_check() -> dict[str, str]:
    return {"status": "online", "service": "AfyaLink API"}
