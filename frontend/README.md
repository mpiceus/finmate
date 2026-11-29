# finmate_app

Flutter Android client for FinMate.

## Run

```powershell
flutter pub get
flutter run -d emulator-5554 --dart-define=API_BASE_URL=https://finmate-backend-sv9v.onrender.com/api/v1
```

The default URL is the deployed API above, but every environment can override it
with `--dart-define=API_BASE_URL=...`. Authentication tokens are stored with
`flutter_secure_storage`; Google Sign-In is intentionally not enabled yet.

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
