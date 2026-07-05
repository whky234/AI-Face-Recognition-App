"""Real-time attendance marking screen."""

from PyQt5.QtCore import Qt
from PyQt5.QtWidgets import QLabel, QMessageBox, QVBoxLayout, QWidget

from app.attendance.attendance_engine import AttendanceEngine
from app.controllers.app_controller import AppController
from app.gui.widgets.camera_widget import CameraWidget
from app.recognition.face_matcher import MatchResult


class AttendanceScreen(QWidget):
    def __init__(self, controller: AppController) -> None:
        super().__init__()
        self.controller = controller
        self.engine: AttendanceEngine | None = None
        self._known_faces: list = []

        layout = QVBoxLayout(self)
        title = QLabel("Face Attendance")
        title.setObjectName("title")
        layout.addWidget(title)

        hint = QLabel(
            "Look at the camera. Blink and move your head slightly. "
            "Attendance marks only on exact match + liveness + stability."
        )
        hint.setObjectName("subtitle")
        hint.setWordWrap(True)
        layout.addWidget(hint)

        self.camera = CameraWidget()
        self.camera.set_frame_callback(self._process_frame)
        layout.addWidget(self.camera)

        self.status = QLabel("Ready")
        layout.addWidget(self.status)

    def _load_known_faces(self) -> None:
        with self.controller.session() as session:
            self._known_faces = self.controller.user_service(session).get_known_faces_cache()

    def showEvent(self, event) -> None:
        super().showEvent(event)
        from app.config.settings import reload_settings

        reload_settings()
        self._load_known_faces()
        if not self._known_faces:
            QMessageBox.warning(self, "No Users", "Register users before marking attendance.")
        with self.controller.session() as session:
            att_service = self.controller.attendance_service(session)
            self.engine = AttendanceEngine(
                att_service,
                self._known_faces,
                on_attendance_marked=self._on_marked,
            )
        self.camera.start()

    def hideEvent(self, event) -> None:
        super().hideEvent(event)
        self.camera.stop()
        self.engine = None

    def _process_frame(self, frame, fps):
        if self.engine:
            result = self.engine.process_frame(frame, fps)
            self.status.setText(result.status_message)
            return result.annotated_frame
        return frame

    def _on_marked(self, match: MatchResult) -> None:
        QMessageBox.information(
            self,
            "Attendance Marked",
            f"{match.name}\nConfidence: {match.confidence * 100:.1f}%",
        )
