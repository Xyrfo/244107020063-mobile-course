# Keamanan dan Rilis — Campus Notify (Week 16)

Dokumen ini merangkum kontrol keamanan yang ada pada aplikasi final, verifikasi artefak
release, bukti yang ditautkan dari Week 15, dan sisa risiko yang belum diselesaikan.

## 1. Lingkup dan hubungan dengan Week 15

Aplikasi final berada di `16-week-16-final-project-expo/` dengan:

| Informasi | Nilai |
|---|---|
| Package Dart | `campus_notify` |
| Application ID / namespace | `com.example.campus_notify` |
| Versi | `1.1.0+2` (`versionName 1.1.0`, `versionCode 2`) |
| Target | Android, minSdk 24, targetSdk 36 |
| Basis fitur | Week 7 Campus Notify + fitur AI Week 10 |
| Keystore demo | Lokal di luar repo (`C:/Users/THINKPAD/keystores/week16-final.jks`), `android/key.properties` ter-ignore |

Week 15 menyusun threat model, security review `SEC-001`–`SEC-006`, dan risk register untuk
aplikasi `week15_secure_demo`. **Aplikasi final ini menerapkan pola hardening tersebut, bukan
mengklaim sebagai aplikasi yang sama dengan Week 15.** Dokumen rujukannya:

- [`../../15-week-15-secure-mobile-development/docs/threat-model.md`](../../15-week-15-secure-mobile-development/docs/threat-model.md)
- [`../../15-week-15-secure-mobile-development/docs/security-review.md`](../../15-week-15-secure-mobile-development/docs/security-review.md)
- [`../../15-week-15-secure-mobile-development/docs/risk-register.md`](../../15-week-15-secure-mobile-development/docs/risk-register.md)

## 2. Kontrol keamanan yang diterapkan

### 2.1 Penyimpanan token dan API key

- Token sesi disimpan lewat `flutter_secure_storage` di `TokenStore` dengan key
  `access_token` dan `refresh_token`.
- API key Gemini disimpan terpisah lewat `ApiKeyStore` dengan key `gemini_api_key`.
- `TokenStore.clear()` hanya menghapus dua key token sesi, bukan `deleteAll()`, sehingga
  logout tidak menghapus API key pengguna.
- API key diisi lewat dialog **Atur API Key** dengan input `obscureText: true`; tidak
  ditampilkan di layar, log, source, atau repository.
- Bookmark, status baca, mode gelap, dan preferensi notifikasi adalah data UI **non-sensitif**
  yang disimpan di `SharedPreferences` (`PreferencesRepositoryImpl`). Token sesi dan API key
  tidak pernah masuk ke `SharedPreferences`.

### 2.2 Perlindungan data pada fitur AI

- `SendChatMessage` menolak input yang cocok dengan pola NIK 16 digit, nomor telepon, atau
  email **sebelum** memanggil repository/AI.
- Konteks yang dikirim ke Gemini dibatasi maksimal 3 pengumuman publik dan difilter ulang
  dengan pola sensitif yang sama.
- System prompt melarang meminta/mengulang NIK, telepon, alamat, email, atau token.
- Batas 20 pesan per sesi, cache jawaban di memori, dan `maxOutputTokens: 256` menekan
  pengiriman data/permintaan berulang.
- Error mentah tidak ditampilkan; `AiRepositoryImpl` mengembalikan `AiFailure` generik
  `Layanan AI tidak tersedia. Periksa koneksi atau API key.`
- API key dikirim lewat header `x-goog-api-key`, bukan query string.
- Timeout jaringan eksplisit: connect 10 detik, receive 30 detik (`http_client.dart`).

### 2.3 Hardening Android

