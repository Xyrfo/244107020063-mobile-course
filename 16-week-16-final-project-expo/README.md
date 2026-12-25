# Week 16 — Final Project Expo: Campus Notify

**Nama:** Rifo Anggi Barbara Danuarta · **NIM:** 244107020063 · **Kelas:** TI-3F
**Tanggal:** 25 Desember 2026
**Jenis:** Final Project individu

## Ringkasan

**Campus Notify** adalah aplikasi Android untuk mahasiswa yang menampilkan pengumuman
kampus dan menyediakan asisten AI untuk bertanya seputar informasi publik kampus. Project
ini merupakan pengembangan dari **Week 7 Campus Notify** (`week7_campus_notify`) yang sudah
mengandung fitur chat Gemini dari **Week 10**, lalu dipoles menjadi aplikasi siap demo
final project: desain Material 3 terang/gelap, navigasi bawah, pencarian dan filter
pengumuman, pengumuman tersimpan, profil dan pengaturan lokal, keamanan rilis, test, serta
dokumentasi expo.

### Masalah dan pengguna

- **Masalah:** informasi kampus tersebar dan mahasiswa membutuhkan satu tempat untuk melihat
  pengumuman serta bertanya cepat tanpa mengirim data pribadi ke layanan AI.
- **Pengguna utama:** mahasiswa Politeknik Negeri Malang.
- **Pengguna lanjutan (belum diimplementasikan penuh):** admin/operator kampus yang mengelola
  pengumuman melalui backend.

### Fitur yang berjalan

| Fitur | Perilaku |
|---|---|
| Login demo dan sesi | Validasi email `@` dan password minimal 6 karakter; token disimpan di `flutter_secure_storage`; route guard GoRouter; logout dengan dialog konfirmasi menghapus token sesi tanpa menghapus API key AI |
| Navigasi utama | Shell navigasi bawah `StatefulShellRoute`: **Beranda**, **Tersimpan** (dengan badge jumlah tersimpan), dan **Profil** |
| Beranda | Panel sapaan dan statistik (pengumuman, belum dibaca, tersimpan), pencarian judul/isi/kategori, filter kategori Akademik/Sistem/Kegiatan/Umum, filter Belum dibaca, header jumlah hasil `x dari y pengumuman`, pull-to-refresh |
| Daftar pengumuman | State loading skeleton, error + Coba lagi, empty, dan success; 6 pengumuman mock realistis lewat repository; badge `Penting` dan `Baru`; kartu berdesain Material 3 |
| Detail dan status baca | Route `/pengumuman/:id`; status baca ditandai otomatis dan tersimpan; bookmark dengan SnackBar; metadata tanggal, waktu baca, status; pengumuman terkait; id tidak dikenal menghasilkan failure 404 |
| Tersimpan | Daftar pengumuman yang di-bookmark; hapus dengan SnackBar **Urungkan**; empty state dengan tombol kembali ke beranda |
| Profil dan preferensi | Kartu akun demo, mode gelap (langsung berganti dan tersimpan), preferensi notifikasi lokal dengan catatan jujur FCM belum aktif, ringkasan keamanan, info versi, logout berkonfirmasi |
| Asisten AI | Chat Gemini dengan API key yang diatur pengguna dari tombol kunci dan disimpan aman; konteks maksimal 3 pengumuman publik; maksimal 20 pesan; cache jawaban; usulan pertanyaan; indikator mengetik; tombol Coba lagi dan Mode offline |
| Perlindungan input AI | Pola NIK 16 digit, nomor telepon, dan email ditolak sebelum request ke AI |
| Keamanan rilis | Backup cloud/transfer dimatikan, cleartext ditolak, sistem CA saja, release ditandatangani keystore lokal di luar repo, build `--obfuscate --split-debug-info` |
| Notifikasi push | `PushService` FCM + local notification sudah siap di `infrastructure`, tetapi belum diaktifkan karena `google-services.json` belum tersedia untuk aplikasi final ini |

### Keterbatasan jujur

- Autentikasi dan pengumuman masih **mock lokal**; belum ada backend, database pusat, atau
  revocation token.
- Bookmark, status baca, mode gelap, dan preferensi notifikasi disimpan lokal di
  `SharedPreferences` perangkat; belum ada sinkronisasi akun.
