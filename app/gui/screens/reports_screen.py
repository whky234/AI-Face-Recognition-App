"""Attendance reports and export."""

from datetime import date

from PyQt5.QtWidgets import (
    QComboBox,
    QFileDialog,
    QHBoxLayout,
    QLabel,
    QMessageBox,
    QPushButton,
    QTableWidget,
    QTableWidgetItem,
    QVBoxLayout,
    QWidget,
)

from app.controllers.app_controller import AppController


class ReportsScreen(QWidget):
    def __init__(self, controller: AppController) -> None:
        super().__init__()
        self.controller = controller
        self._rows: list[dict] = []

        layout = QVBoxLayout(self)
        title = QLabel("Attendance Reports")
        title.setObjectName("title")
        layout.addWidget(title)

        controls = QHBoxLayout()
        self.report_type = QComboBox()
        self.report_type.addItems(["Daily", "Weekly", "Monthly"])
        load_btn = QPushButton("Load Report")
        load_btn.clicked.connect(self._load_report)
        export_csv_btn = QPushButton("Export CSV")
        export_csv_btn.clicked.connect(lambda: self._export("csv"))
        export_xlsx_btn = QPushButton("Export Excel")
        export_xlsx_btn.clicked.connect(lambda: self._export("xlsx"))
        controls.addWidget(QLabel("Report:"))
        controls.addWidget(self.report_type)
        controls.addWidget(load_btn)
        controls.addWidget(export_csv_btn)
        controls.addWidget(export_xlsx_btn)
        controls.addStretch()
        layout.addLayout(controls)

        self.table = QTableWidget()
        layout.addWidget(self.table)

    def _load_report(self) -> None:
        report_type = self.report_type.currentText()
        with self.controller.session() as session:
            service = self.controller.report_service(session)
            if report_type == "Daily":
                self._rows = service.daily_report()
            elif report_type == "Weekly":
                self._rows = service.weekly_report()
            else:
                self._rows = service.monthly_report()
        self._populate_table(self._rows)

    def _populate_table(self, rows: list[dict]) -> None:
        if not rows:
            self.table.setRowCount(0)
            self.table.setColumnCount(0)
            return
        headers = list(rows[0].keys())
        self.table.setColumnCount(len(headers))
        self.table.setRowCount(len(rows))
        self.table.setHorizontalHeaderLabels(headers)
        for r, row in enumerate(rows):
            for c, key in enumerate(headers):
                self.table.setItem(r, c, QTableWidgetItem(str(row.get(key, ""))))

    def _export(self, fmt: str) -> None:
        if not self._rows:
            QMessageBox.warning(self, "Export", "Load a report first.")
            return
        today = date.today().isoformat()
        default_name = f"attendance_{today}.{fmt}"
        path, _ = QFileDialog.getSaveFileName(self, "Save Report", default_name)
        if not path:
            return
        from pathlib import Path as PathLib

        dest = PathLib(path)
        with self.controller.session() as session:
            service = self.controller.report_service(session)
            if fmt == "csv":
                exported = service.export_csv(self._rows, dest.name, dest=dest)
            else:
                exported = service.export_excel(self._rows, dest.name, dest=dest)
        QMessageBox.information(self, "Export", f"Saved to:\n{exported}")
