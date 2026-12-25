# Strategi dan Hasil Pengujian — Campus Notify (Week 16)

Dokumen ini mencatat strategi test, hasil nyata, bukti perangkat, dan celah pengujian final
project `16-week-16-final-project-expo/`.

## 1. Strategi

| Lapisan | Cara uji | Tujuan |
|---|---|---|
| Domain (use case & helper) | Unit test dengan fake repository/data | Memastikan aturan bisnis, filter/pencarian, dan penerusan failure benar |
| Data (repository & model) | Unit test tanpa jaringan | Memverifikasi validasi login/refresh, mock pengumuman, failure 404, parsing model, dan persistensi preferensi |
| Presentation (widget) | Widget test dengan fake provider/repository | Memeriksa empty state, kirim pesan sukses, error + Coba lagi |
| Pure helper | Unit test | Parsing payload rute deep link dan format tanggal/jam |
| Build release | `flutter analyze`, `dart format`, build APK/AAB, `apksigner`, `aapt2` | Memastikan kualitas statis, artefak, signing, dan manifest |
| Perangkat | Uji manual emulator Android 12/API 32 | Memverifikasi alur UI nyata, sesi, preferensi persisten, screenshot, dan video |

Tidak ada test yang memanggil Gemini, Firebase, atau API eksternal. API key dan data pribadi
nyata tidak dipakai.

## 2. Hasil perintah nyata

Dijalankan di `16-week-16-final-project-expo/` pada 26 Desember 2026:

```text
dart format --output=none --set-exit-if-changed lib test
-> Formatted 58 files (0 changed)

flutter analyze --fatal-infos
-> No issues found!

flutter test
-> 37/37 All tests passed!

flutter test --coverage
-> 37/37 All tests passed!
-> 343/511 line coverage = 67,1%

# Dependency rule
grep -R -E "Dio\(|openDatabase|getDatabasesPath|FlutterSecureStorage|SharedPreferences.getInstance|jsonDecode" lib/features/*/presentation | wc -l
-> 0
grep -R -E "package:(flutter|dio|sqflite|firebase|flutter_secure_storage)" lib/features/*/domain lib/core | wc -l
-> 0
```

## 3. Rincian 37 test

| File | Jumlah | Yang diuji |
|---|---:|---|
| `test/auth_repository_test.dart` | 5 | Email tidak valid ditolak; password < 6 ditolak; login valid mengembalikan sesi dengan email; refresh token kosong ditolak; refresh token valid mengembalikan access baru `mock-access-renewed-...` |
| `test/announcement_repository_test.dart` | 3 | `fetchAnnouncements` mengembalikan daftar tidak kosong dengan id pertama `1`; `fetchAnnouncement('1')` menemukan pengumuman; id `999` mengembalikan `AnnouncementFailure` |
| `test/login_usecase_test.dart` | 2 | Use case meneruskan session saat sukses; meneruskan failure tanpa melempar |
| `test/get_announcements_test.dart` | 2 | Use case meneruskan daftar dari repository; meneruskan failure tanpa melempar |
| `test/send_chat_message_test.dart` | 5 | Prompt sukses diteruskan; failure diteruskan; input sensitif ditolak tanpa memanggil AI; query kosong ditolak; konteks publik dibatasi 3 item |
| `test/chat_page_test.dart` | 3 | Empty state tampil sebelum percakapan; pesan terkirim dan jawaban AI tampil; error AI menampilkan pesan + tombol Coba lagi |
| `test/route_from_message_test.dart` | 3 | Payload kosong → `/`; payload tanpa slash ditambah `/`; route yang sudah benar dipertahankan |
| `test/preferences_repository_test.dart` | 4 | Load default kosong; simpan/muat bookmark dan status baca; simpan/muat mode gelap dan preferensi notifikasi; nilai tersimpan dibaca ulang dengan benar |
| `test/announcement_filter_test.dart` | 4 | Urutan penting lalu tanggal terbaru; pencarian judul/isi/kategori; filter kategori mempertahankan prioritas; filter belum dibaca mengabaikan id terbaca |
| `test/announcement_model_test.dart` | 2 | `fromJson` memetakan semua field; default aman untuk field hilang/kategori tak dikenal |
| `test/format_test.dart` | 4 | `formatTanggal` nama bulan Indonesia; `formatTanggal(null)` → `-`; `formatJam` dua digit; `sapaanWaktu` mengikuti rentang jam |
| **Total** | **37** | Semua lulus |

