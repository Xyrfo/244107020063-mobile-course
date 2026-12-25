# Penggunaan AI — Campus Notify (Final Project)

Dokumen ini mencatat alat AI yang dipakai selama pengembangan, konteks yang dibagikan,
keputusan menerima/menolak saran, dan cara verifikasinya. Prinsip utamanya: **AI membantu
menulis dan mereview, tetapi bukti tetap diambil dari perintah dan pengujian nyata.**

## 1. Alat yang dipakai

| Alat | Peran |
|---|---|
| Qoder (agen coding di IDE) | Asisten menulis/mereview kode, test, konfigurasi, dan dokumen pada Week 7, Week 10, Week 14, Week 15, dan Week 16 |
| Gemini API (`gemini-3.5-flash-lite`) | **Fitur produk** di dalam aplikasi (asisten kampus), bukan alat yang menerima data pengembangan |
| Dokumentasi Flutter, Dart, Gemini, dan Firebase | Verifikasi versi API, model, dan konfigurasi |

Riwayat penggunaan AI sebelumnya juga terdokumentasi di:

- [`07-week-7-clean-architecture/docs/ai-challenge.md`](../../07-week-7-clean-architecture/docs/ai-challenge.md)
- [`10-week-10-ai-feature-integration/docs/ai-log.md`](../../10-week-10-ai-feature-integration/docs/ai-log.md)
- [`15-week-15-secure-mobile-development/docs/security-review.md`](../../15-week-15-secure-mobile-development/docs/security-review.md)

## 2. Konteks yang diberikan dan yang disanitasi

**Yang boleh diberikan ke AI:**

- Source code aplikasi sendiri dan potongan konfigurasi non-rahasia (mis. `pubspec.yaml`,
  `AndroidManifest.xml`, `build.gradle.kts` tanpa nilai rahasia).
- Data mock/demo publik seperti `mahasiswa@polinema.ac.id`, judul pengumuman mock, dan pesan
  error buatan (`StateError('Uji error non-fatal Week 14')`).
- Output perintah build/test yang sudah tidak memuat rahasia.
- Rancangan dokumentasi dan daftar saran perbaikan.

**Yang tidak pernah diberikan ke AI:**

- API key Gemini, access/refresh token nyata, password, isi `android/key.properties`,
  keystore `.jks`, atau `local.properties`.
- Data pribadi/produksi nyata, log produksi, screenshot yang memuat kredensial, atau payload
  sensitif.
- File rahasia lain di luar repo seperti keystore lokal.

Pada Week 16, konteks yang dipakai adalah source code final, hasil `flutter analyze/test`,
output build/checksum yang sudah publik, dan data mock aplikasi. Screenshot yang memuat
nomor dummy `081234567890` hanya dipakai sebagai bukti UI, bukan dikirim sebagai data nyata.

## 3. Contoh prompt yang disanitasi

**Week 7 — refactor Clean Architecture (ringkas):**

```text
Project Flutter saya: campus_notify (auth + FCM + daftar pengumuman).
Usulkan struktur feature-first Clean Architecture (presentation/domain/data),
tujuan tiap file, kapan use case perlu vs repository langsung, dan wiring DI
Riverpod. Jelaskan trade-off tiap keputusan.
```

**Week 10 — fitur chat AI (ringkas):**

```text
Tambahkan chat asisten Gemini ke project Clean Architecture Week 7.
API key harus di secure storage, bukan source query string.
Tolak input sensitif (NIK, telepon, email), batasi konteks pengumuman publik,
tampilkan error ramah dengan Coba lagi dan Mode offline, serta buat test.
```

**Week 16 — finalisasi expo (ringkas):**

```text
Siapkan aplikasi Week 7 + fitur AI Week 10 sebagai final project individu:
rename package/applicationId, migrasi material_ui, hardening Android,
tambah test repository, verifikasi build/checksum/signer/manifest, lalu susun
README dan docs expo yang jujur tentang keterbatasan.
```

