# week15_secure_demo

Demo secure mobile development Week 15: salinan `week14_beta_demo` yang di-hardening
dengan secure token storage, redaksi log/error, konfigurasi Android yang diperketat,
release signing lokal, dan build ter-obfuscate. Folder Week 1–14 tidak diubah.

- Versi aplikasi: `1.4.0+18` (sebelumnya `1.3.0+17`).
- Package: `week15_secure_demo`; application ID Android: `com.example.flutter_ci_demo`.
- Firebase project: `week14-244107020063-4f7ff` (Analytics + Crashlytics).
- `android/app/google-services.json` dan `lib/firebase_options.dart` adalah konfigurasi klien
  Firebase, bukan rahasia.
- `android/key.properties` dan keystore sengaja tidak masuk repo (di-ignore). Jangan pernah
  menulis password/token/keystore ke source, laporan, screenshot, atau percakapan AI.

## Fitur keamanan

| Area | Implementasi |
|---|---|
| Penyimpanan token | `flutter_secure_storage: ^11.2.0` lewat `TokenStore` / `SecureTokenStore` (`lib/token_store.dart`) |
| Sesi demo | Token acak dibuat saat runtime (`Random.secure()` + `base64Url`), disimpan saat *Masuk sesi demo*, dihapus saat logout, tidak ditampilkan di UI/log |
| Redaksi telemetry | `SanitizingTelemetry`, `redactSensitive`, `SanitizedTelemetryError` di `lib/telemetry.dart` (bearer, JWT, key-value token/password/secret/api_key, email) |
| Handler crash global | `FlutterError.onError` dan `PlatformDispatcher.instance.onError` menyaring error sebelum dikirim ke Crashlytics |
| Backup | `allowBackup=false`, `fullBackupContent=false`, `res/xml/data_extraction_rules.xml` |
| Jaringan | `usesCleartextTraffic=false`, `res/xml/network_security_config.xml` hanya system CA |
| Signing | Release memakai `android/key.properties` bila ada; tanpa itu `signingConfig=null` (tidak memakai debug key) |
| Rilis biner | Build `--obfuscate --split-debug-info=build/symbols`; folder `build/` di-ignore |

## Struktur penting

```
lib/
├── main.dart          # inisialisasi Firebase, UI demo, alur sesi
├── telemetry.dart     # BetaTelemetry, SanitizingTelemetry, redaksi, crash handler
├── token_store.dart   # TokenStore + SecureTokenStore
└── firebase_options.dart
test/
├── support/fakes.dart          # FakeTelemetry, FakeTokenStore, FailingTokenStore
├── token_store_test.dart       # 4 test
├── telemetry_redaction_test.dart # 4 test
└── widget_test.dart            # 6 test
android/app/src/main/
├── AndroidManifest.xml
└── res/xml/
    ├── data_extraction_rules.xml
    └── network_security_config.xml
```

## Setup signing release lokal (opsional)

Tanpa langkah ini release tetap bisa dibangun, tetapi **tidak ditandatangani** dan tidak
bisa dipasang/diunggah. Jangan commit file yang dihasilkan.

1. Buat keystore di luar repo, misalnya:
   ```bash
   keytool -genkeypair -v -keystore "%USERPROFILE%\keystores\week15-upload.jks" \
     -keyalg RSA -keysize 2048 -validity 10000 -alias week15
   ```
2. Buat `android/key.properties` lokal (contoh isi, jangan tulis nilai nyata di repo):
   ```properties
   storePassword=<isi-sendiri>
   keyPassword=<isi-sendiri>
   keyAlias=week15
   storeFile=C:/Users/<user>/keystores/week15-upload.jks
   ```
3. Pastikan `git status` tidak menampilkan `key.properties`, `*.jks`, atau `*.keystore`.

## Perintah lokal

```bash
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze --fatal-infos
flutter test

# Build release aman (APK + AAB)
flutter build apk --release --obfuscate --split-debug-info=build/symbols
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols

# Verifikasi artefak
sha256sum build/app/outputs/flutter-apk/app-release.apk
sha256sum build/app/outputs/bundle/release/app-release.aab
```

`dart format lib test` dipakai (bukan `.`) agar formatter tidak memindai artefak di
`build/`. Test tidak membutuhkan jaringan atau project Firebase karena Analytics,
Crashlytics, dan secure storage diganti fake.

## Catatan build

- `flutter build apk -h` pada toolchain ini tidak menyediakan flag `--strip`; Flutter masih
  mengeluarkan warning DWARF debugging information. Warning dicatat di risk register.
- Warning AGP `9.1.1` dan Kotlin `2.4.10` yang akan di-drop Flutter juga masih muncul.
- Simbol debug di `build/symbols/` hanya untuk analisis crash internal dan tidak boleh
  di-commit/dibagikan publik.

Dokumen lengkap ada di `../docs/` (`threat-model.md`, `security-review.md`,
`risk-register.md`) dan screenshot di `../screenshots/`.