- Chat AI memerlukan API key Gemini milik pengguna; tanpa key, aplikasi menampilkan pesan
  `API key belum diatur...` dan tetap bisa kembali ke mode offline. Request ke Gemini nyata
  tidak diuji pada sesi final ini karena tidak ada API key di perangkat/demo.
- FCM belum diinisialisasi di `main.dart`; belum ada bukti notifikasi push nyata.
- Hanya project Android yang disertakan pada folder ini; folder platform lama Week 7 tidak
  disalin ulang.
- Belum ada integration test otomatis, pengukuran performa perangkat rendah, atau uji
  multi-perangkat; verifikasi perangkat dilakukan pada satu emulator Android 12.

## Stack dan arsitektur

| Komponen | Pilihan |
|---|---|
| Bahasa/framework | Flutter 3.50.1, Dart 3.14.0 |
| UI | Material 3 via `material_ui ^1.14.0` |
| State & DI | `flutter_riverpod ^3.4.3` |
| Navigasi | `go_router ^18.0.2` |
| HTTP | `dio ^5.11.1` |
| Penyimpanan aman | `flutter_secure_storage ^11.2.0` (token & API key) |
| Preferensi lokal | `shared_preferences ^2.5.6` (bookmark, status baca, tema gelap, notifikasi) |
| Push (siap) | `firebase_core ^4.15.0`, `firebase_messaging ^16.7.0`, `flutter_local_notifications ^22.3.1` |
| Versi aplikasi | `1.1.0+2` (`versionName 1.1.0`, `versionCode 2`) |
| Android | applicationId `com.example.campus_notify`, minSdk 24, targetSdk 36, AGP 9.1.1, Gradle 9.5.0 |

Arsitektur memakai **feature-first Clean Architecture** (`presentation → domain ← data`),
dengan `core` dan `domain` bebas framework, serta `infrastructure` untuk kode yang
bergantung plugin. Detail komponen, aliran data, keputusan, dan tradeoff ada di
[`docs/architecture.md`](./docs/architecture.md).

```text
16-week-16-final-project-expo/
├── lib/
│   ├── app.dart, main.dart           # GoRouter + StatefulShellRoute, tema terang/gelap
│   ├── core/                         # failures, routes, format tanggal/jam
│   ├── shared/                       # app_shell.dart (navigasi bawah)
│   ├── features/
│   │   ├── auth/                     # login, sesi, token store, Dio auth client
│   │   ├── announcements/            # beranda, detail, tersimpan, filter usecase
│   │   ├── preferences/              # bookmark, status baca, tema, notifikasi lokal
│   │   └── ai_chat/                  # chat, Gemini client, use case, provider
│   └── infrastructure/               # theme, http_client, auth_refresh_notifier, push_service
├── test/                             # 37 test
├── docs/                             # architecture, testing, ai-usage, security-and-release
├── screenshots/                      # 12 bukti UI dari build release final
├── demo-video/                       # screen recording demo (42,5 detik)
├── android/                          # konfigurasi + hardening Android
└── pubspec.yaml                      # versi 1.1.0+2
```

## Cara menjalankan

```bash
cd 16-week-16-final-project-expo
flutter pub get
flutter run
```

- **Akun demo:** email `mahasiswa@polinema.ac.id`, password `password` (sudah terisi di form
  login demo; bukan kredensial nyata).
- **Asisten AI:** buka ikon chat di halaman utama, tekan ikon kunci, lalu simpan API key
  Gemini dari Google AI Studio. Kunci disimpan di secure storage perangkat, bukan di source
  code. Tanpa kunci, chat menampilkan error yang ramah dan tombol **Mode offline**.
- **Build release:**

  ```bash
  flutter build apk --release --obfuscate --split-debug-info=build/symbols
  flutter build appbundle --release --obfuscate --split-debug-info=build/symbols
  ```

  Untuk signing release lokal, letakkan `android/key.properties` dan keystore di luar repo
  (keduanya di-ignore). Tanpa `key.properties`, release dibiarkan tidak bertanda tangan,
  bukan memakai debug key.

## Bukti demo

