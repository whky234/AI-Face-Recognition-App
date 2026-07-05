"""Dashboard statistic card."""

from PyQt5.QtWidgets import QFrame, QLabel, QVBoxLayout


class StatCard(QFrame):
    def __init__(self, title: str, value: str = "0", color: str = "#4f8cff") -> None:
        super().__init__()
        self.setObjectName("card")
        layout = QVBoxLayout(self)
        self._value_label = QLabel(value)
        self._value_label.setStyleSheet(f"font-size: 28px; font-weight: bold; color: {color};")
        title_label = QLabel(title)
        title_label.setObjectName("subtitle")
        layout.addWidget(self._value_label)
        layout.addWidget(title_label)

    def set_value(self, value: str) -> None:
        self._value_label.setText(value)
