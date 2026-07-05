"""Application bootstrap and window flow."""

import sys

from PyQt5.QtWidgets import QApplication, QMainWindow, QStackedWidget

from app.config.settings import ensure_directories, get_settings
from app.controllers.app_controller import AppController
from app.gui.main_window import MainWindow
from app.gui.screens.login_screen import LoginScreen
from app.gui.screens.splash_screen import SplashScreen
from app.gui.styles.theme import DARK_THEME
from app.utils.logger import setup_logging


class FaceMatchApp:
    def __init__(self) -> None:
        setup_logging()
        ensure_directories()
        self.settings = get_settings()
        self.controller = AppController()
        self.qt_app = QApplication(sys.argv)
        self.qt_app.setApplicationName(self.settings.app_name)
        self.qt_app.setStyle("Fusion")

        self.root = QMainWindow()
        self.root.setWindowTitle(self.settings.app_name)
        self.root.resize(1280, 800)
        self.root.setStyleSheet(DARK_THEME)

        self.stack = QStackedWidget()
        self.root.setCentralWidget(self.stack)

        self.splash = SplashScreen()
        self.login = LoginScreen(self.controller)
        self.main: MainWindow | None = None

        self.stack.addWidget(self.splash)
        self.stack.addWidget(self.login)

        self.splash.finished.connect(self._show_login)
        self.login.login_success.connect(self._show_main)

    def _show_login(self) -> None:
        self.stack.setCurrentWidget(self.login)

    def _show_main(self, username: str) -> None:
        self.main = MainWindow(self.controller, username)
        self.main.logged_out.connect(self._on_logout)
        self.main.show()
        self.root.hide()

    def _on_logout(self) -> None:
        self.main = None
        self.login.password_input.clear()
        self.root.show()
        self.stack.setCurrentWidget(self.login)

    def run(self) -> int:
        self.root.show()
        return self.qt_app.exec_()
