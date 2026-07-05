"""Application settings screen."""

import os

from PyQt5.QtWidgets import (
    QCheckBox,
    QDoubleSpinBox,
    QFormLayout,
    QLabel,
    QMessageBox,
    QPushButton,
    QSpinBox,
    QVBoxLayout,
    QWidget,
)

from app.config.settings import get_settings, reload_settings


class SettingsScreen(QWidget):
    def __init__(self, on_theme_change=None) -> None:
        super().__init__()
        self.on_theme_change = on_theme_change
        self.settings = get_settings()
        layout = QVBoxLayout(self)
        title = QLabel("Settings")
        title.setObjectName("title")
        layout.addWidget(title)

        form = QFormLayout()
        self.tolerance = QDoubleSpinBox()
        self.tolerance.setRange(0.30, 0.60)
        self.tolerance.setSingleStep(0.01)
        self.tolerance.setValue(self.settings.face_match_tolerance)

        self.confidence = QDoubleSpinBox()
        self.confidence.setRange(0.50, 1.00)
        self.confidence.setSingleStep(0.01)
        self.confidence.setValue(self.settings.confidence_threshold)

        self.min_samples = QSpinBox()
        self.min_samples.setRange(10, 50)
        self.min_samples.setValue(self.settings.min_face_samples)

        self.strict_mode = QCheckBox("Strict match mode (0.40 tolerance)")
        self.strict_mode.setChecked(self.settings.face_strict_mode)

        self.require_blink = QCheckBox("Require blink for liveness")
        self.require_blink.setChecked(self.settings.require_blink)

        self.dark_theme = QCheckBox("Dark theme")
        self.dark_theme.setChecked(True)

        form.addRow("Match tolerance", self.tolerance)
        form.addRow("Confidence threshold", self.confidence)
        form.addRow("Min face samples", self.min_samples)
        form.addRow("", self.strict_mode)
        form.addRow("", self.require_blink)
        form.addRow("", self.dark_theme)
        layout.addLayout(form)

        save_btn = QPushButton("Save Settings")
        save_btn.clicked.connect(self._save)
        layout.addWidget(save_btn)
        layout.addStretch()

        info = QLabel(
            "Threshold guide: 0.40 strict | 0.45 high accuracy | 0.50 normal\n"
            "Restart app after changing .env for full effect."
        )
        info.setObjectName("subtitle")
        info.setWordWrap(True)
        layout.addWidget(info)

    def _save(self) -> None:
        os.environ["FACE_MATCH_TOLERANCE"] = str(self.tolerance.value())
        os.environ["CONFIDENCE_THRESHOLD"] = str(self.confidence.value())
        os.environ["MIN_FACE_SAMPLES"] = str(self.min_samples.value())
        os.environ["FACE_STRICT_MODE"] = "true" if self.strict_mode.isChecked() else "false"
        os.environ["REQUIRE_BLINK"] = "true" if self.require_blink.isChecked() else "false"
        reload_settings()
        if self.on_theme_change:
            self.on_theme_change(self.dark_theme.isChecked())
        QMessageBox.information(self, "Settings", "Settings updated for this session.")
