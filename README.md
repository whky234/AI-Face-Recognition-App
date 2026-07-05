# FaceMatch Attendance System

Enterprise-grade AI-powered face matching attendance system with:

- **Backend (Python)** — Desktop app (PyQt5) + **REST API** (FastAPI): dlib, face_recognition, SQLite
- **Frontend (Flutter)** — Mobile client: BLoC, GoRouter, camera → HTTP to Python API

See **[Quick Start — Run Commands](#quick-start--run-commands)** for how to run each part.

## Features

- **User registration** with 20+ face samples, blur/lighting validation, auto crop, and secure embedding storage
- **Real-time attendance** with exact face matching, confidence thresholds, and stability checks
- **Anti-spoofing**: blink detection (EAR), head movement, smile signal, texture analysis
- **Admin dashboard** with live camera preview and daily statistics
- **Reports**: daily, weekly, monthly, CSV/Excel export
- **Security**: bcrypt password hashing, session login, environment-based configuration
- **Clean architecture**: controllers, services, repositories, models

## Project Structure

```
project/
├── app/                  # Python backend + PyQt5 desktop GUI + FastAPI
│   ├── api/              # REST API (FastAPI) for Flutter client
│   ├── controllers/
│   ├── services/
│   ├── repositories/
│   ├── models/
│   ├── database/
│   ├── gui/              # Desktop frontend (PyQt5)
│   ├── recognition/
│   ├── anti_spoofing/
│   ├── attendance/
│   ├── config/
│   └── utils/
├── mobile_app/           # Flutter mobile frontend
│   └── lib/
├── data/
├── logs/
├── tests/
├── main.py               # Python desktop app entry point
├── run_api.py            # Python REST API entry point
├── run.bat / run.ps1     # Quick run scripts (desktop)
├── run_api.bat           # Quick run script (API)
├── requirements.txt
└── .env
```

## Requirements

- Python 3.12 (recommended)
- Webcam
- **CMake** (required to build dlib)
- Visual Studio Build Tools (Windows) or build-essential (Linux)

## Installation

### 1. Clone and enter project

```bash
cd "AI Face Reconition"
```

### 2. Create virtual environment

**Windows (PowerShell):**

```powershell
py -3.12 -m venv venv312
.\venv312\Scripts\Activate.ps1
python -m pip install --upgrade pip
```

**Linux/macOS:**

```bash
python3.12 -m venv venv312
source venv312/bin/activate
pip install --upgrade pip
```

### 3. Install CMake

- **Windows:** Install [CMake](https://cmake.org/download/) and add to PATH
- **Linux:** `sudo apt install cmake build-essential`
- **macOS:** `brew install cmake`

### 4. Install dependencies

**Windows** (install dlib wheel or build):

```powershell
pip install cmake
pip install dlib
pip install -r requirements.txt
```

If `dlib` build fails on Windows, try a prebuilt wheel matching your Python version, or install Visual Studio **Desktop development with C++**.

**Linux:**

```bash
sudo apt install python3-dev libopenblas-dev liblapack-dev
pip install -r requirements.txt
```

### 5. Configure environment

```powershell
copy .env.example .env
```

Edit `.env` and change `SECRET_KEY`, `ADMIN_PASSWORD`, and thresholds as needed.

---

## Quick Start — Run Commands

### Backend (Python Desktop App)

The Python app is the **backend + desktop GUI** in one process: face recognition, SQLite database, attendance logic, and PyQt5 admin interface.

| Step | Command |
|------|---------|
| Go to project folder | `cd "c:\Users\hasna\Desktop\AI Face Reconition"` |
| Activate venv (PowerShell) | `.\venv312\Scripts\Activate.ps1` |
| Run app (PowerShell) | `.\run.ps1` |
| Run app (direct) | `.\venv312\Scripts\python.exe main.py` |
| Run app (CMD / double-click) | `run.bat` |

**PowerShell (recommended):**

```powershell
cd "c:\Users\hasna\Desktop\AI Face Reconition"
.\run.ps1
```

**Or step by step:**

```powershell
cd "c:\Users\hasna\Desktop\AI Face Reconition"
.\venv312\Scripts\Activate.ps1
python main.py
```

**Command Prompt:**

```cmd
cd /d "c:\Users\hasna\Desktop\AI Face Reconition"
run.bat
```

**First-time setup (once):**

```powershell
cd "c:\Users\hasna\Desktop\AI Face Reconition"
py -3.12 -m venv venv312
.\venv312\Scripts\Activate.ps1
pip install cmake dlib
pip install -r requirements.txt
copy .env.example .env
```

**Login:** Set `ADMIN_USERNAME` and `ADMIN_PASSWORD` in `.env` before the first run.

**Notes:**
- Do **not** use `call activate.bat` in PowerShell — use `Activate.ps1` or `run.ps1` instead.
- Always use the venv Python (`venv312\Scripts\python.exe`) so PyQt5 and dlib load correctly.
- Database: `data/attendance.db` · Logs: `logs/app.log`

---

### REST API (Python — Flutter backend)

The **FastAPI server** exposes the same dlib face matching, SQLite database, and attendance logic to the Flutter mobile app.

```
Flutter (UI + Camera)
    ↓ HTTP + JWT
Python FastAPI (run_api.py)
    ↓
UserService / AttendanceService / FaceEncoder / FaceMatcher
    ↓
SQLite (data/attendance.db)
```

| Step | Command |
|------|---------|
| Go to project folder | `cd "c:\Users\hasna\Desktop\AI Face Reconition"` |
| Activate venv | `.\venv312\Scripts\Activate.ps1` |
| Run API | `.\run_api.bat` |
| Run API (direct) | `.\venv312\Scripts\python.exe run_api.py` |
| Health check | http://localhost:8000/health |
| API docs | http://localhost:8000/docs |

**Endpoints (prefix `/api/v1`):**

| Method | Path | Purpose |
|--------|------|---------|
| POST | `/auth/login` | Admin login → JWT |
| POST | `/users/validate-sample` | Validate face sample during registration |
| POST | `/users/register` | Register user with face images |
| POST | `/attendance/process` | Match face + mark attendance |
| GET | `/dashboard/stats` | Dashboard counts |
| GET | `/reports?report_type=daily\|weekly\|monthly` | Attendance reports |

**Environment (`.env`):**

```
API_HOST=0.0.0.0
API_PORT=8000
```

Allow port **8000** through Windows Firewall when testing from a physical phone.

---

### Frontend (Flutter Mobile App)

The mobile app is a **Flutter client** for the Python REST API: camera capture on device, face matching and attendance on the server.

| Step | Command |
|------|---------|
| Start Python API first | `.\run_api.bat` (from project root) |
| Go to mobile folder | `cd mobile_app` |
| Install dependencies | `flutter pub get` |
| Run (Android emulator) | `flutter run` |
| Run (physical phone) | `flutter run --dart-define=API_BASE_URL=http://<PC_LAN_IP>:8000` |

**From project root:**

```bash
cd "c:\Users\hasna\Desktop\AI Face Reconition\mobile_app"
flutter pub get
flutter run
# Physical device — replace with your PC's LAN IP:
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000
```

**Login:** Set `ADMIN_USERNAME` and `ADMIN_PASSWORD` in `.env` before the first run.

**Notes:**
- **Start the Python API** before using the mobile app.
- Android emulator uses `http://10.0.2.2:8000` by default (host machine).
- Physical phone must use your PC's LAN IP, not `localhost`.
- Users registered via Flutter or the desktop app share the **same SQLite database**.
- ML Kit on the phone handles **liveness** (blink/head movement); dlib on the server handles **face matching**.

See [mobile_app/README.md](mobile_app/README.md) for full mobile setup.

---

## Face Matching Thresholds

| Mode   | Tolerance | Use case        |
|--------|-----------|-----------------|
| Strict | 0.40      | Maximum security |
| High   | 0.45      | Recommended     |
| Normal | 0.50      | Balanced        |

Set `FACE_MATCH_TOLERANCE` and `CONFIDENCE_THRESHOLD` in `.env`.

## Attendance Flow

1. User faces webcam (single face only)
2. System detects face and extracts encoding
3. Compares against all registered embeddings (average + best match)
4. Runs liveness: blink, head movement, texture variance
5. Requires stable match for `FACE_STABILITY_FRAMES` consecutive frames
6. Marks attendance once per day if confidence ≥ threshold

## Anti-Spoofing

- **Eye Aspect Ratio (EAR)** for blink detection
- **Nose landmark movement** for head motion
- **Laplacian texture variance** to reject flat photos/screens
- Configurable via `REQUIRE_BLINK`, `REQUIRE_HEAD_MOVEMENT`, `TEXTURE_VARIANCE_MIN`

## Database

SQLite database at `data/attendance.db` with tables: `users`, `face_encodings`, `attendance`, `admins`.

## Export Reports

Use **Reports** screen → Load report → Export CSV or Excel. Files are saved under `data/exports/`.

## Troubleshooting

| Issue | Solution |
|-------|----------|
| Camera not found | Set `CAMERA_INDEX=0` or `1` in `.env` |
| dlib install fails | Install CMake + C++ build tools |
| No face detected | Improve lighting, face the camera |
| Attendance not marking | Register user, blink, move head, check confidence threshold |
| Duplicate attendance | One check-in per user per day (by design) |

## License

MIT — for educational and internal enterprise use. Ensure compliance with local biometric/privacy laws before deployment.
