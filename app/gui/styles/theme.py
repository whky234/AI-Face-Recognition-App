"""Application theme stylesheets."""

DARK_THEME = """
QMainWindow, QWidget {
    background-color: #1a1d23;
    color: #e8eaed;
    font-family: 'Segoe UI', Arial, sans-serif;
    font-size: 13px;
}
QLineEdit, QComboBox, QSpinBox, QDoubleSpinBox, QDateEdit {
    background-color: #2d323b;
    border: 1px solid #3d4450;
    border-radius: 6px;
    padding: 8px;
    color: #e8eaed;
}
QPushButton {
    background-color: #4f8cff;
    color: white;
    border: none;
    border-radius: 6px;
    padding: 10px 18px;
    font-weight: 600;
}
QPushButton:hover { background-color: #3d7aef; }
QPushButton:pressed { background-color: #2d6adf; }
QPushButton#secondary {
    background-color: #3d4450;
}
QPushButton#danger {
    background-color: #e74c3c;
}
QTableWidget {
    background-color: #242830;
    gridline-color: #3d4450;
    border-radius: 8px;
}
QHeaderView::section {
    background-color: #2d323b;
    padding: 8px;
    border: none;
}
QLabel#title {
    font-size: 22px;
    font-weight: bold;
    color: #4f8cff;
}
QLabel#subtitle {
    color: #9aa0a6;
}
QFrame#sidebar {
    background-color: #14171c;
    border-right: 1px solid #2d323b;
}
QFrame#card {
    background-color: #242830;
    border-radius: 12px;
    border: 1px solid #2d323b;
}
QProgressBar {
    border: none;
    border-radius: 4px;
    background-color: #2d323b;
    text-align: center;
}
QProgressBar::chunk {
    background-color: #4f8cff;
    border-radius: 4px;
}
"""

LIGHT_THEME = """
QMainWindow, QWidget {
    background-color: #f5f7fa;
    color: #1a1d23;
    font-family: 'Segoe UI', Arial, sans-serif;
    font-size: 13px;
}
QLineEdit, QComboBox, QSpinBox, QDoubleSpinBox, QDateEdit {
    background-color: white;
    border: 1px solid #d0d5dd;
    border-radius: 6px;
    padding: 8px;
}
QPushButton {
    background-color: #4f8cff;
    color: white;
    border: none;
    border-radius: 6px;
    padding: 10px 18px;
    font-weight: 600;
}
QPushButton:hover { background-color: #3d7aef; }
QFrame#sidebar {
    background-color: #ffffff;
    border-right: 1px solid #e0e4ea;
}
QFrame#card {
    background-color: white;
    border-radius: 12px;
    border: 1px solid #e0e4ea;
}
"""
