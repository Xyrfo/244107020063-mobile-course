# Pemrograman Mobile — JTI Polinema

Dokumentasi praktikum mingguan mata kuliah Pemrograman Mobile, Jurusan Teknologi Informasi, Politeknik Negeri Malang. Semua proyek dikerjakan dengan Flutter SDK dan bahasa Dart.

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)](https://dart.dev/)

## Identitas Mahasiswa

| Keterangan | Data |
|------------|------|
| **Nama**   | Rifo Anggi Barbara Danuarta |
| **NIM**    | 244107020063 |
| **Kelas**  | TI-3F |

## Progres Modul

| Minggu | Topik | Status | Direktori |
| :---: | :--- | :---: | :--- |
| 01 | Mobile Development Ecosystem & Flutter Refresh | Selesai | [`01-...`](./01-week-1-mobile-development-ecosystem-flutter-refresh/) |
| 02 | Declarative UI & Responsive Design | Selesai | [`02-...`](./02-week-2-declarative-ui-responsive-design/) |
| 03 | Navigation & State Management | Selesai | [`03-...`](./03-week-3-navigation-state-management/) |
| 04 | Networking & REST API | Selesai | [`04-...`](./04-week-4-networking-rest-api/) |
| 05 | Local Storage & Offline-First | Selesai | [`05-...`](./05-week-5-local-storage-offline-first/) |
| 06 | Authentication, Security & FCM | Selesai | [`06-...`](./06-week-6-authentication-security-fcm/) |
| 07 | Clean Architecture | Selesai | [`07-...`](./07-week-7-clean-architecture/) |
| 08 | Mid Project Review & Code Review | Selesai | [`08-...`](./08-week-8-mid-project-review/) |
| 09 | AI-assisted Development / Vibe Coding | Selesai | [`09-...`](./09-week-9-ai-assisted-development/) |
| 10 | AI Feature Integration | Selesai | [`10-...`](./10-week-10-ai-feature-integration/) |
| 11 | Performance Optimization | Selesai | [`11-...`](./11-week-11-performance-optimization/) |
| 12 | Testing & Quality Assurance | Selesai | [`12-...`](./12-week-12-testing-quality-assurance/) |
| 13 | CI/CD & Automation | Selesai | [`13-...`](./13-week-13-ci-cd-automation/) |
| 14 | Deployment & Monitoring | Selesai | [`14-...`](./14-week-14-deployment-monitoring/) |
| 15 | Secure Mobile Development | Selesai | [`15-...`](./15-week-15-secure-mobile-development/) |
| 16 | Final Project Expo | Selesai | [`16-...`](./16-week-16-final-project-expo/) |

## Minggu yang Sudah Selesai

### Minggu 1 — Ekosistem Mobile & Flutter Refresh
- `flutter doctor` bersih untuk target Android dan `flutter devices` mendeteksi perangkat/emulator.
- Latihan Dart dasar dan aplikasi profil mahasiswa dengan widget dasar.
- Catatan perbedaan hot reload dan hot restart.

Detail: [`01-.../README.md`](./01-week-1-mobile-development-ecosystem-flutter-refresh/README.md)

### Minggu 2 — Declarative UI & Responsive Design
- Halaman Academic Overview dengan header profil dan kartu informasi.
- Layout responsif dengan `LayoutBuilder`: satu kolom di layar sempit, dua kolom di layar lebar.
- Light/dark theme lewat `CupertinoSwitch` dengan label `Semantics`.
- Widget test untuk tampilan responsif.

Detail: [`02-.../README.md`](./02-week-2-declarative-ui-responsive-design/README.md)

### Minggu 3 — Navigation & State Management
- Navigasi multi-halaman dengan GoRouter dan path parameter `/detail/:id`.
- State management Riverpod `Notifier` untuk daftar tugas: tambah, tandai selesai, dan hapus.
- `flutter analyze` bersih dan test lulus.

Detail: [`03-.../README.md`](./03-week-3-navigation-state-management/README.md)

### Minggu 4 — Networking & REST API
- Klien HTTP terpusat `dio` (base URL, timeout 10 detik, interceptor) dan model `Post` dengan `fromJson` aman null.
- Repository pattern: UI hanya membaca provider, tidak memanggil Dio langsung.
- Empat state UI: loading, error (+ tombol Coba lagi), empty, dan success.
- Pagination infinite scroll 10 item per halaman dengan guard request ganda.
- Halaman detail `/post/:id` dengan GoRouter.
- `flutter analyze` bersih dan 5 test lulus tanpa HTTP sungguhan.

Detail: [`04-.../README.md`](./04-week-4-networking-rest-api/README.md)

### Minggu 5 — Local Storage & Offline-First
- Preferensi tema gelap/terang dan mode offline dengan `SharedPreferences`.
- CRUD catatan persisten dengan SQLite (`sqflite`) melalui `NoteRepository` + Riverpod.
- Pola offline-first: cache-first read, dirty flag, dan sinkronisasi dengan aturan konflik last-write-wins.
- Halaman detail `/note/:id` dengan GoRouter.
- `flutter analyze` bersih dan 5 test lulus.

Detail: [`05-.../README.md`](./05-week-5-local-storage-offline-first/README.md)

### Minggu 6 — Authentication, Security & FCM
- Login mock dengan validasi email dan password serta route guard GoRouter.
- Access/refresh token disimpan aman di `flutter_secure_storage`.
- Dio interceptor melakukan refresh satu kali saat 401 dan logout bila refresh gagal.
- Push service FCM-ready: permission, token lifecycle, topic, foreground, background, dan terminated.
- Deep link `/pengumuman/:id` dan unit test parsing route.
- `flutter analyze` bersih dan 5 test lulus.

Detail: [`06-.../README.md`](./06-week-6-authentication-security-fcm/README.md)

### Minggu 7 — Clean Architecture
- Refactor Campus Notify menjadi feature-first Clean Architecture (`presentation`, `domain`, `data`).
- Interface repository di `domain`, implementasi di `data`, entity bebas mapping.
- Use case untuk operasi bernilai bisnis; dependency injection terpusat di provider Riverpod.
- Data pengumuman tidak lagi hardcoded di widget, melainkan lewat repository + use case.
- Grep sterilitas: presentation dan domain/core bebas Dio/SQLite/Firebase.
- `flutter analyze` bersih dan 7 test lulus.

Detail: [`07-.../README.md`](./07-week-7-clean-architecture/README.md)

### Minggu 8 — Mid Project Review & Code Review

- Audit commit dan checklist review Week 5–7: 16/17, 13/16, dan 19/20 item lulus.
- Verifikasi 5 saran AI: 3 diterima, 2 ditolak disertai alasan teknis.

Detail: [`08-.../README.md`](./08-week-8-mid-project-review/README.md)

### Minggu 9 — AI-Assisted Development / Vibe Coding

- Fitur kecil: pencarian judul catatan + empty state pada `week5_offline_notes`.
- Filter murni di `lib/domain/filter_notes.dart`; UI terpisah dari SQLite.
- Bukti: `flutter analyze` bersih, 10 test lulus, 3 screenshot, dan `docs/ai-log.md`.

Detail: [`09-.../README.md`](./09-week-9-ai-assisted-development/README.md)

### Minggu 10 — AI Feature Integration

- Chat asisten Gemini terintegrasi ke Week 7 dengan konteks pengumuman publik.
- API key di `flutter_secure_storage`; input sensitif ditolak; ada fallback Coba lagi/Mode offline.
- Bukti: `flutter analyze` bersih, 15 test lulus, 3 screenshot, dan `docs/ai-log.md`.

Detail: [`10-.../README.md`](./10-week-10-ai-feature-integration/README.md)

### Minggu 11 — Optimasi Performa

- Audit statis 5 temuan pada salinan kode Week 10.
- `CustomScrollView` + `SliverList.builder`, Riverpod `select`, `ValueListenableBuilder`,
  `RepaintBoundary`, dan cache repository.
- Bukti: `flutter analyze` bersih, format 0 changed, 18 test lulus, 3 screenshot.

Detail: [`11-.../README.md`](./11-week-11-performance-optimization/README.md)

### Minggu 12 — Testing & Quality Assurance

- 16 test: unit, widget, dan integration test pada salinan Week 11.
- Fake repository Riverpod untuk skenario sukses, empty, dan error tanpa jaringan/API key.
- Bukti: `flutter analyze` bersih, 16/16 test lulus, coverage 49,6% (182/367), 3 screenshot.
- Integration test tidak dijalankan karena tidak ada emulator/perangkat.

Detail: [`12-.../README.md`](./12-week-12-testing-quality-assurance/README.md)

### Minggu 13 — CI/CD & Automation

- Workflow aktif `.github/workflows/flutter-ci.yml`: format, `analyze --fatal-infos`,
  `test --coverage`, build APK/AAB, dan upload artefak `android-builds`.
- Renderer GitHub menemukan dua masalah yang tidak terlihat lokal: depresasi
  `material.dart` di Flutter 3.50 dan AGP di bawah minimum; keduanya diperbaiki.
- Bukti: run `Flutter CI #3` sukses (4m56s), artefak 61,5 MB, 2 screenshot.
- Tidak ada secret di repository; warning depresasi Node.js action masih tercatat.

Detail: [`13-.../README.md`](./13-week-13-ci-cd-automation/README.md)

### Minggu 14 — Deployment & Monitoring

- Kandidat beta `week14_beta_demo` versi `1.3.0+17`: AAB 44,5 MB dan APK 42,6 MB,
  lolos format, analyze, dan 3 test.
- Firebase project `week14-244107020063-4f7ff`: Crashlytics dan event Analytics
  `beta_feedback_sent` (`screen_name=home`) terverifikasi di `logcat` dengan upload status 200.
- APK release terdistribusi lewat Firebase App Distribution release `1.3.0 (17)` ke tester
  terdaftar dan diuji di emulator Android 12 (API 32).
- Keterbatasan: signing release masih debug key, AAB App Distribution butuh Play developer
  account, dan screenshot dashboard belum dilampirkan.

Detail: [`14-.../README.md`](./14-week-14-deployment-monitoring/README.md)

### Minggu 15 — Secure Mobile Development

- Threat model 6 aset dan 10 ancaman, security review 6 temuan (`SEC-001`–`SEC-006`),
  serta risk register pada salinan `week14_beta_demo` (`week15_secure_demo` `1.4.0+18`).
- Hardening: redaksi error Crashlytics, `flutter_secure_storage` untuk token sesi,
  `allowBackup=false` + `dataExtractionRules`, tolak cleartext + `networkSecurityConfig`,
  release signing lokal non-debug key, dan build `--obfuscate --split-debug-info`.
- Bukti: `flutter analyze` bersih, 14/14 test lulus, APK 44,3 MB / AAB 45,9 MB bertanda
  tangan upload key demo, verifikasi manifest `aapt2` dan ciphertext `run-as`, 4 screenshot.
- Keterbatasan: keystore demo lokal, sesi mock tanpa backend, warning DWARF, dan
  dependensi usang dicatat sebagai sisa risiko.

Detail: [`15-.../README.md`](./15-week-15-secure-mobile-development/README.md)

### Minggu 16 — Final Project Expo

- Final project individu **Campus Notify** (`campus_notify`, `com.example.campus_notify`
  `1.1.0+2`) dari Week 7 + fitur AI Week 10: desain Material 3 terang/gelap, navigasi bawah
  Beranda/Tersimpan/Profil, 6 pengumuman mock dengan pencarian/filter/urutan, bookmark dan
  status baca persisten, profil dengan preferensi lokal, detail `/pengumuman/:id`, chat
  Gemini dengan secure storage dan perlindungan input sensitif.
- Hardening rilis mengikuti pola Week 15: backup/cleartext off, system CA, signing lokal
  non-debug, serta build `--obfuscate --split-debug-info`; token/API key tetap di secure
  storage, preferensi UI non-sensitif di `SharedPreferences`.
- Bukti: `flutter analyze` bersih, 37/37 test lulus, coverage 67,1%, APK 50,8 MB / AAB
  50,8 MB terverifikasi `apksigner`/`aapt2`, 12 screenshot, dan video demo 42,5 detik.
- Dokumen: README, `docs/architecture.md`, `docs/testing.md`, `docs/ai-usage.md`,
  `docs/security-and-release.md`; bukti CI/beta/keamanan Week 13–15 ditautkan dengan
  batas lingkup yang jujur (CI Week 13 belum menguji folder Week 16).

Detail: [`16-.../README.md`](./16-week-16-final-project-expo/README.md)

## Cara Menjalankan

1. Cek kesiapan environment:
   ```bash
   flutter doctor
   ```
2. Masuk ke direktori project minggu yang dituju (contoh minggu 4):
   ```bash
   cd 04-week-4-networking-rest-api/week4_api
   ```
3. Pasang dependensi lalu jalankan:
   ```bash
   flutter pub get
   flutter run
   ```

## Referensi

- Modul Praktikum: [Codelabs Pemrograman Mobile JTI Polinema](https://jti-polinema.github.io/flutter-codelab/)
- [Dokumentasi Flutter](https://docs.flutter.dev/) · [Panduan Dart](https://dart.dev/guides) · [Riverpod](https://riverpod.dev/docs)
