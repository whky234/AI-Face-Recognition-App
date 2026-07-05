"""Admin login screen."""

from PyQt5.QtCore import Qt, pyqtSignal
from PyQt5.QtWidgets import QFormLayout, QLabel, QLineEdit, QMessageBox, QPushButton, QVBoxLayout, QWidget

from app.config.settings import get_settings
from app.controllers.app_controller import AppController
from app.utils.exceptions import AuthenticationError


class LoginScreen(QWidget):
    login_success = pyqtSignal(str)

    def __init__(self, controller: AppController) -> None:
        super().__init__()
        self.controller = controller
        settings = get_settings()
        layout = QVBoxLayout(self)
        layout.setAlignment(Qt.AlignCenter)

        title = QLabel("Admin Login")
        title.setObjectName("title")
        title.setAlignment(Qt.AlignCenter)
        layout.addWidget(title)

        form_widget = QWidget()
        form_widget.setMaximumWidth(400)
        form = QFormLayout(form_widget)
        self.username_input = QLineEdit()
        self.username_input.setPlaceholderText("Username")
        self.username_input.setText(settings.admin_username)
        self.password_input = QLineEdit()
        self.password_input.setPlaceholderText("Password")
        self.password_input.setEchoMode(QLineEdit.Password)
        form.addRow("Username", self.username_input)
        form.addRow("Password", self.password_input)
        layout.addWidget(form_widget, alignment=Qt.AlignCenter)

        login_btn = QPushButton("Login")
        login_btn.setFixedWidth(200)
        login_btn.clicked.connect(self._login)
        layout.addWidget(login_btn, alignment=Qt.AlignCenter)

    def _login(self) -> None:
        username = self.username_input.text().strip()
        password = self.password_input.text()
        try:
            with self.controller.session() as session:
                admin = self.controller.auth_service(session).login(username, password)
            self.login_success.emit(admin.username)
        except AuthenticationError as exc:
            QMessageBox.warning(self, "Login Failed", exc.message)
