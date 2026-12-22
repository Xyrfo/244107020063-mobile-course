# Week 15 — Secure Mobile Development

**Nama:** Rifo Anggi Barbara Danuarta · **NIM:** 244107020063 · **Kelas:** TI-3F
**Tanggal:** 22 Desember 2026

Hardening keamanan diterapkan pada project `week15_secure_demo`, salinan
`week14_beta_demo`. Folder Week 1–14 tidak diubah. Seluruh pengujian dilakukan pada aplikasi
dan emulator sendiri (`SM S9280`, Android 12/API 32); tidak ada pemindaian layanan pihak
ketiga, tidak ada data pribadi/produksi nyata, dan tidak ada kredensial, token, password,
atau keystore yang ditulis di repo/laporan/screenshot.

## Struktur

```
15-week-15-secure-mobile-development/
├── README.md
├── docs/
│   ├── threat-model.md      # aset, ancaman, kontrol, risiko awal
│   ├── security-review.md   # temuan SEC-001..SEC-006 + bukti + AI
│   └── risk-register.md     # sisa risiko dan keputusan
├── screenshots/
│   ├── 01-secure-home.png
│   ├── 02-secure-session-active.png
│   ├── 03-redaction-preview.png
│   └── 04-session-cleared.png
└── week15_secure_demo/
    ├── lib/
    │   ├── main.dart
    │   ├── telemetry.dart
    │   ├── token_store.dart
    │   └── firebase_options.dart
    ├── test/
    │   ├── support/fakes.dart
    │   ├── token_store_test.dart
    │   ├── telemetry_redaction_test.dart
    │   └── widget_test.dart
    ├── android/app/src/main/
    │   ├── AndroidManifest.xml
    │   └── res/xml/
    │       ├── data_extraction_rules.xml
    │       └── network_security_config.xml
    ├── README.md
    └── pubspec.yaml
```

## Ringkasan kandidat

| Informasi | Nilai |
|---|---|
| Versi / build | `1.4.0+18` (`versionName 1.4.0`, `versionCode 18`) |
| Versi sebelumnya | `1.3.0+17` (kandidat beta Week 14) |
| Alasan naik versi | Hardening keamanan, sesi demo aman, redaksi telemetry |
| Application ID | `com.example.flutter_ci_demo` |
| Firebase project | `week14-244107020063-4f7ff` |

## Praktikum

### Langkah 1 — Audit baseline

Audit dilakukan pada salinan Week 14 sebelum perubahan:

| Pemeriksaan | Hasil baseline |
|---|---|
| Signer APK release | `C=US, O=Android, CN=Android Debug` (SHA-256 `b241f22e...`) |
| Manifest `application` | Tidak ada `allowBackup`, `usesCleartextTraffic`, `networkSecurityConfig`, `dataExtractionRules` |
| Telemetry | Exception dikirim mentah ke Crashlytics; tidak ada redaksi |
| Token/sesi | Belum ada penyimpanan token maupun alur sesi |
| Build release | Tanpa `--obfuscate` dan tanpa `split-debug-info` |
| Grep rahasia | Tidak ada kredensial hardcoded pada source baseline |
| Dependensi usang | `material_ui` 1.11.1 → 1.14.0, `cupertino_icons` 1.0.9 → 2.0.0, dll. |

### Langkah 2 — Threat model

`docs/threat-model.md` memetakan 6 aset (token sesi, data pribadi log, integritas artefak,
data lokal, lalu lintas jaringan, kode/simbol) dan 10 ancaman dengan skala
Kemungkinan × Dampak, kontrol, pemetaan OWASP Mobile Top 10 (2024), serta sisa risiko.
Risiko awal tertinggi: kebocoran data sensitif ke Crashlytics (T1), signing debug (T2),
dan penyimpanan token (T6).

### Langkah 3 — Security review dan hardening

Enam temuan `SEC-001`–`SEC-006` (3 High, 3 Medium) didokumentasikan lengkap dengan
ID/Temuan/Bukti/Dampak/Kemungkinan/Severity/Mitigasi/Status di
[`docs/security-review.md`](./docs/security-review.md).

| ID | Temuan | Hardening | Status |
|---|---|---|---|
| SEC-001 | Exception sensitif terkirim ke Crashlytics | `SanitizingTelemetry`, `redactSensitive`, handler global disanitasi | Selesai |
| SEC-002 | Release memakai debug signing | `key.properties` lokal (di-ignore) + keystore di luar repo; fallback `null` | Selesai lokal |
| SEC-003 | Backup cloud/transfer aktif | `allowBackup=false`, `fullBackupContent=false`, `dataExtractionRules` | Selesai |
| SEC-004 | Cleartext/network config belum eksplisit | `usesCleartextTraffic=false`, `network_security_config.xml` (system CA) | Selesai |
| SEC-005 | Release tanpa obfuscation/simbol terpisah | `--obfuscate --split-debug-info=build/symbols` | Selesai (warning DWARF) |
| SEC-006 | Belum ada secure token storage/sesi | `flutter_secure_storage 11.2.0`, `TokenStore`/`SecureTokenStore`, token runtime acak, logout menghapus | Selesai |

