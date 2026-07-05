"""Splash screen."""

from PyQt5.QtCore import Qt, QTimer, pyqtSignal
from PyQt5.QtWidgets import QLabel, QProgressBar, QVBoxLayout, QWidget

from app.config.settings import get_settings


class SplashScreen(QWidget):
    finished = pyqtSignal()

    def __init__(self) -> None:
        super().__init__()
        settings = get_settings()
        layout = QVBoxLayout(self)
        layout.setAlignment(Qt.AlignCenter)

        title = QLabel(settings.app_name)
        title.setObjectName("title")
        title.setAlignment(Qt.AlignCenter)
        subtitle = QLabel("AI-Powered Face Matching Attendance")
        subtitle.setObjectName("subtitle")
        subtitle.setAlignment(Qt.AlignCenter)

        self.progress = QProgressBar()
        self.progress.setRange(0, 0)
        self.progress.setFixedWidth(300)

        layout.addWidget(title)
        layout.addWidget(subtitle)
        layout.addSpacing(24)
        layout.addWidget(self.progress, alignment=Qt.AlignCenter)

        QTimer.singleShot(2500, self.finished.emit)