Test widget memakai fake repository/provider sehingga tidak memerlukan perangkat, jaringan,
maupun API key Gemini.

## 4. Coverage dan celah otomatis

- Line coverage terukur **67,1% (343/511)** dengan `flutter test --coverage`.
- Belum ada threshold coverage di CI maupun script lokal.
- Belum ada `integration_test/` otomatis untuk alur login → beranda → detail → tersimpan →
  profil → chat.
- Belum ada test unit langsung untuk `GeminiApiClient` dengan mocked Dio/HTTP adapter, untuk
  `PushService`, atau untuk `TokenStore` dengan storage nyata.
- Belum ada test untuk `ChatNotifier` secara terpisah (cache, batas 20 pesan, retry) walau
  perilakunya teruji tidak langsung lewat widget test.
- Belum ada test widget untuk `HomePage`, `SavedPage`, `ProfilePage`, tema terang/gelap, atau
  golden screenshot; alur tersebut diverifikasi manual di emulator.

## 5. Verifikasi build release

Perintah:

```bash
flutter build apk --release --obfuscate --split-debug-info=build/symbols
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols
```

| Artefak | Ukuran | SHA-256 |
|---|---|---|
| `build/app/outputs/flutter-apk/app-release.apk` | 50.803.719 byte | `22dc9d08f63a7cb6156feab10ce65d5d1c7e3f233258a9fc95698512da28286c` |
| `build/app/outputs/bundle/release/app-release.aab` | 50.791.474 byte | `209f4f8478fdecbeee47a7b6b8bcd7fd67f1e0ea04008ed0a5e55f1aea105495` |
| `build/symbols/app.android-arm.symbols` | 2.623.992 byte | `f01c9ab5ed0acfc208cc7f580a157296f5ece11f5fdf7952913e8cedd8e0d7d9` |
| `build/symbols/app.android-arm64.symbols` | 3.083.848 byte | `f75a32305a4c2df8afa6eaee8017da4fe27df81cf329b9c0ce8230bd5e86a651` |
| `build/symbols/app.android-x64.symbols` | 3.084.040 byte | `58a2384bc6604d5fae24a5683beb7f1f93d1792792f6b2ca7a7da41134814419` |

Verifikasi artefak:

| Pemeriksaan | Hasil |
|---|---|
| Signer (`apksigner verify --print-certs`) | DN `CN=Campus Notify Final Demo, OU=Mobile Course, O=Politeknik Negeri Malang, L=Malang, ST=Jawa Timur, C=ID`; SHA-256 `c5f9bc76140df2594cb005c72b33dd0dcec1207657abae08f8854f26867c3cb8`; SHA-1 `5e406453d54b51018c0cd695a9d5c2214b4604c8`; MD5 `78639e15bdbcfa9a092d81d79b38dddb` |
| Package (`aapt2 dump badging`) | `com.example.campus_notify`, versionCode `2`, versionName `1.1.0`, minSdk `24`, targetSdk `36` |
| Manifest (`aapt2 dump xmltree`) | `label="Campus Notify"`, `allowBackup=false`, `fullBackupContent=false`, `usesCleartextTraffic=false`, `networkSecurityConfig=@0x7f110001`, `dataExtractionRules=@0x7f110000` |

Build menghasilkan warning yang tidak menggagalkan build:

- AGP `9.1.1` akan segera tidak didukung; disarankan ≥ `9.3.1`.
- Kotlin `2.4.10` akan segera tidak didukung; disarankan ≥ `2.4.20`.
- `firebase_core` masih menerapkan Kotlin Gradle Plugin; Flutter versi berikutnya dapat
  menolak plugin ini.
- ELF mengandung DWARF debugging information yang belum terobfuscate; flag `--strip`
  disarankan, tetapi belum tersedia sebagai flag `flutter build apk` yang terdokumentasi.

## 6. Uji manual pada perangkat

Perangkat: emulator `SM-S9280`, Android 12 (API 32), `x86_64`, 720×1280, terhubung via
`adb` sebagai `127.0.0.1:62025`. APK final dipasang dengan `adb install -r` setelah
`pm clear` untuk memulai dari kondisi bersih.