**Week 16 — redesign dan fitur tambahan (ringkas):**

```text
Perbarui desain agar terasa profesional untuk pengguna: tema Material 3
terang/gelap, navigasi bawah Beranda/Tersimpan/Profil, pencarian dan filter
pengumuman, bookmark dan status baca yang persisten, profil dengan pengaturan
lokal, serta redesign login/detail/chat. Pertahankan Clean Architecture,
secure storage untuk token/API key, dan jangan mengklaim backend/FCM sudah aktif.
```

## 4. Saran yang diterima, ditolak, dan ditunda

### Diterima (dengan verifikasi)

| Saran | Alasan diterima | Verifikasi |
|---|---|---|
| Feature-first Clean Architecture | Memisahkan domain murni dan data plugin; memudahkan fake test | Grep dependency rule 0/0; 37 test lulus |
| Record `(data, failure)` alih-alih `Either`/`fpdart` | Cukup eksplisit tanpa dependency baru | Analyze bersih, test use case/repository lulus |
| Riverpod sebagai DI, tanpa `get_it` | Sudah menjadi pola project | Widget test memakai override provider |
| Migrasi `package:flutter/material.dart` → `package:material_ui/material_ui.dart` | Flutter 3.50 menandai import lama deprecated; CI Week 13 menemukannya | `flutter analyze --fatal-infos` bersih |
| `TokenStore.clear` hanya menghapus token sesi | Logout tidak boleh menghapus API key Gemini | `token_store.dart`; login → logout → API key tetap; build final teruji |
| Error AI generik di `AiRepositoryImpl` | Tidak membocorkan detail exception mentah ke UI | Kode final; widget test error AI lulus |
| Hardening manifest, backup off, cleartext off, network config system CA | Mengurangi permukaan serangan dan mengikuti hardening Week 15 | `aapt2 dump xmltree` memverifikasi flag |
| Signing release lokal di luar repo, fallback unsigned | Menghindari debug key dan tidak menyimpan keystore di repo | `apksigner` menunjukkan DN non-debug; `android/.gitignore` mengabaikan key/keystore |
| Obfuscation + `--split-debug-info` | Menyulitkan reverse engineering dan memisahkan simbol | Build menghasilkan 3 file simbol terpisah |
| Memindahkan pembuatan `Dio` ke `infrastructure/http_client.dart` + timeout | Menjaga presentation bebas Dio dan mencegah request menggantung | Grep presentation 0; analyze/test lulus |
| Menambah test repository auth & pengumuman | Menutup celah perilaku validasi/404 | 8 test baru lulus; bagian dari 37 test |
| Build final dengan core library desugaring | Diperlukan `flutter_local_notifications` | Build APK/AAB sukses |
| Tema Material 3 terang/gelap terpusat di `infrastructure/theme.dart` | Warna, tipografi, kartu, input, tombol, chip, dan navigation bar konsisten | 12 screenshot terang/gelap dari APK final |
| Preferensi lokal di fitur `preferences` dengan `SharedPreferences` | Bookmark, status baca, mode gelap, dan notifikasi bersifat UI non-sensitif; token/API key tetap di secure storage | Test `preferences_repository_test.dart`; persistensi setelah force-stop di emulator |
| `StatefulShellRoute.indexedStack` + `AppShell` | Navigasi bawah menjaga state tab dan sesuai pola Material 3 | Uji manual Beranda/Tersimpan/Profil; badge bookmark |
| Pencarian/filter di `filterAnnouncements` domain | Aturan murni, mudah diuji tanpa widget | 4 test `announcement_filter_test.dart`; header `x dari y` diuji di emulator |
| Memperbaiki warna label chip yang tidak terbaca di mode terang | Temuan dari screenshot awal; `ChipThemeData` perlu `labelStyle`/`secondaryLabelStyle` eksplisit | Screenshot ulang setelah perbaikan |
| Menyesuaikan header jumlah hasil saat filter aktif | Sebelumnya menampilkan total 6 padahal hasil 1 | Refactor `HomePage`; screenshot `12-search.png` |

