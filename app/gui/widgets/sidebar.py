"""Navigation sidebar."""

from __future__ import annotations

from PyQt5.QtCore import pyqtSignal
from PyQt5.QtWidgets import QFrame, QLabel, QPushButton, QVBoxLayout


class Sidebar(QFrame):
    navigate = pyqtSignal(str)

    NAV_ITEMS = [
        ("dashboard", "Dashboard"),
        ("register", "Register User"),
        ("attendance", "Attendance"),
        ("reports", "Reports"),
        ("settings", "Settings"),
    ]

    def __init__(self, app_name: str) -> None:
        super().__init__()
        self.setObjectName("sidebar")
        self.setFixedWidth(220)
        layout = QVBoxLayout(self)
        layout.setContentsMargins(16, 24, 16, 24)
        layout.setSpacing(8)

        title = QLabel(app_name)
        title.setObjectName("title")
        title.setWordWrap(True)
        layout.addWidget(title)
        layout.addSpacing(24)

        self._buttons: dict[str, QPushButton] = {}
        for key, label in self.NAV_ITEMS:
            btn = QPushButton(label)
            btn.setObjectName("secondary")
            btn.setCursor(btn.cursor())
            btn.clicked.connect(lambda checked=False, k=key: self.navigate.emit(k))
            layout.addWidget(btn)
            self._buttons[key] = btn

        layout.addStretch()
        logout_btn = QPushButton("Logout")
        logout_btn.setObjectName("danger")
        logout_btn.clicked.connect(lambda: self.navigate.emit("logout"))
        layout.addWidget(logout_btn)

    def set_active(self, key: str) -> None:
        for k, btn in self._buttons.items():
            if k == key:
                btn.setStyleSheet("background-color: #4f8cff; color: white;")
            else:
                btn.setStyleSheet("")
