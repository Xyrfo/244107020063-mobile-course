# Week 14 — Deployment dan Monitoring

**Nama:** Rifo Anggi Barbara Danuarta · **NIM:** 244107020063 · **Kelas:** TI-3F

Deployment beta dan monitoring diterapkan pada project baru `week14_beta_demo`, salinan
demo Week 13. Folder Week 5–13 tidak diubah. Firebase project yang dipakai:
`week14-244107020063-4f7ff`.

## Struktur

```
14-week-14-deployment-monitoring/
├── README.md
├── docs/
│   └── release-report.md
├── screenshots/
│   ├── 01-beta-home.png
│   └── 02-beta-telemetry-test.png
└── week14_beta_demo/
    ├── lib/
    │   ├── main.dart
    │   ├── telemetry.dart
    │   └── firebase_options.dart
    ├── test/widget_test.dart
    ├── android/app/google-services.json
    ├── firebase.json
    └── pubspec.yaml
```

## Ringkasan kandidat

| Informasi | Nilai |
|---|---|
| Versi / build | `1.3.0+17` (`versionName 1.3.0`, `versionCode 17`) |
| Versi sebelumnya | `1.2.0+16` (demo Week 13) |
| Alasan naik versi | Fitur baru: Crashlytics, Analytics, dan tombol uji telemetry |
| Application ID | `com.example.flutter_ci_demo` |
| Firebase project | `week14-244107020063-4f7ff` |
| Firebase Android app ID | `1:156529679032:android:46c4280c23bc047ba1f24d` |
| Artefak | AAB 44,5 MB dan APK 42,6 MB (release) |
| Track distribusi | Firebase App Distribution, release `1.3.0 (17)` |
| Tester | `rofo.anggi18@gmail.com` |

## Praktikum

### Langkah 1 — Versi dan commit kandidat

`pubspec.yaml` dinaikkan dari `1.2.0+16` ke `1.3.0+17` karena Week 14 menambah fitur baru
(Crashlytics + Analytics). Nilai ini terbaca di perangkat sebagai `versionName=1.3.0`,
`versionCode=17`.

Commit kandidat: `64b841e` (`feat(week14): tambah kandidat beta dengan Crashlytics dan
Analytics`). Belum ada tag Git `v1.3.0-beta.1`, jadi tidak diklaim sudah ada.

### Langkah 2 — Pemeriksaan dan build

| Pemeriksaan | Hasil |
|---|---|
| `dart format --output=none --set-exit-if-changed .` | 0 file berubah |
| `flutter analyze --fatal-infos` | No issues found |
| `flutter test` | 3/3 lulus |
| `flutter build apk --release` | `app-release.apk` 44.717.088 byte |
| `flutter build appbundle --release` | `app-release.aab` 46.678.485 byte |

| Artefak | Lokasi | SHA-256 |
|---|---|---|
| APK | `week14_beta_demo/build/app/outputs/flutter-apk/app-release.apk` | `857e1bece3987f3a9efbd73ec09015aabcbc095bcfed7712499aa658e2ce1f3f` |
| AAB | `week14_beta_demo/build/app/outputs/bundle/release/app-release.aab` | `2c581ec87d0f3ace3a1ebe4df5f44017c90c678a8ae529fb8af92d0f4b0878d6` |

Build sukses dengan dua warning Flutter: dukungan AGP `9.1.1` dan Kotlin `2.4.10` akan
segera di-drop (disarankan AGP ≥ 9.3.1 dan Kotlin ≥ 2.4.20). Dicatat sebagai technical
debt, tidak menggagalkan build beta.

### Langkah 3 — Distribusi beta

AAB release gagal diunggah ke Firebase App Distribution: `Your Firebase project needs to be
connected to your Google Play developer account`. Play Console/Play developer account tidak
tersedia, jadi APK release dari kandidat yang sama didistribusikan lewat Firebase App
Distribution.

| Informasi | Nilai |
|---|---|
| Release ID | `32ue15bs1t38o` |
| Versi | `1.3.0 (17)` |
| Tester | `rofo.anggi18@gmail.com` |
| Catatan rilis | Beta 1.3.0 (build 17): kandidat rilis Week 14 dengan Crashlytics dan Analytics event `beta_feedback_sent`. |
| Status | uploaded, release notes added, distributed to testers |