| Skenario | Langkah | Hasil |
|---|---|---|
| Login demo | Buka aplikasi; form berisi `mahasiswa@polinema.ac.id` / `password`; tekan **Masuk** | Berhasil masuk ke beranda (`01-login.png`) |
| Beranda | Amati panel sapaan, statistik, pencarian, filter, dan 6 pengumuman | Tampil sesuai `02-home.png`; unread awal 6, badge `Penting` dan `Baru` tampil |
| Pencarian | Ketik `KRS` di kolom pencarian | Hanya 1 hasil; header berubah menjadi `1 dari 6 pengumuman` (`12-search.png`) |
| Detail pengumuman | Tap kartu pertama | Route `/pengumuman/1` menampilkan judul, isi, metadata, bookmark, pengumuman terkait (`03-detail.png`); status baca tersimpan dan unread turun menjadi 5 |
| Bookmark dan Tersimpan | Tekan bookmark pada kartu/detail lalu buka tab **Tersimpan** | Badge navigasi bertambah; kartu tampil di halaman Tersimpan (`04-saved.png`); hapus menampilkan SnackBar **Urungkan** |
| Profil | Buka tab **Profil** | Kartu akun demo, mode gelap, preferensi notifikasi + catatan FCM, ringkasan keamanan, info versi `1.1.0 (2)` (`05-profile.png`, `06-profile-bottom.png`) |
| Mode gelap | Aktifkan sakelar mode gelap, lalu kembali ke beranda | Tema langsung berubah di Profil dan Beranda (`07-dark-profile.png`, `08-dark-home.png`); dimatikan lagi setelah pengujian |
| Chat empty state | Buka ikon chat | Tampil `Belum ada percakapan.`, usulan pertanyaan, dan tombol atur API key (`09-ai-chat.png`) |
| Input sensitif | Kirim dummy `081234567890` | Banner `Pertanyaan mengandung data sensitif...`; tidak memanggil AI (`10-ai-sensitive-rejected.png`) |
| Chat tanpa API key | Hapus percakapan; kirim pertanyaan biasa | Pesan pengguna tampil; banner `API key belum diatur...`; tombol Coba lagi dan Mode offline tersedia (`11-ai-no-api-key.png`) |
| Preferensi bertahan | `am force-stop` lalu buka kembali aplikasi | Langsung masuk beranda karena token sesi terbaca; bookmark/tersimpan 1, unread 5, mode gelap mati, pencarian kosong sesuai state terakhir |
| Video demo | Rekam alur login → beranda → detail → simpan → tersimpan → profil/mode gelap → chat → input sensitif | `demo-video/campus-notify-demo.mp4`, 42,54 detik, H.264, 720×1280, 3.954.273 byte, SHA-256 `dab2954402dce06eaa0b5edb6f9afaac43b8b39300fc9a15e3ef35de3c6ef84b` |

Screenshot (`screenshots/01-login.png` s.d. `12-search.png`) dan video diambil dari build
release final yang checksum-nya tercatat di atas. Tidak ada token, API key, password, atau
data pribadi nyata yang terlihat pada bukti visual.

## 7. Celah pengujian yang diketahui

- Request Gemini nyata tidak diuji karena tidak ada API key pada perangkat/demo; jalur sukses
  chat diuji dengan fake repository pada widget test.
- FCM/notifikasi lokal belum diuji runtime karena `PushService` belum diinisialisasi.
- Tidak ada integration test lintas layer dan tidak ada uji pada perangkat fisik.
- Tidak ada uji beban, ukuran startup, profil memori, atau aksesibilitas menyeluruh.
- CI Week 13 belum menjalankan test/build folder Week 16; seluruh bukti Week 16 dijalankan
  lokal dan dicatat manual.

## 8. Cara mereproduksi

```bash
cd 16-week-16-final-project-expo
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze --fatal-infos
flutter test --coverage
flutter build apk --release --obfuscate --split-debug-info=build/symbols
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols
sha256sum build/app/outputs/flutter-apk/app-release.apk \
  build/app/outputs/bundle/release/app-release.aab
```

Uji perangkat:

```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
adb shell pm clear com.example.campus_notify
adb shell am start -n com.example.campus_notify/.MainActivity
```
