# Threat Model — Secure Demo Week 15

**Nama:** Rifo Anggi Barbara Danuarta · **NIM:** 244107020063 · **Kelas:** TI-3F
**Tanggal:** 22 Desember 2026
**Aplikasi:** `week15_secure_demo` versi `1.4.0+18` (salinan `week14_beta_demo`)
**Platform:** Android (Flutter 3.50.1 / Dart 3.14.0, `minSdk 24`, `targetSdk 36`)

Dokumen ini memetakan aset, ancaman, kontrol, dan risiko awal aplikasi demo sebelum dan
sesudah hardening Week 15. Ruang lingkup hanya aplikasi milik sendiri (`com.example.flutter_ci_demo`)
yang diuji di emulator Android 12 (API 32) milik sendiri. Tidak ada pemindaian terhadap
layanan pihak ketiga, tidak ada data pribadi/produksi nyata, dan tidak ada rahasia nyata
yang dicatat di dokumen ini.

## Asumsi dan batasan

- Aplikasi adalah demo internal, bukan aplikasi produksi dengan backend autentikasi nyata.
- Firebase project `week14-244107020063-4f7ff` dipakai untuk Analytics dan Crashlytics.
- `android/app/google-services.json` dan `lib/firebase_options.dart` adalah konfigurasi klien
  Firebase, bukan rahasia. Keamanan Firebase bergantung pada Security Rules/App Check, bukan
  pada penyembunyian file konfigurasi klien.
- Token demo dibuat acak saat runtime (`Random.secure()` + `base64Url`) dan hanya disimpan
  di secure storage perangkat; nilainya tidak ditampilkan di UI, log, laporan, atau screenshot.
- Ancaman terhadap perangkat yang sudah di-root/dikompromikan atau server Firebase sendiri
  berada di luar kendali aplikasi dan dicatat sebagai sisa risiko.

## Aset yang dilindungi

| ID | Aset | Lokasi | Alasan perlindungan |
|---|---|---|---|
| A1 | Access token dan refresh token sesi | `flutter_secure_storage` (Android Keystore + prefs terenkripsi) | Jika bocor, sesi pengguna dapat dibajak |
| A2 | Data pribadi pada log/error (email, bearer token, JWT, password/secret) | Exception yang dikirim ke Crashlytics/telemetry | Kebocoran ke layanan monitoring melanggar privasi |
| A3 | Integritas artefak rilis (APK/AAB) dan signing key | Artefak build, keystore lokal di luar repo | Artefak palsu/tidak sah dapat dipasang atau ditolak Play Store |
| A4 | Data lokal aplikasi (preferences, file, database) | Penyimpanan internal aplikasi | Dapat tersalin lewat backup cloud/device transfer |
| A5 | Lalu lintas jaringan aplikasi | HTTPS ke Firebase/Google | Penyadapan atau modifikasi data jika cleartext/MITM |
| A6 | Kode aplikasi dan simbol debug | APK/AAB, `build/symbols` | Reverse engineering dan kebocoran simbol bantu analisis |

## Ancaman, kontrol, dan risiko awal

Skala: **Kemungkinan** dan **Dampak** dinilai `Rendah / Sedang / Tinggi`; **Risiko awal**
adalah kombinasi keduanya sebelum hardening.

