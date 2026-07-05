"""Main application window."""

from PyQt5.QtCore import Qt, pyqtSignal
from PyQt5.QtWidgets import QHBoxLayout, QMainWindow, QStackedWidget, QWidget

from app.config.settings import get_settings
from app.controllers.app_controller import AppController
from app.gui.screens.attendance_screen import AttendanceScreen
from app.gui.screens.dashboard_screen import DashboardScreen
from app.gui.screens.register_screen import RegisterScreen
from app.gui.screens.reports_screen import ReportsScreen
from app.gui.screens.settings_screen import SettingsScreen
from app.gui.styles.theme import DARK_THEME, LIGHT_THEME
from app.gui.widgets.sidebar import Sidebar


class MainWindow(QMainWindow):
    logged_out = pyqtSignal()

    def __init__(self, controller: AppController, username: str) -> None:
        super().__init__()
        settings = get_settings()
        self.setWindowTitle(f"{settings.app_name} - {username}")
        self.resize(1280, 800)
        self.controller = controller
        self._dark = True
        self.setStyleSheet(DARK_THEME)

        central = QWidget()
        self.setCentralWidget(central)
        layout = QHBoxLayout(central)
        layout.setContentsMargins(0, 0, 0, 0)
        layout.setSpacing(0)

        self.sidebar = Sidebar(settings.app_name)
        self.sidebar.navigate.connect(self._navigate)
        layout.addWidget(self.sidebar)

        self.stack = QStackedWidget()
        self.screens = {
            "dashboard": DashboardScreen(controller),
            "register": RegisterScreen(controller),
            "attendance": AttendanceScreen(controller),
            "reports": ReportsScreen(controller),
            "settings": SettingsScreen(on_theme_change=self._apply_theme),
        }
        for key, screen in self.screens.items():
            self.stack.addWidget(screen)
            screen.setProperty("nav_key", key)

        layout.addWidget(self.stack, 1)
        self._navigate("dashboard")

    def _navigate(self, key: str) -> None:
        if key == "logout":
            self.logged_out.emit()
            self.close()
            return
        index = list(self.screens.keys()).index(key)
        self.stack.setCurrentIndex(index)
        self.sidebar.set_active(key)

    def _apply_theme(self, dark: bool) -> None:
        self._dark = dark
        self.setStyleSheet(DARK_THEME if dark else LIGHT_THEME)
