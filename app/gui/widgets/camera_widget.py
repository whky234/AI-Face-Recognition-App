"""Webcam preview widget."""

from __future__ import annotations

import cv2
import numpy as np
from numpy.typing import NDArray
from PyQt5.QtCore import Qt, QTimer
from PyQt5.QtGui import QImage, QPixmap
from PyQt5.QtWidgets import QLabel, QVBoxLayout, QWidget

from app.recognition.camera import CameraStream
from app.utils.exceptions import CameraError


class CameraWidget(QWidget):
    """Displays live camera feed."""

    def __init__(self, parent: QWidget | None = None) -> None:
        super().__init__(parent)
        self._label = QLabel("Camera starting...")
        self._label.setAlignment(Qt.AlignCenter)
        self._label.setMinimumSize(640, 480)
        self._label.setStyleSheet("background-color: #0d0f12; border-radius: 8px;")
        layout = QVBoxLayout(self)
        layout.setContentsMargins(0, 0, 0, 0)
        layout.addWidget(self._label)
        self._camera: CameraStream | None = None
        self._timer = QTimer(self)
        self._timer.timeout.connect(self._update_frame)
        self._frame_callback = None
        self._fps = 0.0

    def set_frame_callback(self, callback) -> None:
        self._frame_callback = callback

    def start(self) -> None:
        try:
            self._camera = CameraStream()
            self._camera.start()
            self._timer.start(33)
        except CameraError as exc:
            self._label.setText(str(exc.message))

    def stop(self) -> None:
        self._timer.stop()
        if self._camera:
            self._camera.stop()
            self._camera = None

    def _update_frame(self) -> None:
        if not self._camera:
            return
        frame = self._camera.read()
        if frame is None:
            return
        self._fps = self._camera.fps
        display = frame
        if self._frame_callback:
            processed = self._frame_callback(frame, self._fps)
            if processed is not None:
                display = processed
        self._show_frame(display)

    def _show_frame(self, frame: NDArray[np.uint8]) -> None:
        rgb = cv2.cvtColor(frame, cv2.COLOR_BGR2RGB)
        h, w, ch = rgb.shape
        bytes_per_line = ch * w
        image = QImage(rgb.data, w, h, bytes_per_line, QImage.Format_RGB888)
        pixmap = QPixmap.fromImage(image).scaled(
            self._label.width(),
            self._label.height(),
            Qt.KeepAspectRatio,
            Qt.SmoothTransformation,
        )
        self._label.setPixmap(pixmap)

    def closeEvent(self, event) -> None:
        self.stop()
        super().closeEvent(event)