Bukti sebelum/sesudah (kode baseline vs hardened, output `aapt2`/`apksigner`, checksum,
test, dan `run-as`) terinci di `docs/security-review.md`.

### Langkah 4 — Test dan verifikasi

| Pemeriksaan | Hasil |
|---|---|
| `dart format --output=none --set-exit-if-changed lib test` | 8 file, 0 berubah |
| `flutter analyze --fatal-infos` | `No issues found!` |
| `flutter test` | **14/14 lulus** |

Rincian test:

- `test/token_store_test.dart` (4): `save` menyimpan pasangan token, menimpa token lama,
  `clear` (logout) menghapus access+refresh, kontrak `TokenStore` kompatibel dengan
  `SecureTokenStore`.
- `test/telemetry_redaction_test.dart` (4): redaksi bearer+email, JWT+key-value sensitif,
  error biasa tidak berubah, `SanitizingTelemetry` tidak meneruskan token/email mentah dan
  mengembalikan `SanitizedTelemetryError`.
- `test/widget_test.dart` (6, regresi + fitur): counter tetap berfungsi, event Analytics
  non-sensitif, error non-fatal, error sensitif tersamarkan + pratinjau, sesi tersimpan dan
  token tidak tampil lalu logout menghapus, serta kegagalan secure storage tidak
  mengaktifkan sesi.

Test memakai fake (`FakeTelemetry`, `FakeTokenStore`, `FailingTokenStore`) sehingga tidak
membutuhkan jaringan, Firebase, atau perangkat.

### Langkah 5 — Build release aman dan verifikasi artefak

```bash
flutter build apk --release --obfuscate --split-debug-info=build/symbols
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols
```

| Artefak | Ukuran | SHA-256 |
|---|---|---|
| `app-release.apk` | 44.281.154 byte | `ca895d3ecd26b208e98861cb313ad28047ebba37fda8cbcd0aa8d1252b959e29` |
| `app-release.aab` | 45.918.967 byte | `4090960f98089b456017337f1b4a9b614e4da70980e38b6c59d559ee2516bfdd` |

| Verifikasi | Hasil |
|---|---|
| Signer APK (`apksigner`) | DN `CN=Week15 Upload Demo, OU=Mobile Course, O=Politeknik Negeri Malang, L=Malang, ST=Jawa Timur, C=ID`; SHA-256 `db854b1bce90927790d7da9c810ac2d291768e9e03c4b5df2005a43565ef773c`; SHA-1 `474d722cda2a81b63e23d26ddf32037349325a86` |
| Signer AAB | DN yang sama (bukan debug key) |
| Manifest release (`aapt2`) | `label="Secure Demo Week 15"`, `allowBackup=false`, `fullBackupContent=false`, `usesCleartextTraffic=false`, `networkSecurityConfig=@0x7f100001`, `dataExtractionRules=@0x7f100000`, `versionCode=18`, `versionName=1.4.0` |
| Resource XML | `xml/data_extraction_rules` dan `xml/network_security_config` terkemas |
| Simbol terpisah | `app.android-arm.symbols` 1.502.704 B, `app.android-arm64.symbols` 1.781.272 B, `app.android-x64.symbols` 1.779.720 B |
| Rahasia di repo | `android/key.properties`, `*.jks`, `*.keystore`, `*.pem`, `.env*` di-ignore; tidak ada password/keystore di repo |

### Langkah 6 — Uji perangkat dan screenshot

APK release dipasang di emulator `SM S9280` (Android 12/API 32, 720×1280) lalu diuji:

1. **Halaman awal** — `Kandidat aman 1.4.0 (18)`, `Status sesi: tidak ada`.
2. **Masuk sesi demo** — status menjadi `aktif`, SnackBar `Token demo disimpan di secure
   storage`; nilai token tidak tampil di layar.
3. **Uji redaksi log sensitif** — pratinjau menampilkan `[REDACTED_EMAIL]` dan
   `Bearer [REDACTED]`, bukan nilai asli.
4. **Logout dan hapus token** — status kembali `tidak ada`, SnackBar `Sesi demo dihapus dari
   secure storage`.