[Buka release di Firebase Console](https://console.firebase.google.com/project/week14-244107020063-4f7ff/appdistribution/app/android:com.example.flutter_ci_demo/releases/32ue15bs1t38o)

APK yang sama diuji pada emulator `SM S9280`, Android 12 (API 32), `x86_64`:

1. Install APK release via `adb install -r`.
2. Buka aplikasi: tampil `Kandidat beta 1.3.0 (17)`.
3. Tekan **Tambah hitungan**: `Build count: 0` → `Build count: 1`.
4. Tekan **Kirim umpan balik beta**: `Feedback terkirim: 1`, SnackBar
   `Event beta_feedback_sent terkirim`.
5. Tekan **Uji error non-fatal**: SnackBar
   `Error non-fatal buatan dikirim ke Crashlytics`.

**Screenshot 1 — Halaman utama kandidat beta**

![Screenshot 1: Halaman utama beta](screenshots/01-beta-home.png)

**Screenshot 2 — Uji telemetry pada perangkat**

![Screenshot 2: Uji telemetry](screenshots/02-beta-telemetry-test.png)

### Langkah 4 — Crashlytics dan Analytics

Dependensi ditambahkan dengan `flutter pub add firebase_core firebase_crashlytics
firebase_analytics`: `firebase_core 5.3.0`, `firebase_crashlytics 6.2.0`,
`firebase_analytics 13.2.0`. `flutterfire configure` mendaftarkan Android app
`com.example.flutter_ci_demo` ke project `week14-244107020063-4f7ff`, menghasilkan
`android/app/google-services.json`, `lib/firebase_options.dart`, dan `firebase.json`.

Gradle plugin ditambahkan: Google Services `4.6.0` dan Crashlytics `3.0.8` di
`android/settings.gradle.kts` dan `android/app/build.gradle.kts`.

Setelah `Firebase.initializeApp()`, handler global dipasang di `lib/telemetry.dart`:

```dart
FlutterError.onError = crashlytics.recordFlutterFatalError;
PlatformDispatcher.instance.onError = (error, stack) {
  crashlytics.recordError(error, stack, fatal: true);
  return true;
};
```

Event Analytics yang dicatat (bukan data pribadi):

| Event | Parameter | Arti |
|---|---|---|
| `beta_feedback_sent` | `screen_name=home` | Penguji menekan tombol umpan balik di halaman utama |

Error uji Crashlytics: `StateError('Uji error non-fatal Week 14')`, non-fatal, reason
`beta_telemetry_test`.

### Langkah 5 — Verifikasi telemetry

- `logcat` dengan `debug.firebase.analytics.app` aktif mencatat
  `Logging event: origin=app,name=beta_feedback_sent,params=Bundle[{screen_name=home, ...}]`.
- Crashlytics terinisialisasi: `Initializing Firebase Crashlytics 21.1.1 for
  com.example.flutter_ci_demo`.
- Upload ke `firebaselogging-pa.googleapis.com` dan
  `crashlyticsreports-pa.googleapis.com` membalas `Status Code: 200`.
- Laporan tidak memuat token, email, ID pengguna, atau isi formulir.
- Screenshot dashboard Crashlytics/Analytics belum dilampirkan karena halaman console
  memerlukan login manual; bukti sementara berasal dari log perangkat dan status endpoint.

### Langkah 6 — Temuan, dampak, dan keputusan

| # | Temuan / bukti | Dampak | Keputusan | Tindak lanjut |
|---|---|---|---|---|
| 1 | AAB ditolak App Distribution karena project belum terhubung Play developer account | AAB tidak bisa dipakai di track ini | Distribusi APK release dari kandidat sama (`1.3.0+17`) | Hubungkan Play Console bila tersedia, lalu unggah AAB ke Internal testing |
| 2 | Release masih memakai debug signing key | Tidak layak untuk Play Store publik | Tetap dipakai untuk beta internal tertutup | Buat upload keystore di luar repo (`key.properties`), aktifkan Play App Signing |
| 3 | Warning Flutter: AGP `9.1.1` dan Kotlin `2.4.10` akan segera tidak didukung | Risiko build gagal pada Flutter berikutnya | Tidak menahan rilis beta, build sukses | Naikkan ke AGP ≥ 9.3.1 dan Kotlin ≥ 2.4.20 |

Keputusan rilis: **lanjutkan uji internal terbatas**. Distribusi belum diperluas ke closed
testing atau production sampai tester menyelesaikan alur utama dan tidak ada crash yang
menghalangi alur utama pada versi `1.3.0 (17)`.

## Penggunaan AI

AI dipakai untuk menyusun kode telemetry, test, dan dokumen. Tidak ada log produksi yang
dikirim ke AI; satu-satunya konteks error yang dibahas adalah error uji buatan
`StateError('Uji error non-fatal Week 14')` yang tidak memuat token, email, ID pengguna,
URL privat, atau payload sensitif. Saran AI diverifikasi dengan `dart format`,
`flutter analyze --fatal-infos`, 3 widget test, build APK/AAB, pemasangan dan uji tombol di
emulator, serta `logcat` dan balasan `200` endpoint Firebase. Keputusan rilis diambil
berdasarkan bukti tersebut, bukan dari AI.

## Refleksi

- **Bukti sebelum memperluas distribusi beta:** hasil pemeriksaan lulus pada commit
  kandidat, log ketiga tombol uji di perangkat, event Analytics dan non-fatal Crashlytics
  diterima (status 200), checksum artefak cocok dengan yang diuji, serta laporan tester
  pada versi `1.3.0 (17)`.
- **Menahan atau melanjutkan rilis:** rilis ditahan jika ada crash pada alur utama, laporan
  tester yang gagal berulang, atau error yang tidak bisa direproduksi/dijelaskan; rilis
  dilanjutkan bila alur utama lolos di perangkat uji dan telemetry bersih.
- **Data yang tidak perlu dikirim ke monitoring:** isi formulir, email, token, ID pengguna,
  URL privat, nomor telepon, dan payload sensitif lain; cukup aksi dan parameter level
  layar seperti `screen_name`.

Laporan lengkap: [`docs/release-report.md`](./docs/release-report.md)

## Commit terkait

- `64b841e` — `feat(week14): tambah kandidat beta dengan Crashlytics dan Analytics`
- `docs(week14): laporan deployment dan monitoring`
