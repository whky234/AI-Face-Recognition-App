#!/usr/bin/env python3
"""FaceMatch Attendance System entry point."""

import sys
from pathlib import Path

# Ensure project root is on path
ROOT = Path(__file__).resolve().parent
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

# Windows: dlib must initialize before PyQt5 or DLL load fails
import dlib  # noqa: F401
import face_recognition  # noqa: F401

from app.gui.app import FaceMatchApp


def main() -> int:
    app = FaceMatchApp()
    return app.run()


if __name__ == "__main__":
    sys.exit(main())