Pada build debug dengan kode yang sama, verifikasi penyimpanan dilakukan lewat
`adb shell run-as com.example.flutter_ci_demo`: `shared_prefs/FlutterSecureStorage.xml`
berisi key berakhiran `_access_token`/`_refresh_token` dengan nilai ciphertext
(`[CIPHERTEXT]` setelah disanitasi), `grep demo-access-` tidak menemukan plaintext, dan
setelah logout file menjadi `<map />`. Build release tidak bisa `run-as` karena tidak
debuggable, sehingga verifikasinya lewat UI dan screenshot.

**Screenshot 1 — Halaman utama (sesi belum aktif)**

![Screenshot 1: Halaman utama](screenshots/01-secure-home.png)

**Screenshot 2 — Sesi demo aktif, token tidak ditampilkan**

![Screenshot 2: Sesi aktif](screenshots/02-secure-session-active.png)

**Screenshot 3 — Pratinjau redaksi data sensitif**

![Screenshot 3: Pratinjau redaksi](screenshots/03-redaction-preview.png)

**Screenshot 4 — Logout menghapus sesi dari secure storage**

![Screenshot 4: Sesi dihapus](screenshots/04-session-cleared.png)

### Langkah 7 — Risk register dan keputusan

Sisa risiko, keputusan, dan tindak lanjut produksi ada di
[`docs/risk-register.md`](./docs/risk-register.md). Keputusan utama:

- Keystore lokal diterima **hanya untuk demo internal**; produksi wajib Play App Signing
  dan pengelolaan kunci yang aman.
- Certificate pinning Firebase **ditolak** karena rotasi sertifikat pihak ketiga; kontrol
  yang dipakai adalah TLS wajib + system CA.
- `google-services.json`/`firebase_options.dart` **bukan rahasia** dan tidak dihapus;
  perlindungan backend harus lewat Security Rules/App Check.
- Upgrade dependensi besar ditunda agar hasil verifikasi stabil dan dicatat sebagai sisa
  risiko.

## Penggunaan AI

Prompt, konteks tersanitasi, saran AI yang diterima/ditolak, dan verifikasinya tercatat di
[`docs/security-review.md`](./docs/security-review.md#penggunaan-ai). Ringkasnya: AI diminta
me-review kode/konfigurasi yang sudah disanitasi tanpa data nyata. Saran sanitasi telemetry,
secure storage, hardening manifest/jaringan, signing lokal, dan obfuscation **diterima**
setelah diverifikasi dengan format/analyze/test/build/`apksigner`/`aapt2`/`run-as`/UI.
Saran certificate pinning Firebase, menganggap konfigurasi klien Firebase sebagai rahasia,
dan upgrade dependensi buta **ditolak** dengan alasan teknis. Tidak ada kredensial, token
nyata, log produksi, atau data pribadi yang dikirim ke AI.

## Refleksi

- **Nilai threat model sebelum hardening:** memetakan aset dan vektor membuat perbaikan
  terarah — bukan sekadar menambah flag — sehingga prioritas jatuh pada redaksi telemetry,
  signing, dan penyimpanan token (risiko tertinggi).
- **Bukti harus nyata dan bisa direproduksi:** setiap temuan diverifikasi ulang dengan
  perintah yang dapat dijalankan (`flutter test`, `apksigner`, `aapt2`, `run-as`, checksum)
  dan screenshot diambil dari build release final, termasuk memperbaiki screenshot logout
  yang sempat gagal ter-tap sebelum status benar-benar berubah.
- **Batasan yang jujur lebih berguna daripada klaim aman berlebihan:** warning DWARF,
  dependensi usang, permission `AD_ID`, dan sesi mock tanpa backend tetap dicatat sebagai
  sisa risiko dengan keputusan yang jelas.
- **Keamanan adalah trade-off:** pinning yang terdengar “lebih aman” ditolak karena dapat
  memutus layanan Firebase; keputusan diambil berdasarkan konteks teknis, bukan slogan.

## Keterbatasan

- Sesi masih mock lokal; belum ada backend autentikasi, expiry/refresh nyata, atau revocation.
- Keystore demo lokal belum Play App Signing; release tanpa `key.properties` menjadi unsigned.
- Warning DWARF debugging information belum bisa dihilangkan dengan toolchain saat ini.
- Warning AGP `9.1.1`/Kotlin `2.4.10` dan dependensi usang belum diperbarui.
- Tidak ada `FLAG_SECURE`; screenshot dashboard Firebase tidak relevan untuk laporan ini.

## Dokumen dan status Git

- [`docs/threat-model.md`](./docs/threat-model.md)
- [`docs/security-review.md`](./docs/security-review.md)
- [`docs/risk-register.md`](./docs/risk-register.md)
- [`week15_secure_demo/README.md`](./week15_secure_demo/README.md)

Perubahan Week 15 di-commit dengan pesan konvensional:

- `3f88c52` — `feat(week15): hardening keamanan dan sesi aman pada salinan week14`
- `docs(week15): laporan keamanan, hardening, dan perbarui progres`