### Ditolak

| Saran | Alasan penolakan |
|---|---|
| Menaruh `PushService`/`AuthRefreshNotifier` di `core` | `core` harus murni; keduanya bergantung plugin/Flutter → dipindah ke `infrastructure` |
| Mengirim seluruh profil pengguna sebagai konteks AI | Melanggar privasi; hanya pengumuman publik yang boleh dikirim |
| Menyimpan API key di `SharedPreferences` | Tidak aman; gunakan `flutter_secure_storage` (hanya preferensi UI non-sensitif yang boleh di `SharedPreferences`) |
| Menyimpan API key di query string `?key=` | Lebih mudah bocor di log/proxy; gunakan header `x-goog-api-key` |
| API key atau keystore dianggap aman jika di-hardcode/`--dart-define` | Nilai di klien bisa diekstrak; jangan taruh rahasia di repo/aplikasi |
| Certificate pinning Firebase | Ditolak pada Week 15 karena rotasi sertifikat pihak ketiga; gunakan TLS + system CA |
| Menghapus/menyembunyikan `google-services.json`/`firebase_options.dart` sebagai rahasia | Itu konfigurasi klien, bukan secret; perlindungan backend harus lewat Security Rules/App Check |
| Mengarang bukti dashboard/demo/distribusi | Tidak etis dan melanggar aturan expo; hanya bukti nyata yang dilampirkan |

### Ditunda / tidak diambil untuk versi final

| Saran | Alasan |
|---|---|
| Streaming SSE `streamGenerateContent` | Kompleksitas parser lebih tinggi; indikator loading sudah cukup untuk demo |
| Backend autentikasi/pengumuman nyata | Di luar cakupan expo individu dan tidak ada layanan backend siap |
| Inisialisasi FCM tanpa `google-services.json` | Akan gagal/crash saat start; fitur disimpan sebagai `PushService` siap |
| Upgrade besar semua dependency (AGP ≥ 9.3.1, Kotlin ≥ 2.4.20, dll.) | Warning belum menggagalkan build; upgrade butuh verifikasi ulang menyeluruh dan dicatat sebagai sisa risiko |
| Integration test otomatis dan CI khusus folder Week 16 | Waktu terbatas; verifikasi lokal dan CI Week 13 ditautkan dengan batas lingkup yang jelas |

## 5. Verifikasi saran AI

Setiap perubahan yang diadopsi diverifikasi dengan minimal satu bukti berikut:

```text
dart format --output=none --set-exit-if-changed lib test -> 58 file, 0 changed
flutter analyze --fatal-infos                            -> No issues found!
flutter test                                             -> 37/37 lulus
flutter test --coverage                                  -> 343/511 = 67,1%
flutter build apk --release --obfuscate --split-debug-info=build/symbols
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols
sha256sum, apksigner verify --print-certs, aapt2 dump badging/xmltree
adb install + uji alur di emulator SM-S9280 Android 12
```

Bukti visual: 12 screenshot di `screenshots/` dan video 42,54 detik di
`demo-video/campus-notify-demo.mp4`. Tidak ada klaim lulus tanpa output yang tercatat di
[`docs/testing.md`](./testing.md).

## 6. Batas peran AI

- AI tidak menentukan keputusan rilis, tidak memalsukan test, dan tidak menggantikan
  pemahaman pemilik kode.
- AI tidak menerima rahasia; semua rahasia tetap di secure storage perangkat atau file lokal
  yang di-ignore.
- Bila saran AI bertentangan dengan bukti (mis. versi package, hasil build, warning), bukti
  lapangan yang dipakai dan saran disesuaikan.
