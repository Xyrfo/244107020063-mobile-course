# week14_beta_demo

Kandidat beta Week 14: salinan demo Week 13 (`flutter_ci_demo`) yang ditambah
Firebase Crashlytics dan Firebase Analytics. Folder Week 13 tidak diubah.

- Versi aplikasi: `1.3.0+17` (sebelumnya `1.2.0+16`).
- Application ID Android: `com.example.flutter_ci_demo`.
- Firebase project: `week14-244107020063-4f7ff`.
- Firebase Android app ID: `1:156529679032:android:46c4280c23bc047ba1f24d`.
- Event Analytics: `beta_feedback_sent` dengan parameter `screen_name=home`.
- Error uji Crashlytics: `StateError('Uji error non-fatal Week 14')` dengan reason
  `beta_telemetry_test` (non-fatal, hanya untuk build/perangkat uji).

Kode telemetry ada di `lib/telemetry.dart`; inisialisasi Firebase dan handler error global
ada di `lib/main.dart`. `android/app/google-services.json` dan `lib/firebase_options.dart`
adalah konfigurasi klien Firebase, bukan rahasia.

## Perintah lokal

```bash
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos
flutter test
flutter build apk --release
flutter build appbundle --release
```

Tiga widget test ada di `test/widget_test.dart`; Firebase diganti fake telemetry sehingga
test tidak membutuhkan jaringan atau project Firebase. Signing release masih memakai debug
key dari template (keterbatasan yang dicatat di laporan Week 14).
