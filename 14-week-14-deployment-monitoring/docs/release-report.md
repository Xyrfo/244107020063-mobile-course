# Laporan Rilis Beta — Week 14

**Nama:** Rifo Anggi Barbara Danuarta · **NIM:** 244107020063 · **Kelas:** TI-3F
**Tanggal:** 22 Desember 2026

## 1. Identitas rilis

| Informasi | Nilai |
|---|---|
| Aplikasi | `week14_beta_demo` |
| Versi / build number | `1.3.0+17` (`versionName 1.3.0`, `versionCode 17`) |
| Versi sebelumnya | `1.2.0+16` (demo Week 13) |
| Commit kandidat | `64b841e` (`feat(week14): tambah kandidat beta dengan Crashlytics dan Analytics`) |
| Tag | Belum dibuat (tidak diklaim ada) |
| Format artefak | AAB `app-release.aab` (46.678.485 byte) dan APK `app-release.apk` (44.717.088 byte) |
| SHA-256 AAB | `2c581ec87d0f3ace3a1ebe4df5f44017c90c678a8ae529fb8af92d0f4b0878d6` |
| SHA-256 APK | `857e1bece3987f3a9efbd73ec09015aabcbc095bcfed7712499aa658e2ce1f3f` |
| Firebase project | `week14-244107020063-4f7ff` |
| Firebase Android app ID | `1:156529679032:android:46c4280c23bc047ba1f24d` |
| Track distribusi | Firebase App Distribution |
| Release ID | `32ue15bs1t38o` |

Catatan rilis yang dikirim ke tester: "Beta 1.3.0 (build 17): kandidat rilis Week 14
dengan Crashlytics dan Analytics event `beta_feedback_sent`. Uji alur hitungan, kirim
umpan balik beta, dan uji error non-fatal pada perangkat uji."

## 2. Hasil pemeriksaan dan build

| Pemeriksaan | Hasil |
|---|---|
| `dart format --output=none --set-exit-if-changed .` | 0 file berubah |
| `flutter analyze --fatal-infos` | No issues found |
| `flutter test` | 3/3 lulus (counter, event Analytics, error non-fatal) |
| `flutter build apk --release` | Sukses, 42,6 MB |
| `flutter build appbundle --release` | Sukses, 44,5 MB |

## 3. Bukti distribusi

- AAB ditolak App Distribution: `Your Firebase project needs to be connected to your Google
  Play developer account`. Tidak ada akses Play Console, jadi jalur yang dipakai adalah
  Firebase App Distribution dengan APK release dari kandidat yang sama.
- Perintah: `firebase appdistribution:distribute build/app/outputs/flutter-apk/app-release.apk
  --app 1:156529679032:android:46c4280c23bc047ba1f24d --testers rofo.anggi18@gmail.com`.
- Hasil CLI: `uploaded new release 1.3.0 (17) successfully`, `added release notes
  successfully`, `distributed to testers/groups successfully`.