| Kontrol | Implementasi/bukti |
|---|---|
| Backup cloud dan transfer perangkat | `android:allowBackup="false"`, `android:fullBackupContent="false"`, `android:dataExtractionRules="@xml/data_extraction_rules"`; XML mengecualikan domain root/file/database/sharedpref/external untuk cloud-backup dan device-transfer |
| Cleartext HTTP | `android:usesCleartextTraffic="false"` |
| Trust anchor TLS | `res/xml/network_security_config.xml`: `cleartextTrafficPermitted="false"`, hanya `<certificates src="system" />` |
| Signing release | `android/app/build.gradle.kts` membaca `android/key.properties` lokal; jika ada memakai keystore release, jika tidak `signingConfig = null` (tidak memakai debug key) |
| Rahasia di Git | `android/.gitignore` mengabaikan `key.properties`, `**/*.jks`, `**/*.keystore`; root `.gitignore` mengabaikan `build/`, `.dart_tool/`, `app.*.symbols`, dll. |
| Obfuscation & simbol | Build `--obfuscate --split-debug-info=build/symbols`; simbol berada di folder build ter-ignore |
| Core library desugaring | Diaktifkan agar `flutter_local_notifications` dapat dibangun pada minSdk 24 |

### 2.4 Kontrol aplikasi

- Route guard GoRouter mengalihkan pengguna yang belum login ke `/login`; rute utama berada
  di bawah shell Beranda/Tersimpan/Profil dan rute detail/chat tetap diproteksi redirect.
- Logout di halaman Profil memerlukan dialog konfirmasi, menghapus token sesi di secure
  storage, tidak menghapus API key Gemini.
- Halaman Profil menampilkan ringkasan kontrol privasi/keamanan dan catatan jujur bahwa
  notifikasi push FCM belum aktif.
- `PushService` dan `routeFromMessage` memisahkan dependensi Firebase dari `core`/`domain`;
  payload route hanya dinormalisasi menjadi path internal.
- FCM belum diaktifkan di `main.dart`, sehingga tidak ada inisialisasi Firebase tanpa
  konfigurasi dan tidak ada perilaku push yang belum teruji.

## 3. Bukti verifikasi

### 3.1 Artefak

```text
build/app/outputs/flutter-apk/app-release.apk
  ukuran  : 50.803.719 byte
  SHA-256 : 22dc9d08f63a7cb6156feab10ce65d5d1c7e3f233258a9fc95698512da28286c

build/app/outputs/bundle/release/app-release.aab
  ukuran  : 50.791.474 byte
  SHA-256 : 209f4f8478fdecbeee47a7b6b8bcd7fd67f1e0ea04008ed0a5e55f1aea105495
```

### 3.2 Signer

`apksigner verify --print-certs build/app/outputs/flutter-apk/app-release.apk`:

```text
Signer #1 certificate DN: CN=Campus Notify Final Demo, OU=Mobile Course,
  O=Politeknik Negeri Malang, L=Malang, ST=Jawa Timur, C=ID
Signer #1 certificate SHA-256 digest: c5f9bc76140df2594cb005c72b33dd0dcec1207657abae08f8854f26867c3cb8
Signer #1 certificate SHA-1 digest:   5e406453d54b51018c0cd695a9d5c2214b4604c8
Signer #1 certificate MD5 digest:     78639e15bdbcfa9a092d81d79b38dddb
```

Signer bukan debug key. Keystore demo lokal hanya untuk expo/internal, bukan untuk Play
Store produksi.

### 3.3 Manifest dan package

`aapt2 dump badging build/app/outputs/flutter-apk/app-release.apk`:

```text
package: name='com.example.campus_notify' versionCode='2' versionName='1.1.0'
minSdkVersion:'24'
targetSdkVersion:'36'
```

`aapt2 dump xmltree ... --file AndroidManifest.xml`:

```text
android:label="Campus Notify"
android:allowBackup=false
android:fullBackupContent=false
android:usesCleartextTraffic=false
android:networkSecurityConfig=@0x7f110001
android:dataExtractionRules=@0x7f110000
```

### 3.4 Pemeriksaan kualitas dan rahasia

```text
dart format --output=none --set-exit-if-changed lib test -> 58 file, 0 berubah
flutter analyze --fatal-infos                            -> No issues found!
flutter test                                             -> 37/37 lulus
flutter test --coverage                                  -> 343/511 = 67,1%
```

