import logging
import os
from logging.handlers import RotatingFileHandler
from pathlib import Path


LOG_FILE = Path(__file__).resolve().parent / ".logs"


def configure_backend_logging() -> logging.Logger:
    """Log backend events to a rotating local file and to the console."""
    log_level = os.getenv("LOG_LEVEL", "INFO").upper()
    formatter = logging.Formatter(
        "%(asctime)s %(levelname)s %(name)s %(message)s",
        datefmt="%Y-%m-%d %H:%M:%S",
    )

    root_logger = logging.getLogger()
    root_logger.setLevel(log_level)

    # Avoid adding duplicate handlers if the ASGI server reloads this module.
    file_handler = next(
        (
            handler
            for handler in root_logger.handlers
            if isinstance(handler, RotatingFileHandler)
            and Path(handler.baseFilename) == LOG_FILE
        ),
        None,
    )
    if file_handler is None:
        file_handler = RotatingFileHandler(
            LOG_FILE,
            maxBytes=5 * 1024 * 1024,
            backupCount=4,
            encoding="utf-8",
        )
        file_handler.setFormatter(formatter)
        root_logger.addHandler(file_handler)

    if not any(getattr(handler, "_afyalink_console", False) for handler in root_logger.handlers):
        console_handler = logging.StreamHandler()
        console_handler.setFormatter(formatter)
        console_handler._afyalink_console = True  # type: ignore[attr-defined]
        root_logger.addHandler(console_handler)

    # Uvicorn configures this logger separately from Python's root logger.
    server_logger = logging.getLogger("uvicorn.error")
    server_logger.setLevel(log_level)
    if not any(
        isinstance(handler, RotatingFileHandler)
        and Path(handler.baseFilename) == LOG_FILE
        for handler in server_logger.handlers
    ):
        server_logger.addHandler(file_handler)
    server_logger.propagate = False

    # Requests are logged by our middleware without query strings or bodies.
    logging.getLogger("uvicorn.access").disabled = True

    return logging.getLogger("afyalink")
