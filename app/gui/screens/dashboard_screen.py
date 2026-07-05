"""Admin dashboard."""

from PyQt5.QtCore import QTimer
from PyQt5.QtWidgets import QGridLayout, QHBoxLayout, QLabel, QVBoxLayout, QWidget

from app.controllers.app_controller import AppController
from app.gui.widgets.camera_widget import CameraWidget
from app.gui.widgets.stat_card import StatCard


class DashboardScreen(QWidget):
    def __init__(self, controller: AppController) -> None:
        super().__init__()
        self.controller = controller
        layout = QVBoxLayout(self)

        header = QLabel("Dashboard")
        header.setObjectName("title")
        layout.addWidget(header)

        cards = QHBoxLayout()
        self.total_card = StatCard("Total Users", "0", "#4f8cff")
        self.present_card = StatCard("Present Today", "0", "#2ecc71")
        self.absent_card = StatCard("Absent Today", "0", "#e74c3c")
        self.attendance_card = StatCard("Attendance Today", "0", "#f39c12")
        for card in (self.total_card, self.present_card, self.absent_card, self.attendance_card):
            cards.addWidget(card)
        layout.addLayout(cards)

        preview_label = QLabel("Live Camera Preview")
        preview_label.setObjectName("subtitle")
        layout.addWidget(preview_label)
        self.camera = CameraWidget()
        layout.addWidget(self.camera)

        self._timer = QTimer(self)
        self._timer.timeout.connect(self.refresh_stats)
        self._timer.start(5000)

    def showEvent(self, event) -> None:
        super().showEvent(event)
        self.refresh_stats()
        if not self.camera._camera:
            self.camera.start()

    def hideEvent(self, event) -> None:
        super().hideEvent(event)
        self.camera.stop()

    def refresh_stats(self) -> None:
        with self.controller.session() as session:
            stats = self.controller.attendance_service(session).get_dashboard_stats()
        self.total_card.set_value(str(stats["total_users"]))
        self.present_card.set_value(str(stats["present_today"]))
        self.absent_card.set_value(str(stats["absent_today"]))
        self.attendance_card.set_value(str(stats["attendance_today"]))