- Tidak ada API key, password, token, atau keystore di source/repo/dokumen/screenshot.
- Screenshot (12 file) memakai akun demo dan nomor dummy `081234567890`; tidak ada data
  pribadi nyata. Video demo final: 42,54 detik, 3.954.273 byte, SHA-256
  `dab2954402dce06eaa0b5edb6f9afaac43b8b39300fc9a15e3ef35de3c6ef84b`.
- Keystore `week16-final.jks` berada di `C:/Users/THINKPAD/keystores/` di luar repo.
- `android/key.properties` di-ignore oleh `android/.gitignore`; pastikan tidak pernah
  dipaksa `git add -f`.

## 4. Sisa risiko dan keputusan

| Risiko | Dampak | Keputusan saat ini | Tindak lanjut |
|---|---|---|---|
| Autentikasi dan pengumuman masih mock | Tidak ada jaminan identitas/otorisasi nyata | Diterima untuk expo; alur dan penyimpanan token diuji | Hubungkan backend Auth/Firestore/API dan refresh token nyata |
| Preferensi lokal tidak tersinkron | Bookmark/status baca hilang saat data aplikasi dibersihkan atau ganti perangkat | Diterima; hanya data UI non-sensitif di `SharedPreferences` | Sinkronkan ke akun/backend jika tersedia |
| API key Gemini disimpan di perangkat pengguna | Key bisa disalahgunakan jika perangkat tidak aman | Diterima untuk demo; key tidak di repo/di-log | Produksi: proxy backend, rotasi/restriksi key, jangan distribusikan key aplikasi |
| FCM belum diinisialisasi | Fitur push/deep link belum berjalan di runtime | Disimpan sebagai `PushService` siap; tidak diklaim aktif | Buat Firebase project aplikasi final, `flutterfire configure`, uji foreground/background/terminated |
| Keystore demo lokal | Tidak memenuhi tata kelola rilis produksi | Diterima untuk demo/internal | Play App Signing dan penyimpanan kunci yang aman |
| Certificate pinning tidak dipakai | Rentan MITM jika CA perangkat dikompromikan | Mengikuti keputusan Week 15; TLS + system CA cukup untuk demo | Evaluasi ulang jika backend sendiri sudah stabil |
| Warning AGP 9.1.1 / Kotlin 2.4.10 / KGP `firebase_core` | Build versi Flutter berikutnya bisa gagal | Build final sukses; warning dicatat | Upgrade AGP ≥ 9.3.1, Kotlin ≥ 2.4.20, plugin Firebase yang kompatibel |
| DWARF debugging information belum ter-strip | Informasi simbol dapat tersisa di ELF | Dicatat; flag `--strip` belum tersedia di `flutter build apk` yang dipakai | Evaluasi toolchain/NDK atau langkah strip pada CI rilis |
| CI Week 13 tidak menguji folder Week 16 | Regresi Week 16 tidak tertangkap otomatis | Bukti lokal lengkap; batas lingkup ditulis di README | Tambahkan job CI untuk `16-week-16-final-project-expo` |
| Tidak ada integration test/perangkat fisik | Perilaku di perangkat lain belum terbukti | Uji manual di emulator Android 12 | Tambah integration test dan uji beberapa ukuran/versi Android |

## 5. Tautan bukti keamanan Week 15

- Threat model: [`../../15-week-15-secure-mobile-development/docs/threat-model.md`](../../15-week-15-secure-mobile-development/docs/threat-model.md)
- Security review: [`../../15-week-15-secure-mobile-development/docs/security-review.md`](../../15-week-15-secure-mobile-development/docs/security-review.md)
- Risk register: [`../../15-week-15-secure-mobile-development/docs/risk-register.md`](../../15-week-15-secure-mobile-development/docs/risk-register.md)
- Laporan Week 15: [`../../15-week-15-secure-mobile-development/README.md`](../../15-week-15-secure-mobile-development/README.md)
