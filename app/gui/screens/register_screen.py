"""User registration with face capture."""

from __future__ import annotations

from PyQt5.QtCore import QTimer
from PyQt5.QtWidgets import (
    QFormLayout,
    QHBoxLayout,
    QLabel,
    QLineEdit,
    QMessageBox,
    QProgressBar,
    QPushButton,
    QVBoxLayout,
    QWidget,
)

from app.config.settings import get_settings
from app.controllers.app_controller import AppController
from app.recognition.face_encoder import FaceEncoder
from app.gui.widgets.camera_widget import CameraWidget
from app.utils.exceptions import AppError, DuplicateUserError, FaceDetectionError


class RegisterScreen(QWidget):
    def __init__(self, controller: AppController) -> None:
        super().__init__()
        self.controller = controller
        self.settings = get_settings()
        self.encoder = FaceEncoder()
        self.samples: list = []
        self.encodings: list = []
        self._capturing = False

        layout = QHBoxLayout(self)
        left = QVBoxLayout()
        right = QVBoxLayout()

        title = QLabel("Register User")
        title.setObjectName("title")
        left.addWidget(title)

        form = QFormLayout()
        self.employee_id = QLineEdit()
        self.name = QLineEdit()
        self.department = QLineEdit()
        self.email = QLineEdit()
        self.phone = QLineEdit()
        form.addRow("Employee ID *", self.employee_id)
        form.addRow("Full Name *", self.name)
        form.addRow("Department", self.department)
        form.addRow("Email", self.email)
        form.addRow("Phone", self.phone)
        left.addLayout(form)

        self.progress = QProgressBar()
        self.progress.setMaximum(self.settings.min_face_samples)
        self.progress.setValue(0)
        self.progress_label = QLabel(f"0 / {self.settings.min_face_samples} samples")
        left.addWidget(self.progress)
        left.addWidget(self.progress_label)

        btn_row = QHBoxLayout()
        self.capture_btn = QPushButton("Start Capture")
        self.capture_btn.clicked.connect(self._toggle_capture)
        self.register_btn = QPushButton("Register User")
        self.register_btn.clicked.connect(self._register)
        self.reset_btn = QPushButton("Reset")
        self.reset_btn.setObjectName("secondary")
        self.reset_btn.clicked.connect(self._reset)
        btn_row.addWidget(self.capture_btn)
        btn_row.addWidget(self.register_btn)
        btn_row.addWidget(self.reset_btn)
        left.addLayout(btn_row)
        left.addStretch()

        self.camera = CameraWidget()
        self.status_label = QLabel("Position face in frame. Capture multiple angles.")
        self.status_label.setWordWrap(True)
        right.addWidget(self.camera)
        right.addWidget(self.status_label)

        layout.addLayout(left, 1)
        layout.addLayout(right, 2)

        self._capture_timer = QTimer(self)
        self._capture_timer.timeout.connect(self._auto_capture)

    def showEvent(self, event) -> None:
        super().showEvent(event)
        self.camera.start()

    def hideEvent(self, event) -> None:
        super().hideEvent(event)
        self._capturing = False
        self._capture_timer.stop()
        self.camera.stop()

    def _toggle_capture(self) -> None:
        self._capturing = not self._capturing
        if self._capturing:
            self.capture_btn.setText("Stop Capture")
            self._capture_timer.start(1000)
        else:
            self.capture_btn.setText("Start Capture")
            self._capture_timer.stop()

    def _auto_capture(self) -> None:
        if not self.camera._camera:
            return
        frame = self.camera._camera.read()
        if frame is None:
            return
        if len(self.samples) >= self.settings.min_face_samples:
            self._capturing = False
            self._capture_timer.stop()
            self.capture_btn.setText("Capture Complete")
            self.status_label.setText("Minimum samples captured. Click Register User.")
            return
        try:
            encoding, cropped, _ = self.encoder.extract_valid_encoding(frame)
            self.samples.append(cropped)
            self.encodings.append(encoding)
            count = len(self.samples)
            self.progress.setValue(count)
            self.progress_label.setText(f"{count} / {self.settings.min_face_samples} samples")
            self.status_label.setText(f"Captured sample {count}. Move head slightly for next angle.")
        except FaceDetectionError as exc:
            self.status_label.setText(exc.message)

    def _reset(self) -> None:
        self.samples.clear()
        self.encodings.clear()
        self.progress.setValue(0)
        self.progress_label.setText(f"0 / {self.settings.min_face_samples} samples")
        self.status_label.setText("Reset. Ready for new capture.")

    def _register(self) -> None:
        try:
            with self.controller.session() as session:
                user = self.controller.user_service(session).register_user(
                    employee_id=self.employee_id.text(),
                    name=self.name.text(),
                    department=self.department.text(),
                    email=self.email.text(),
                    phone=self.phone.text(),
                    face_samples=self.samples,
                    encodings=self.encodings,
                )
            QMessageBox.information(self, "Success", f"Registered {user.name} successfully.")
            self._reset()
            self.employee_id.clear()
            self.name.clear()
            self.department.clear()
            self.email.clear()
            self.phone.clear()
        except (DuplicateUserError, FaceDetectionError, AppError, ValueError) as exc:
            QMessageBox.warning(self, "Registration Failed", str(exc))
