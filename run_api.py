#!/usr/bin/env python3
"""Run FaceMatch REST API server."""

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

import uvicorn

from app.config.settings import get_settings


def main() -> None:
    settings = get_settings()
    host = __import__("os").getenv("API_HOST", "0.0.0.0")
    port = int(__import__("os").getenv("API_PORT", "8000"))
    uvicorn.run(
        "app.api.main:app",
        host=host,
        port=port,
        reload=settings.debug,
    )


if __name__ == "__main__":
    main()