| ID | Aset | Ancaman / vektor | Aktor | Dampak | Kemungkinan | Risiko awal | Kontrol Week 15 | OWASP Mobile Top 10 (2024) | Sisa risiko |
|---|---|---|---|---|---|---|---|---|---|
| T1 | A2 | Exception mentah (berisi email/token) terkirim ke Crashlytics | Insider/log monitoring, bug aplikasi | Tinggi | Sedang | **Tinggi** | `SanitizingTelemetry`, `redactSensitive`, `SanitizedTelemetryError`, handler global disanitasi | M6 Privacy Controls, M9 Insecure Data Storage | Rendah — pola redaksi terbatas pada format yang dikenali; tidak ada data nyata yang dikirim |
| T2 | A3 | APK/AAB release ditandatangani debug key atau tidak bertanda tangan yang benar | Penyerang supply chain, publikasi rilis | Tinggi | Tinggi | **Tinggi** | `key.properties` lokal (di-ignore) + keystore di luar repo; release tanpa key tidak memakai debug key | M2 Supply Chain Security, M8 Security Misconfiguration | Sedang — keystore demo lokal belum Play App Signing/rotasi |
| T3 | A4 | Backup cloud/device transfer menyalin data lokal | Penyerang dengan akses backup/cloud | Sedang | Sedang | **Sedang** | `allowBackup=false`, `fullBackupContent=false`, `dataExtractionRules` mengecualikan semua domain | M9 Insecure Data Storage, M6 Privacy Controls | Rendah |
| T4 | A5 | Lalu lintas cleartext atau trust anchor berbahaya | Penyerang jaringan (MITM) | Sedang | Rendah | **Sedang** | `usesCleartextTraffic=false`, `networkSecurityConfig` hanya system CA | M5 Insecure Communication | Sedang — perangkat dengan CA terpasang/root tetap bisa di-MITM; tidak ada pinning untuk domain Firebase |
| T5 | A6 | Reverse engineering / simbol debug tersebar | Penyerang lokal | Sedang | Sedang | **Sedang** | Build `--obfuscate --split-debug-info=build/symbols`; simbol di `build/` (di-ignore) | M7 Insufficient Binary Protections | Rendah–Sedang — warning DWARF belum hilang |
| T6 | A1 | Token sesi disimpan plaintext atau ditampilkan/dilog | Penyerang lokal, bug UI/log | Tinggi | Sedang | **Tinggi** | `flutter_secure_storage 11.2.0`, abstraksi `TokenStore`, token runtime-random, tidak ditampilkan, logout menghapus | M1 Improper Credential Usage, M9 Insecure Data Storage | Rendah — sesi masih mock tanpa backend/revocation |
| T7 | A2 | Data Analytics mengandung data pribadi | Bug logging | Sedang | Rendah | **Sedang** | Event hanya `beta_feedback_sent` dengan `screen_name=home`; tidak ada PII | M6 Privacy Controls | Sedang — Firebase Analytics pihak ketiga tetap mengumpulkan metadata perangkat |
| T8 | A3/A5 | Dependensi usang/rentan | Supply chain | Sedang | Rendah | **Sedang** | `pubspec.lock` terkunci, `flutter pub outdated` dipantau, tidak ada auto-upgrade buta | M2 Supply Chain Security | Sedang — `material_ui` 1.11.1 (tersedia 1.14.0), `cupertino_icons` 1.0.9 (tersedia 2.0.0) |
| T9 | A1/A2 | Perangkat root/dikompromikan membaca memori atau data aplikasi | Penyerang dengan akses fisik/root | Tinggi | Rendah | **Sedang** | Secure storage Android Keystore, tanpa `FLAG_SECURE` di demo | M9 Insecure Data Storage, M10 Cryptography | Sedang — keterbatasan platform; `FLAG_SECURE` dicatat untuk produksi |
| T10 | A2 | Global handler crash mengirim error tanpa redaksi | Bug integrasi | Tinggi | Sedang | **Tinggi** | `installCrashHandlers` membungkus `FlutterErrorDetails` dan `PlatformDispatcher.onError` dengan `sanitizeTelemetryError` | M6 Privacy Controls | Rendah |

## Alur data keamanan utama

1. **Sesi:** tombol *Masuk sesi demo* membuat token acak → `SecureTokenStore.save()` menulis
   `access_token` dan `refresh_token` ke `flutter_secure_storage` → UI hanya menampilkan
   status aktif. *Logout* memanggil `SecureTokenStore.clear()`.
2. **Telemetry:** error aplikasi melewati `SanitizingTelemetry` → `redactSensitive()` →
   `SanitizedTelemetryError` → Firebase Crashlytics. Event Analytics tetap non-sensitif.
3. **Crash global:** `FlutterError.onError` dan `PlatformDispatcher.instance.onError`
   meneruskan error yang sudah disanitasi ke Crashlytics.
4. **Jaringan:** Android menolak cleartext dan hanya memercayai CA sistem.
5. **Rilis:** build release dengan `--obfuscate --split-debug-info=build/symbols`, ditandatangani
   keystore lokal yang tidak pernah masuk repo.

## Keterbatasan threat model

- Tidak ada backend autentikasi, masa berlaku token, refresh, atau revocation nyata; sesi
  hanya simulasi lokal untuk demonstrasi kontrol penyimpanan.
- Tidak ada certificate pinning karena domain Firebase/Google dikelola pihak ketiga dan
  rotasi sertifikatnya dapat memutus aplikasi; kontrol yang dipakai adalah TLS wajib +
  trust anchor sistem.
- Ancaman fisik (perangkat hilang tanpa kunci layar) dan malware dengan hak root tidak
  sepenuhnya dapat dicegah oleh aplikasi.
- Pemetaan OWASP bersifat indikatif untuk laporan praktikum, bukan audit formal.

Rincian temuan dan bukti ada di [`security-review.md`](./security-review.md); keputusan
sisa risiko ada di [`risk-register.md`](./risk-register.md).
