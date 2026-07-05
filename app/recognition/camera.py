"""Threaded webcam capture for real-time processing."""

from __future__ import annotations

import logging
import threading
import time
from typing import Callable

import cv2
import numpy as np
from numpy.typing import NDArray

from app.config.settings import get_settings
from app.utils.exceptions import CameraError

logger = logging.getLogger(__name__)


class CameraStream:
    """Background thread captures frames from webcam."""

    def __init__(self, camera_index: int | None = None) -> None:
        settings = get_settings()
        self.camera_index = camera_index if camera_index is not None else settings.camera_index
        self._capture: cv2.VideoCapture | None = None
        self._frame: NDArray[np.uint8] | None = None
        self._lock = threading.Lock()
        self._running = False
        self._thread: threading.Thread | None = None
        self.fps: float = 0.0

    def start(self) -> None:
        self._capture = cv2.VideoCapture(self.camera_index)
        if not self._capture.isOpened():
            raise CameraError(f"Cannot open camera index {self.camera_index}")
        self._capture.set(cv2.CAP_PROP_FRAME_WIDTH, 640)
        self._capture.set(cv2.CAP_PROP_FRAME_HEIGHT, 480)
        self._running = True
        self._thread = threading.Thread(target=self._update, daemon=True)
        self._thread.start()
        logger.info("Camera stream started on index %s", self.camera_index)

    def _update(self) -> None:
        frame_count = 0
        start = time.time()
        while self._running and self._capture is not None:
            ret, frame = self._capture.read()
            if ret:
                with self._lock:
                    self._frame = frame
                frame_count += 1
                elapsed = time.time() - start
                if elapsed >= 1.0:
                    self.fps = frame_count / elapsed
                    frame_count = 0
                    start = time.time()
            else:
                time.sleep(0.01)

    def read(self) -> NDArray[np.uint8] | None:
        with self._lock:
            return None if self._frame is None else self._frame.copy()

    def stop(self) -> None:
        self._running = False
        if self._thread is not None:
            self._thread.join(timeout=2.0)
        if self._capture is not None:
            self._capture.release()
            self._capture = None
        logger.info("Camera stream stopped")

    def __enter__(self) -> CameraStream:
        self.start()
        return self

    def __exit__(self, *args: object) -> None:
        self.stop()
