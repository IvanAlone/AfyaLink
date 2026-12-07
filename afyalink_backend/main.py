from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from starlette.requests import Request
from starlette.responses import Response

# Import the models before startup so SQLAlchemy registers their metadata.
from database import modals  # noqa: F401
from database.connections import engine, init_db
from logging_config import configure_backend_logging
from routes.consumer_routes import router as consumer_router

logger = configure_backend_logging()


@asynccontextmanager
async def lifespan(_: FastAPI):
    logger.info("Starting AfyaLink API and initializing the database.")
    try:
        await init_db()
        logger.info("Database initialization completed.")
        yield
    except Exception:
        logger.exception("AfyaLink API startup or runtime failed.")
        raise
    finally:
        await engine.dispose()
        logger.info("AfyaLink API shut down.")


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


@app.middleware("http")
async def log_api_requests(request: Request, call_next) -> Response:
    from time import perf_counter

    started_at = perf_counter()
    try:
        response = await call_next(request)
    except Exception:
        logger.exception(
            "Unhandled request error method=%s path=%s",
            request.method,
            request.url.path,
        )
        raise

    duration_ms = (perf_counter() - started_at) * 1000
    logger.info(
        "HTTP method=%s path=%s status=%s duration_ms=%.1f",
        request.method,
        request.url.path,
        response.status_code,
        duration_ms,
    )
    return response


@app.get("/health")
async def health_check() -> dict[str, str]:
    return {"status": "online", "service": "AfyaLink API"}
