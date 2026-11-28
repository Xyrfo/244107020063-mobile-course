# flutter_ci_demo

Project Flutter minimal untuk membuktikan workflow CI/CD Week 13.

Versi aplikasi: `1.2.0+16`. Tidak ada API key, token, atau material signing di project ini.

## Perintah lokal

```bash
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos
flutter test --coverage
flutter build apk --release
flutter build appbundle --release
```

Satu widget test ada di `test/widget_test.dart`. Workflow aktif berada di root repository:
`.github/workflows/flutter-ci.yml`.
