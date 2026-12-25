# Portfolio Summary — Pemrograman Mobile

Ringkasan portofolio praktikum mata kuliah Pemrograman Mobile, Jurusan Teknologi Informasi,
Politeknik Negeri Malang. Seluruh project dikerjakan dengan Flutter dan Dart.

## Identitas Mahasiswa

| Keterangan | Data |
|------------|------|
| **Nama**   | Rifo Anggi Barbara Danuarta |
| **NIM**    | 244107020063 |
| **Kelas**  | TI-3F |

## Ringkasan Progres 16 Minggu

| Minggu | Topik | Fokus utama | Bukti utama |
| :---: | :--- | :--- | :--- |
| 01 | [Mobile Development Ecosystem & Flutter Refresh](./01-week-1-mobile-development-ecosystem-flutter-refresh/) | Setup Flutter/Android, Dart dasar, widget dasar, hot reload/restart | Aplikasi profil, screenshot |
| 02 | [Declarative UI & Responsive Design](./02-week-2-declarative-ui-responsive-design/) | `LayoutBuilder`, tema terang/gelap, `Semantics` | Widget test, screenshot |
| 03 | [Navigation & State Management](./03-week-3-navigation-state-management/) | GoRouter, path parameter, Riverpod `Notifier` | Aplikasi navigasi + TODO, test |
| 04 | [Networking & REST API](./04-week-4-networking-rest-api/) | Dio terpusat, model `fromJson`, repository, state UI, pagination | 5 test, screenshot |
| 05 | [Local Storage & Offline-First](./05-week-5-local-storage-offline-first/) | `SharedPreferences`, SQLite `sqflite`, cache-first, sinkronisasi | 5 test, screenshot |
| 06 | [Authentication, Security & FCM](./06-week-6-authentication-security-fcm/) | Login mock, secure storage token, refresh 401, FCM-ready, deep link | 5 test, screenshot |
| 07 | [Clean Architecture](./07-week-7-clean-architecture/) | Feature-first (`presentation`/`domain`/`data`), use case, repository interface | 7 test, AI challenge |
| 08 | [Mid Project Review & Code Review](./08-week-8-mid-project-review/) | Audit checklist Week 5–7 dan verifikasi saran AI | Dokumen review |
| 09 | [AI-Assisted Development](./09-week-9-ai-assisted-development/) | Pencarian judul catatan + empty state pada Week 5 | 10 test, AI log |
| 10 | [AI Feature Integration](./10-week-10-ai-feature-integration/) | Chat Gemini, API key aman, penolakan input sensitif, fallback offline | 15 test, AI log |
| 11 | [Performance Optimization](./11-week-11-performance-optimization/) | `SliverList.builder`, Riverpod `select`, `RepaintBoundary`, cache | 18 test |
| 12 | [Testing & Quality Assurance](./12-week-12-testing-quality-assurance/) | Unit, widget, integration test dengan fake repository | 16 test, coverage 49,6% |
| 13 | [CI/CD & Automation](./13-week-13-ci-cd-automation/) | GitHub Actions: format, analyze, test, build APK/AAB, artefak | Run CI sukses |
| 14 | [Deployment & Monitoring](./14-week-14-deployment-monitoring/) | Firebase App Distribution, Crashlytics, Analytics event | Release beta teruji |
| 15 | [Secure Mobile Development](./15-week-15-secure-mobile-development/) | Threat model, security review, hardening Android, signing non-debug, obfuscation | 14 test, 4 screenshot |
| 16 | [Final Project Expo](./16-week-16-final-project-expo/) | **Campus Notify** — pengumuman kampus + asisten AI Gemini | 37 test, coverage 67,1%, APK/AAB, 12 screenshot, video demo |

## Puncak Portofolio: Campus Notify (Week 16)

Final project individu berupa aplikasi Android **Campus Notify** (`com.example.campus_notify`,
versi `1.1.0+2`) yang dikembangkan dari Week 7 dan fitur AI Week 10.

**Fitur utama:**

- Login demo dengan sesi aman (`flutter_secure_storage`) dan route guard GoRouter.
- Beranda dengan sapaan, statistik, pencarian, filter kategori, dan filter belum dibaca.
- 6 pengumuman mock dengan urutan penting + terbaru, detail `/pengumuman/:id`, dan
  pengumuman terkait.
- Bookmark, status baca, mode gelap, dan preferensi notifikasi tersimpan lokal.
- Navigasi bawah Beranda / Tersimpan / Profil; halaman Tersimpan dengan undo hapus.
- Chat asisten Gemini dengan API key pengguna, penolakan input sensitif (NIK, telepon,
  email), batas konteks 3 pengumuman, maksimal 20 pesan, serta fallback **Coba lagi** dan
  **Mode offline**.

**Bukti verifikasi:**

- `flutter analyze --fatal-infos` bersih dan `flutter test` **37/37 lulus**.
- Line coverage **67,1% (343/511)**.
- APK 50.803.719 byte dan AAB 50.791.474 byte, ditandatangani keystore release lokal non-debug.
- Manifest terverifikasi: `allowBackup=false`, `fullBackupContent=false`,
  `usesCleartextTraffic=false`, `networkSecurityConfig` system CA.
- Build `--obfuscate --split-debug-info`, diuji pada emulator Android 12 (API 32).

**Keterbatasan yang dicatat jujur:**

- Autentikasi dan pengumuman masih mock lokal; belum ada backend produksi.
- Request Gemini nyata dan notifikasi push FCM belum diuji di perangkat demo.
- Hanya target Android yang disertakan; belum ada integration test otomatis dan CI khusus
  folder Week 16.

## Kompetensi yang Dipelajari

- Flutter UI deklaratif, responsive layout, dan aksesibilitas dasar.
- Navigasi (`GoRouter`), state management (`Riverpod`), dan pola repository.
- Networking (`Dio`), penyimpanan lokal (`SharedPreferences`, `sqflite`), dan secure storage.
- Feature-first Clean Architecture dan dependency rule.
- Integrasi AI yang aman terhadap input sensitif.
- Testing unit/widget, coverage, CI/CD, deployment beta, monitoring, dan hardening rilis.
- Etika penggunaan AI: verifikasi bukti nyata, sanitasi data rahasia, dan pencatatan
  keterbatasan.

## Struktur Repositori

- Folder `01-...` s.d. `16-...` berisi laporan, source, dokumentasi, dan screenshot tiap
  minggu. Beberapa minggu awal dan pertengahan menaruh project Flutter di subfolder aplikasi.
- Setiap README minggu memuat tujuan, fitur, stack, cara menjalankan, bukti, dan keterbatasan.
- `notes/` berisi `reflections/`, `learning-journal/`, dan `resources/`.
- Detail lengkap tiap minggu ada di [README utama](./README.md) dan README masing-masing
  folder.
