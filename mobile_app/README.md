# FaceMatch Attendance — Flutter Mobile App

Cross-platform mobile client for the **Python REST API** with **Clean Architecture**, **BLoC**, and **GoRouter**.

## Architecture

```
Flutter (UI + Camera)
    ↓ HTTP + JWT (Dio)
Python FastAPI (../run_api.py)
    ↓ dlib / face_recognition
SQLite (../data/attendance.db)
```

```
lib/
├── core/           # Theme, router, API config, services, utils
├── data/           # ApiClient, API repository implementations
├── domain/         # Entities, repository contracts
├── presentation/   # BLoC, pages, widgets
├── injection.dart  # GetIt dependency injection
├── app.dart
└── main.dart
```

## Features

- Splash screen with animated branding
- Admin login via Python API (JWT)
- Dashboard stats from server
- User registration — camera captures sent to Python for dlib encoding
- Real-time attendance — ML Kit liveness on device, face matching on server
- Reports (daily / weekly / monthly) + CSV export
- Settings screen

## Tech Stack

| Layer | Package |
|-------|---------|
| State | `flutter_bloc` |
| Routing | `go_router` |
| HTTP | `dio` |
| DI | `get_it` |
| Liveness | `google_mlkit_face_detection` |
| Camera | `camera` |

## Run

### 1. Start the Python API (required)

From the project root:

```powershell
cd "c:\Users\hasna\Desktop\AI Face Reconition"
.\run_api.bat
```

Verify: http://localhost:8000/health

### 2. Run Flutter

```bash
cd mobile_app
flutter pub get
flutter run
```

### API base URL

| Target | URL |
|--------|-----|
| Android emulator | `http://10.0.2.2:8000` (default) |
| Physical phone | `http://<PC_LAN_IP>:8000` |

Override at run time:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000
```

### Android

- `INTERNET` permission and cleartext HTTP enabled in `AndroidManifest.xml`
- Use a physical device for best camera performance
- Allow port 8000 through Windows Firewall when using a phone on the same Wi‑Fi

### iOS

- Camera usage description in `Info.plist`
- For local HTTP, configure App Transport Security if needed

## Login

Use the `ADMIN_USERNAME` and `ADMIN_PASSWORD` configured in the Python backend `.env` file.

## Notes

- Face **matching** uses dlib on the Python server — same embeddings as the desktop app
- ML Kit on the phone is used for **liveness** (blink, head movement) only
- Register users from Flutter or desktop — they share `data/attendance.db`