![Login demo](screenshots/01-login.png)
![Halaman utama](screenshots/02-home.png)
![Detail pengumuman](screenshots/03-detail.png)
![Pengumuman tersimpan](screenshots/04-saved.png)
![Profil](screenshots/05-profile.png)
![Profil bagian bawah](screenshots/06-profile-bottom.png)
![Profil mode gelap](screenshots/07-dark-profile.png)
![Beranda mode gelap](screenshots/08-dark-home.png)
![Asisten AI kosong](screenshots/09-ai-chat.png)
![Input sensitif ditolak](screenshots/10-ai-sensitive-rejected.png)
![Chat tanpa API key](screenshots/11-ai-no-api-key.png)
![Pencarian KRS](screenshots/12-search.png)

Screenshot berasal dari build release final yang dipasang di emulator `SM-S9280`
(Android 12/API 32, 720×1280, `x86_64`). Nomor `081234567890` pada screenshot sensitif
adalah data dummy untuk menguji penolakan input, bukan data pribadi nyata. Sesi login,
bookmark, status baca, dan mode gelap juga diuji bertahan setelah `am force-stop` lalu
aplikasi dibuka kembali.

Video demo singkat (42,5 detik, H.264, 720×1280, tanpa narasi, 3.954.273 byte): alur login →
beranda → detail → simpan pengumuman → daftar tersimpan → profil dan mode gelap → chat tanpa
API key → usulan pertanyaan → hapus percakapan → kirim nomor dummy yang ditolak.

[`demo-video/campus-notify-demo.mp4`](./demo-video/campus-notify-demo.mp4)

### Skenario demo lisan 6–8 menit

1. Buka aplikasi dan tunjukkan form login demo; jelaskan validasi dan secure storage.
2. Login → beranda: panel sapaan, statistik, pencarian, filter kategori, dan badge `Penting`
   pada pengumuman yang dipin.
3. Cari `KRS` atau pilih kategori, lalu reset filter; tunjukkan header `x dari y pengumuman`.
4. Buka detail pengumuman; tunjukkan status baca otomatis, bookmark, pengumuman terkait,
   dan sebut route `/pengumuman/:id` serta failure 404.
5. Buka tab **Tersimpan**; tunjukkan badge jumlah tersimpan, hapus dengan **Urungkan**, lalu
   tambahkan kembali.
6. Buka tab **Profil**; aktifkan mode gelap, tunjukkan preferensi notifikasi lokal dan
   catatan jujur FCM, lalu logout dengan dialog konfirmasi.
7. Buka Asisten AI; tunjukkan empty state dan usulan pertanyaan.
8. Kirim nomor telepon dummy → tunjukkan penolakan input sensitif.
9. Kirim pertanyaan biasa tanpa API key → tunjukkan banner error, Coba lagi, Mode offline.
10. Jelaskan arsitektur feature-first, batas mock/backend, hardening rilis, test, dan bukti
    CI/deployment/keamanan yang ditautkan dari Week 13–15.

## Test dan verifikasi nyata

| Pemeriksaan | Hasil |
|---|---|
| `dart format --output=none --set-exit-if-changed lib test` | 58 file, 0 berubah |
| `flutter analyze --fatal-infos` | `No issues found!` |
| `flutter test` | **37/37 lulus** |
| `flutter test --coverage` | **67,1%** line coverage (343/511) |
| Grep dependency rule | `presentation` 0 akses Dio/DB/secure storage mentah; `domain`/`core` 0 import Flutter/Dio/Firebase/secure storage |

Rincian 37 test ada di [`docs/testing.md`](./docs/testing.md).

### Artefak release final

| Artefak | Ukuran | SHA-256 |
|---|---|---|
| `app-release.apk` | 50.803.719 byte | `22dc9d08f63a7cb6156feab10ce65d5d1c7e3f233258a9fc95698512da28286c` |
| `app-release.aab` | 50.791.474 byte | `209f4f8478fdecbeee47a7b6b8bcd7fd67f1e0ea04008ed0a5e55f1aea105495` |

| Simbol debug | Ukuran | SHA-256 |
|---|---|---|
| `app.android-arm.symbols` | 2.623.992 byte | `f01c9ab5ed0acfc208cc7f580a157296f5ece11f5fdf7952913e8cedd8e0d7d9` |
| `app.android-arm64.symbols` | 3.083.848 byte | `f75a32305a4c2df8afa6eaee8017da4fe27df81cf329b9c0ce8230bd5e86a651` |
| `app.android-x64.symbols` | 3.084.040 byte | `58a2384bc6604d5fae24a5683beb7f1f93d1792792f6b2ca7a7da41134814419` |

Verifikasi artefak:

- Signer APK (`apksigner`): DN `CN=Campus Notify Final Demo, OU=Mobile Course, O=Politeknik Negeri Malang, L=Malang, ST=Jawa Timur, C=ID`; SHA-256 `c5f9bc76140df2594cb005c72b33dd0dcec1207657abae08f8854f26867c3cb8` (bukan debug key).
- Manifest (`aapt2`): `com.example.campus_notify`, versionCode `2`, versionName `1.1.0`, label `Campus Notify`, `allowBackup=false`, `fullBackupContent=false`, `usesCleartextTraffic=false`, `networkSecurityConfig` dan `dataExtractionRules` terkemas.
- Keystore dan `android/key.properties` berada di luar repo/ter-ignore dan tidak dibagikan.
- Video demo final: 3.954.273 byte, SHA-256 `dab2954402dce06eaa0b5edb6f9afaac43b8b39300fc9a15e3ef35de3c6ef84b`.

## Keamanan dan rilis

Hardening yang diterapkan pada aplikasi final mengikuti pola Week 15: secure storage untuk
token dan API key, penolakan input sensitif sebelum request AI, error AI generik tanpa
membocorkan exception mentah, backup/transfer dimatikan, cleartext ditolak, trust anchor
system CA saja, signing release non-debug, serta obfuscation + simbol terpisah.

Detail kontrol, verifikasi artefak, sisa risiko, dan tautan threat model/security
review/risk register Week 15 ada di
[`docs/security-and-release.md`](./docs/security-and-release.md).

## Bukti yang ditautkan dari Week 13–15

Sesuai instruksi pengerjaan, proses CI/CD, deployment beta, dan security review tidak
diulang dari nol; bukti yang sudah ada ditautkan dengan batas lingkup yang jujur:

| Area | Bukti | Lingkup dan catatan jujur |
|---|---|---|
| CI/CD | [Week 13 README](../13-week-13-ci-cd-automation/README.md), [workflow root](../.github/workflows/flutter-ci.yml), [run `Flutter CI #3`](https://github.com/Xyrfo/244107020063-mobile-course/actions/runs/46103711547) commit `c1d8f9b`, sukses 4m56s, artefak `android-builds` | Workflow saat ini menjalankan `13-week-13-ci-cd-automation/workflows/flutter_ci_demo`, **bukan** aplikasi final Week 16. Verifikasi aplikasi final dilakukan lokal dengan format, analyze, 37 test, build APK/AAB, dan uji emulator. |
| Deployment beta | [Week 14 README](../14-week-14-deployment-monitoring/README.md), [release report](../14-week-14-deployment-monitoring/docs/release-report.md), Firebase project `week14-244107020063-4f7ff`, App Distribution release `1.3.0 (17)` id `32ue15bs1t38o` | Kandidat beta adalah aplikasi `week14_beta_demo` (`com.example.flutter_ci_demo`), bukan aplikasi final ini; release beta masih memakai debug signing. |
| Keamanan | [Week 15 README](../15-week-15-secure-mobile-development/README.md), [threat model](../15-week-15-secure-mobile-development/docs/threat-model.md), [security review](../15-week-15-secure-mobile-development/docs/security-review.md), [risk register](../15-week-15-secure-mobile-development/docs/risk-register.md) | Threat model, temuan `SEC-001`–`SEC-006`, dan risk register disusun untuk `week15_secure_demo`; pola hardening-nya diterapkan pada aplikasi final Week 16, bukan mengklaim aplikasi yang sama. |
| Fitur AI | [Week 10 README](../10-week-10-ai-feature-integration/README.md), [AI log Week 10](../10-week-10-ai-feature-integration/docs/ai-log.md) | Fitur chat Gemini berasal dari Week 10 di atas basis Week 7. |
| Arsitektur | [Week 7 README](../07-week-7-clean-architecture/README.md), [AI challenge Week 7](../07-week-7-clean-architecture/docs/ai-challenge.md) | Feature-first Clean Architecture dipertahankan dan dirapikan untuk expo. |

## Penggunaan AI

AI digunakan sebagai asisten coding dan review pada Week 7, Week 10, Week 14, Week 15, dan
Week 16. Tidak ada API key, token, password, keystore, data pribadi nyata, log produksi,
atau screenshot sensitif yang dikirim ke AI. Saran AI diverifikasi ulang dengan
format/analyze/test/build, `apksigner`, `aapt2`, dan pengujian emulator; saran yang ditolak
atau ditunda dicatat alasannya. Ringkasan lengkap ada di
[`docs/ai-usage.md`](./docs/ai-usage.md).

## Kontribusi individu

Final project ini dikerjakan **individu** oleh Rifo Anggi Barbara Danuarta (NIM
244107020063, TI-3F); tidak ada anggota kelompok sehingga peer assessment tidak diperlukan.

| Kontribusi | Bukti |
|---|---|
| Menyiapkan aplikasi final dari Week 7 + fitur AI Week 10 | `lib/` final, `pubspec.yaml` (`campus_notify`, `material_ui`, dependency aman) |
| Menyamakan identitas aplikasi | Rename package menjadi `campus_notify`, applicationId/namespace `com.example.campus_notify`, `MainActivity.kt`, label `Campus Notify`, versi `1.1.0+2` |
| Redesign dan fitur siap pengguna | Tema Material 3 terang/gelap di `infrastructure/theme.dart`, shell navigasi bawah, beranda dengan pencarian/filter/statistik, halaman Tersimpan, Profil dengan pengaturan lokal, redesign login/detail/chat, 6 pengumuman mock realistis |
| Fitur preferensi persisten | Fitur `preferences` (bookmark, status baca, mode gelap, preferensi notifikasi) dengan `SharedPreferences`; `filterAnnouncements` untuk pencarian/filter/urutan |
| Menambah test dan memperbaiki perilaku | 37 test lulus; test baru `preferences_repository_test.dart`, `announcement_filter_test.dart`, `format_test.dart`, `announcement_model_test.dart`; `TokenStore.clear` tidak menghapus API key AI; error AI generik |
| Hardening Android dan build final | `AndroidManifest.xml`, `res/xml/*`, `key.properties` lokal ter-ignore, `--obfuscate --split-debug-info`, APK/AAB final terverifikasi |
| Dokumentasi dan bukti expo | README, `docs/architecture.md`, `docs/testing.md`, `docs/ai-usage.md`, `docs/security-and-release.md`, 12 screenshot, video demo 42,5 detik |

## Refleksi individu

- **Keputusan teknis terpenting:** mempertahankan batas Clean Architecture dan secure storage
  untuk token/API key, lalu memisahkan preferensi UI non-sensitif (bookmark, status baca,
  tema, notifikasi) ke fitur `preferences` dengan `SharedPreferences`. Hardening rilis,
  test, dan bukti tetap diverifikasi langsung, bukan diklaim.
- **Penalaran penggunaan AI:** AI mempercepat penulisan kode/dokumen, tetapi tidak dipakai
  untuk mengarang bukti. Setiap klaim (jumlah test, ukuran artefak, checksum, signer,
  manifest, screenshot) dicek langsung dengan perintah atau emulator. Saran yang berisiko
  atau di luar lingkup (backend nyata, FCM tanpa konfigurasi, pinning Firebase, upgrade
  dependensi buta) ditolak/ditunda dengan alasan.
- **Pelajaran:** kualitas final project bukan hanya fitur, tetapi konsistensi arsitektur,
  kejujuran keterbatasan, dan bukti yang bisa direproduksi.
- **Langkah berikutnya:** backend autentikasi/pengumuman nyata, inisialisasi FCM dengan
  project Firebase khusus aplikasi final, integration test, dan CI yang menguji folder
  Week 16.

## Status Git

Perubahan Week 16 berada di folder ini dan root README sudah diperbarui. Commit/push belum
dilakukan pada sesi ini; jika diminta, commit mengikuti pola week sebelumnya (`feat(week16):`
untuk kode dan `docs(week16):` untuk laporan).

## Referensi

- [Codelab Week 16 — Final Project Expo](https://jti-polinema.github.io/flutter-codelab/16-minggu-16-final-project-expo/index.html#0)
- [Codelab Week 7 — Clean Architecture](https://jti-polinema.github.io/flutter-codelab/07-minggu-7-clean-architecture/index.html)
- [Codelab Week 10 — Integrasi Fitur AI](https://jti-polinema.github.io/flutter-codelab/10-minggu-10-ai-feature-integration/index.html)
- [Codelab Week 15 — Secure Mobile Development](https://jti-polinema.github.io/flutter-codelab/15-minggu-15-secure-mobile-development/index.html)