- Tester: `rofo.anggi18@gmail.com`.
- [Release di Firebase Console](https://console.firebase.google.com/project/week14-244107020063-4f7ff/appdistribution/app/android:com.example.flutter_ci_demo/releases/32ue15bs1t38o)

## 4. Perangkat dan langkah uji

| Informasi | Nilai |
|---|---|
| Perangkat | Emulator `SM S9280` |
| Android | 12 (API 32), `x86_64`, layar 720×1280 |
| APK terpasang | `com.example.flutter_ci_demo`, `versionName=1.3.0`, `versionCode=17` |
| Metode instalasi | `adb install -r app-release.apk` (APK dengan SHA-256 yang sama dengan yang didistribusikan) |

Langkah dan hasil:

1. Buka aplikasi → tampil judul `Beta Demo Week 14`, `Kandidat beta 1.3.0 (17)`,
   `Build count: 0`, `Feedback terkirim: 0`. Lulus.
2. Tekan **Tambah hitungan** → `Build count: 1`. Lulus.
3. Tekan **Kirim umpan balik beta** → `Feedback terkirim: 1`, SnackBar
   `Event beta_feedback_sent terkirim`. Lulus.
4. Tekan **Uji error non-fatal** → SnackBar
   `Error non-fatal buatan dikirim ke Crashlytics`. Lulus.

Bukti: `screenshots/01-beta-home.png` dan `screenshots/02-beta-telemetry-test.png`.

Catatan: undangan App Distribution terkirim ke email tester; instalasi pengujian dilakukan
langsung via `adb` dengan APK yang identik, bukan melalui penerimaan undangan di perangkat
fisik.

## 5. Bukti telemetry

| Sinyal | Bukti |
|---|---|
| Firebase init | `Initializing Firebase Crashlytics 21.1.1 for com.example.flutter_ci_demo` |
| Event Analytics | `Logging event: origin=app,name=beta_feedback_sent,params=Bundle[{screen_name=home, ...}]` |
| Upload Analytics | `firebaselogging-pa.googleapis.com` → `Status Code: 200` |
| Upload Crashlytics | `crashlyticsreports-pa.googleapis.com` → `Status Code: 200` |
| Privasi | Parameter hanya `screen_name=home`; tidak ada token, email, ID pengguna, atau isi formulir |

Event yang dicatat: `beta_feedback_sent` dengan parameter `screen_name=home` saat tombol
umpan balik ditekan. Error non-fatal uji: `StateError('Uji error non-fatal Week 14')`,
reason `beta_telemetry_test`.

Screenshot dashboard Crashlytics dan Analytics belum dilampirkan karena halaman console
memerlukan login manual; data dashboard perlu dikonfirmasi ulang sebelum distribusi
diperluas.

## 6. Temuan, dampak, dan keputusan tindak lanjut

| # | Temuan / bukti | Dampak | Keputusan | Tindak lanjut |
|---|---|---|---|---|
| 1 | AAB ditolak App Distribution karena project belum terhubung Play developer account | AAB tidak dapat dipakai di track ini | Distribusi APK release dari kandidat yang sama | Hubungkan Play Console bila tersedia, unggah AAB ke Internal testing |
| 2 | Release masih memakai debug signing key dari template | Tidak layak untuk distribusi publik | Diterima untuk beta internal tertutup | Buat upload keystore di luar repo lewat `key.properties`, aktifkan Play App Signing |
| 3 | Warning Flutter: AGP `9.1.1` dan Kotlin `2.4.10` akan segera tidak didukung | Risiko build gagal pada Flutter berikutnya | Tidak menahan beta karena build dan test sukses | Naikkan AGP ≥ 9.3.1 dan Kotlin ≥ 2.4.20 |

## 7. Keputusan rilis dan langkah berikutnya

- **Keputusan:** lanjutkan uji internal terbatas pada versi `1.3.0 (17)`; belum memperluas
  ke closed testing atau production.
- **Syarat memperluas distribusi:** tester menyelesaikan alur utama tanpa crash yang
  menghalangi, event `beta_feedback_sent` terlihat di dashboard, dan tidak ada non-fatal
  baru yang tidak dapat dijelaskan.
- **Langkah berikutnya:** konfirmasi dashboard Crashlytics/Analytics, simpan screenshot
  dashboard yang sudah disamarkan, hubungkan Play Console bila tersedia, dan siapkan
  keystore rilis sebelum keluar dari tahap beta.

## 8. Penggunaan AI, penyamaran, dan verifikasi

- **Dipakai untuk:** menyusun kode `lib/telemetry.dart`, handler error global, widget test
  dengan fake telemetry, dan dokumen laporan.
- **Konteks log yang diberikan:** hanya error uji buatan
  `StateError: Uji error non-fatal Week 14` dan nama event `beta_feedback_sent` dengan
  parameter `screen_name=home`. Tidak ada token, email, ID pengguna, URL privat, atau
  payload sensitif yang dikirim.
- **Verifikasi manual:** `dart format` (0 changed), `flutter analyze --fatal-infos` (No
  issues found), `flutter test` (3/3), build APK/AAB release, pemasangan dan penekanan
  tombol di emulator, pembacaan `logcat`, dan status `200` dari endpoint Firebase.
- **Batas peran AI:** AI tidak menentukan tingkat risiko rilis; keputusan rilis diambil
  dari bukti di atas.
