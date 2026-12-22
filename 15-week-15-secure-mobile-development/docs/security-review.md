# Security Review & Hardening — Week 15

**Nama:** Rifo Anggi Barbara Danuarta · **NIM:** 244107020063 · **Kelas:** TI-3F
**Tanggal:** 22 Desember 2026
**Target review:** salinan `week14_beta_demo` → `week15_secure_demo` (`1.4.0+18`)
**Lingkup:** source code Dart, konfigurasi Android/Gradle, artefak APK/AAB, dan perilaku
aplikasi di emulator `SM S9280` Android 12 (API 32) milik sendiri.

Review ini hanya menguji aplikasi sendiri. Tidak ada pemindaian layanan pihak ketiga, tidak
ada data pribadi/produksi nyata, dan tidak ada kredensial, token, password, atau keystore
yang ditulis di laporan ini.

## Metode review

1. **Audit baseline** pada salinan Week 14 sebelum perubahan: manifest hasil decode `aapt2`,
   signer `apksigner`, grep rahasia pada source/artefak, `flutter pub outdated`, dan inspeksi
   `lib/telemetry.dart` serta `lib/main.dart`.
2. **Threat modeling** aset dan ancaman (lihat [`threat-model.md`](./threat-model.md)).
3. **Hardening** pada penyimpanan token, redaksi log, backup, jaringan, signing, dan build.
4. **Verifikasi** dengan format, analyze, unit/widget test, checksum artefak, pemeriksaan
   signer/manifest, `run-as` pada build debug (hanya build debug yang debuggable), dan uji UI
   build release di emulator.

## Ringkasan baseline (sebelum hardening)

| Pemeriksaan | Hasil baseline Week 14 |
|---|---|
| Signer APK release | `C=US, O=Android, CN=Android Debug`; SHA-256 `b241f22ed6d101b30d2dc84be73cf280e985e5cc841806978ce10787294af8a0` (debug key) |
| Manifest `application` | Tidak ada `allowBackup`, `usesCleartextTraffic`, `networkSecurityConfig`, `dataExtractionRules`, maupun `debuggable` |
| Permission | `ACCESS_NETWORK_STATE`, `INTERNET`, `WAKE_LOCK`, `AD_ID`, `ACCESS_ADSERVICES_ATTRIBUTION`, `ACCESS_ADSERVICES_AD_ID`, `BIND_GET_INSTALL_REFERRER_SERVICE` |
| Grep rahasia | Tidak ada kredensial/token hardcoded pada source baseline |
| Telemetry | `installCrashHandlers` mengirim exception apa adanya; `BetaTelemetry.recordNonFatal` tanpa redaksi |
| Token/sesi | Belum ada penyimpanan token maupun alur sesi aman |
| Build release | `flutter build apk --release` / `appbundle --release` tanpa `--obfuscate` dan tanpa pemisahan simbol debug |
| Dependensi usang | `material_ui` 1.11.1 → 1.14.0, `cupertino_icons` 1.0.9 → 2.0.0, `cupertino_ui` 1.1.7 → 1.1.8, `material_color_utilities` 0.13.0 → 0.13.1 |

## Temuan

Format tiap temuan: ID, Temuan, Bukti, Dampak, Kemungkinan, Severity, Mitigasi, Status.

### SEC-001 — Exception mentah berisi data sensitif dikirim ke Crashlytics

- **ID:** SEC-001
- **Temuan:** Error dan crash dikirim ke Crashlytics tanpa penyaringan, sehingga email,
  bearer token, JWT, atau pasangan key-value sensitif dapat ikut masuk ke layanan monitoring.
- **Bukti (sebelum):** `lib/telemetry.dart` Week 14 memakai
  `FlutterError.onError = crashlytics.recordFlutterFatalError;` dan
  `crashlytics.recordError(error, stack, fatal: true);` tanpa transformasi apa pun;
  `FirebaseBetaTelemetry.recordNonFatal` langsung meneruskan `error` ke `recordError`.
  Tidak ada fungsi redaksi di source baseline.
- **Bukti (sesudah):** `lib/telemetry.dart` menambahkan `SanitizingTelemetry`,
  `SanitizedTelemetryError`, `redactSensitive()` (pola bearer, JWT, key-value
  `token/password/secret/api_key`, email), `sanitizeTelemetryError()`, serta handler global
  yang membungkus `FlutterErrorDetails` dan `PlatformDispatcher.instance.onError`.
  `main()` menjalankan `SanitizingTelemetry(FirebaseBetaTelemetry())`.
  Test `test/telemetry_redaction_test.dart` (4 test) dan widget test
  `error sensitif dikirim dalam bentuk tersamarkan` lulus; pratinjau di layar
  `Pratinjau redaksi: Permintaan gagal untuk [REDACTED_EMAIL] dengan Authorization: Bearer [REDACTED]`
  terlihat pada `screenshots/03-redaction-preview.png`.
- **Dampak:** Tinggi — kebocoran kredensial/PII ke layanan monitoring dan riwayat error.
- **Kemungkinan:** Sedang — error yang memuat header/email mudah muncul pada aplikasi nyata.
- **Severity:** **High**
- **Mitigasi:** Decorator `SanitizingTelemetry` untuk semua jalur non-fatal, pembungkus
  global handler fatal/non-fatal, unit test redaksi, dan widget test bukti error tersamarkan.
- **Status:** **Selesai (Fixed)**

### SEC-002 — Artefak release ditandatangani debug key

- **ID:** SEC-002
- **Temuan:** APK/AAB release Week 14 ditandatangani debug keystore (`CN=Android Debug`),
  sehingga tidak layak untuk distribusi tepercaya dan berisiko ditolak/berkonflik saat update.
- **Bukti (sebelum):** `apksigner verify --print-certs` pada APK release Week 14 menunjukkan
  `C=US, O=Android, CN=Android Debug` dengan SHA-256
  `b241f22ed6d101b30d2dc84be73cf280e985e5cc841806978ce10787294af8a0`. Template
  `android/app/build.gradle.kts` memakai `signingConfig = signingConfigs.getByName("debug")`.
- **Bukti (sesudah):** `android/app/build.gradle.kts` membaca `android/key.properties`
  (file lokal, di-ignore) dan hanya membuat `signingConfigs.release` bila file ada; bila tidak
  ada, `signingConfig = null` sehingga release tidak pernah ditandatangani debug key.
  Keystore lokal berada di luar repo (`%USERPROFILE%\keystores\week15-upload.jks`,
  password dibuat acak dan tidak dicatat di repo/laporan). `apksigner` pada APK release baru:
  DN `CN=Week15 Upload Demo, OU=Mobile Course, O=Politeknik Negeri Malang, L=Malang,
  ST=Jawa Timur, C=ID`; SHA-256
  `db854b1bce90927790d7da9c810ac2d291768e9e03c4b5df2005a43565ef773c`;
  SHA-1 `474d722cda2a81b63e23d26ddf32037349325a86`;
  MD5 `5aa82d8139e7b3b59c9a162a24bdccdb`. AAB release ditandatangani DN yang sama.
  `git check-ignore` mengonfirmasi `android/key.properties` diabaikan oleh
  `android/.gitignore:12`.
- **Dampak:** Tinggi — integritas/keaslian rilis tidak terjamin, update dapat konflik,
  dan publikasi resmi ditolak.
- **Kemungkinan:** Tinggi — template Flutter secara default memakai debug signing untuk release.
- **Severity:** **High**
- **Mitigasi:** Signing release dari `key.properties` lokal, fallback `null` (bukan debug),
  `.gitignore` untuk `key.properties`, `*.jks`, `*.keystore`, `*.pem`, `.env*`, dan keystore
  disimpan di luar direktori repo.
- **Status:** **Selesai lokal (Fixed)** — untuk Play Store produksi tetap perlu Play App
  Signing/upload key yang dikelola terpisah (lihat risk register).

### SEC-003 — Backup cloud/device transfer aktif secara default

- **ID:** SEC-003
- **Temuan:** Manifest baseline tidak menonaktifkan backup; Android mengizinkan backup cloud
  dan device transfer secara default, sehingga data lokal dapat tersalin keluar perangkat.
- **Bukti (sebelum):** `aapt2 dump xmltree` pada APK Week 14 tidak menemukan atribut
  `allowBackup`, `fullBackupContent`, maupun `dataExtractionRules`.
- **Bukti (sesudah):** `android/app/src/main/AndroidManifest.xml` menambahkan
  `android:allowBackup="false"`, `android:fullBackupContent="false"`,
  `android:dataExtractionRules="@xml/data_extraction_rules"`. File
  `res/xml/data_extraction_rules.xml` mengecualikan domain `root`, `file`, `database`,
  `sharedpref`, dan `external` untuk `<cloud-backup>` dan `<device-transfer>`.
  `aapt2` pada APK final mengonfirmasi `allowBackup=false`, `fullBackupContent=false`,
  `dataExtractionRules=@0x7f100000` (resource `xml/data_extraction_rules`).
- **Dampak:** Sedang — data lokal/preferensi dapat diekstrak lewat backup atau transfer.
- **Kemungkinan:** Sedang — default backup aktif pada banyak perangkat Android.
- **Severity:** **Medium**
- **Mitigasi:** Backup dimatikan di manifest dan aturan ekstraksi data mengecualikan seluruh
  domain penyimpanan aplikasi.
- **Status:** **Selesai (Fixed)**

### SEC-004 — Cleartext dan konfigurasi keamanan jaringan tidak eksplisit

- **ID:** SEC-004
- **Temuan:** Baseline tidak menetapkan `usesCleartextTraffic=false` maupun
  `networkSecurityConfig`, sehingga perilaku cleartext bergantung pada default platform/versi
  dan tidak ada kebijakan trust anchor yang eksplisit.
- **Bukti (sebelum):** Manifest APK Week 14 tidak memuat `usesCleartextTraffic`,
  `networkSecurityConfig`, atau resource `network_security_config`.
- **Bukti (sesudah):** Manifest menambahkan `android:usesCleartextTraffic="false"` dan
  `android:networkSecurityConfig="@xml/network_security_config"`; file
  `res/xml/network_security_config.xml` memakai `<base-config cleartextTrafficPermitted="false">`
  dengan trust anchor hanya `<certificates src="system" />`. `aapt2` pada APK final
  mengonfirmasi `usesCleartextTraffic=false` dan `networkSecurityConfig=@0x7f100001`.
- **Dampak:** Sedang — data jaringan dapat terkirim tanpa enkripsi bila ada pemanggilan HTTP.
- **Kemungkinan:** Rendah — semua layanan utama memakai HTTPS, tetapi konfigurasi belum tegas.
- **Severity:** **Medium** (defense-in-depth)
- **Mitigasi:** Tolak cleartext secara global dan batasi trust anchor ke CA sistem.
  Certificate pinning sengaja tidak dipasang untuk domain Firebase/Google karena sertifikat
  pihak ketiga dapat berotasi; pinning yang salah berisiko memutus layanan.
- **Status:** **Selesai (Fixed)**

### SEC-005 — Release tidak di-obfuscate dan simbol debug tidak dipisahkan

- **ID:** SEC-005
- **Temuan:** Build release Week 14 tidak memakai `--obfuscate` maupun
  `--split-debug-info`, sehingga nama simbol Dart mudah dibaca saat reverse engineering dan
  tidak ada simbol terpisah untuk analisis crash.
- **Bukti (sebelum):** Perintah build Week 14 hanya `flutter build apk --release` dan
  `flutter build appbundle --release`; tidak ada folder `build/symbols` maupun flag obfuscate
  pada dokumentasi/perintah build.
- **Bukti (sesudah):** Build final memakai
  `flutter build apk --release --obfuscate --split-debug-info=build/symbols` dan
  `flutter build appbundle --release --obfuscate --split-debug-info=build/symbols`.
  Simbol terpisah: `app.android-arm.symbols` 1.502.704 byte,
  `app.android-arm64.symbols` 1.781.272 byte, `app.android-x64.symbols` 1.779.720 byte.
  Folder `build/` di-ignore oleh `.gitignore:33`.
  Catatan jujur: Flutter masih mengeluarkan warning
  *“The generated ELF library contains unobfuscated DWARF debugging information. To avoid
  this, use --strip to remove it.”*; `flutter build apk -h` tidak menampilkan flag `--strip`
  di toolchain ini, sehingga warning dicatat sebagai sisa risiko.
- **Dampak:** Sedang — mempermudah analisis kode dan pemahaman alur internal aplikasi.
- **Kemungkinan:** Sedang — APK dapat diunduh/diekstrak siapa pun yang memegangnya.
- **Severity:** **Medium**
- **Mitigasi:** Obfuscation Dart, pemisahan simbol debug ke `build/symbols`, dan memastikan
  `build/` tidak ikut repo.
- **Status:** **Selesai dengan catatan (Fixed, residual DWARF warning)**

### SEC-006 — Belum ada penyimpanan token aman dan siklus sesi

- **ID:** SEC-006
- **Temuan:** Demo Week 14 belum memiliki mekanisme penyimpanan token; bila fitur sesi
  ditambahkan tanpa kontrol, token berisiko disimpan di `SharedPreferences`/file plaintext
  atau ditampilkan di UI/log.
- **Bukti (sebelum):** Tidak ada `TokenStore`, tidak ada pemakaian `flutter_secure_storage`,
  dan tidak ada dependensi secure storage di `pubspec.yaml` Week 14.
- **Bukti (sesudah):** `pubspec.yaml` menambahkan `flutter_secure_storage: ^11.2.0`.
  `lib/token_store.dart` mendefinisikan `TokenStore` dan `SecureTokenStore` (key
  `access_token` dan `refresh_token`, operasi `save`/`readAccess`/`clear`).
  `lib/main.dart` membuat token demo acak saat runtime dengan `Random.secure()` +
  `base64Url` (bukan konstanta hardcoded), menyimpan saat *Masuk sesi demo*, menghapus saat
  *Logout dan hapus token*, tidak menampilkan nilai token, dan tidak mengaktifkan sesi bila
  secure storage gagal.
  Bukti perangkat pada build debug dengan kode yang sama:
  `adb shell run-as com.example.flutter_ci_demo ls shared_prefs` menampilkan
  `FlutterSecureKeyStorage.xml` dan `FlutterSecureStorage.xml` (469 byte);
  isi XML yang disanitasi menunjukkan key berakhiran `_access_token`/`_refresh_token`
  dengan nilai `[CIPHERTEXT]`, dan `grep demo-access-` tidak menemukan plaintext.
  Setelah logout, `FlutterSecureStorage.xml` menjadi `<map />` dan UI menampilkan
  `Status sesi: tidak ada` (lihat `screenshots/04-session-cleared.png`).
  Release tidak dapat di-`run-as` karena tidak debuggable; verifikasi perilaku release
  dilakukan lewat UI (`screenshots/02-secure-session-active.png` dan
  `screenshots/04-session-cleared.png`).
  Test: `test/token_store_test.dart` (4 test) dan 2 widget test sesi lulus.
- **Dampak:** Tinggi — token sesi dapat dicuri dari penyimpanan lokal atau log.
- **Kemungkinan:** Sedang — risiko meningkat saat fitur login nyata ditambahkan.
- **Severity:** **High**
- **Mitigasi:** Secure storage Android Keystore, abstraksi `TokenStore` agar mudah diuji,
  token runtime acak, tidak ditampilkan/dilog, logout menghapus access+refresh, kegagalan
  storage tidak mengaktifkan sesi, serta test positif/negatif.
- **Status:** **Selesai (Fixed)** — sesi masih mock lokal tanpa backend/revocation nyata.

## Ringkasan temuan

| ID | Temuan | Severity | Status |
|---|---|---|---|
| SEC-001 | Exception sensitif terkirim ke Crashlytics | High | Selesai |
| SEC-002 | Release ditandatangani debug key | High | Selesai lokal |
| SEC-003 | Backup cloud/transfer aktif | Medium | Selesai |
| SEC-004 | Cleartext/network config belum eksplisit | Medium | Selesai |
| SEC-005 | Release tanpa obfuscation & pemisahan simbol | Medium | Selesai (warning DWARF) |
| SEC-006 | Tidak ada secure token storage/sesi | High | Selesai (mock) |

## Bukti verifikasi akhir

| Pemeriksaan | Perintah | Hasil |
|---|---|---|
| Format | `dart format --output=none --set-exit-if-changed lib test` | 8 file, 0 berubah |
| Analyze | `flutter analyze --fatal-infos` | `No issues found!` |
| Test | `flutter test` | 14/14 lulus (4 token store, 4 redaksi, 6 widget) |
| APK release | `flutter build apk --release --obfuscate --split-debug-info=build/symbols` | `app-release.apk` 44.281.154 byte |
| AAB release | `flutter build appbundle --release --obfuscate --split-debug-info=build/symbols` | `app-release.aab` 45.918.967 byte |
| Checksum APK | `sha256sum build/app/outputs/flutter-apk/app-release.apk` | `ca895d3ecd26b208e98861cb313ad28047ebba37fda8cbcd0aa8d1252b959e29` |
| Checksum AAB | `sha256sum build/app/outputs/bundle/release/app-release.aab` | `4090960f98089b456017337f1b4a9b614e4da70980e38b6c59d559ee2516bfdd` |
| Signer APK | `apksigner verify --print-certs ...apk` | DN `CN=Week15 Upload Demo, ...`; SHA-256 `db854b1bce90927790d7da9c810ac2d291768e9e03c4b5df2005a43565ef773c` |
| Manifest release | `aapt2 dump xmltree ...apk --file AndroidManifest.xml` | `label="Secure Demo Week 15"`, `allowBackup=false`, `fullBackupContent=false`, `usesCleartextTraffic=false`, `networkSecurityConfig=@0x7f100001`, `dataExtractionRules=@0x7f100000`, `versionCode=18`, `versionName=1.4.0` |
| Resource XML | `aapt2 dump resources ...apk` | `xml/data_extraction_rules` dan `xml/network_security_config` terkemas |
| Alur release di emulator | `adb install` + uji tombol pada `SM S9280` API 32 | Sesi aktif, pratinjau redaksi, logout menghapus; screenshot 01–04 |

### Bukti UI perangkat (release build)

| Langkah | Hasil |
|---|---|
| Buka aplikasi | `Status sesi: tidak ada`, `Kandidat aman 1.4.0 (18)` (`01-secure-home.png`) |
| Tekan *Masuk sesi demo* | `Status sesi: aktif`, SnackBar `Token demo disimpan di secure storage`; token tidak tampil (`02-secure-session-active.png`) |
| Tekan *Uji redaksi log sensitif* | `Pratinjau redaksi: Permintaan gagal untuk [REDACTED_EMAIL] dengan Authorization: Bearer [REDACTED]`, SnackBar `Error uji terkirim dengan data sensitif tersamarkan` (`03-redaction-preview.png`) |
| Tekan *Logout dan hapus token* | `Status sesi: tidak ada`, SnackBar `Sesi demo dihapus dari secure storage` (`04-session-cleared.png`) |

## Penggunaan AI

### Prompt yang dipakai

> “Saya membuat demo Flutter Week 15 (secure mobile development) dari salinan demo Week 14
> dengan Firebase Analytics, Crashlytics, dan Android release. Bantu review kode dan
> konfigurasi yang sudah disanitasi ini: temukan risiko keamanan, usulkan hardening yang
> proporsional untuk aplikasi demo internal, dan sarankan test/verifikasi yang bisa saya
> jalankan sendiri. Jangan meminta data produksi, token nyata, atau kredensial; konteks di
> bawah sudah memakai data sintetis.”

### Konteks yang dikirim ke AI (sudah disanitasi)

- Nama paket/versi dan struktur file (`lib/main.dart`, `lib/telemetry.dart`,
  `android/app/src/main/AndroidManifest.xml`, `android/app/build.gradle.kts`, `pubspec.yaml`).
- Potongan `lib/telemetry.dart` tanpa data nyata; contoh error sintetis
  `Permintaan gagal untuk uji@example.com dengan Authorization: Bearer demo-rahasia-123`
  (bukan kredensial asli).
- Ringkasan manifest/Gradle tanpa nilai password, tanpa isi keystore, dan tanpa isi
  `key.properties`.
- Tidak ada token pengguna nyata, email pribadi, ID perangkat, log produksi, atau rahasia
  yang dikirim ke AI.

### Temuan/saran AI dan keputusan

| Saran AI | Keputusan | Alasan dan verifikasi |
|---|---|---|
| Tambahkan decorator sanitasi sebelum Crashlytics dan sanitasi handler global | **Diterima** | Diterapkan di `SanitizingTelemetry`, `redactSensitive`, `installCrashHandlers`; diverifikasi 4 unit test + 1 widget test redaksi |
| Simpan token dengan `flutter_secure_storage` dan abstraksi `TokenStore` | **Diterima** | Diterapkan `SecureTokenStore`, `FakeTokenStore`, `FailingTokenStore`; diverifikasi 4 test token store, 2 widget test sesi, dan bukti `run-as` ciphertext |
| Matikan backup dan cleartext di manifest + network security config | **Diterima** | Diterapkan `allowBackup=false`, `fullBackupContent=false`, `dataExtractionRules`, `usesCleartextTraffic=false`, `network_security_config.xml`; diverifikasi `aapt2` |
| Gunakan release signing dari `key.properties` yang di-ignore dan keystore di luar repo | **Diterima** | Diterapkan di `build.gradle.kts`; fallback `null` agar tidak memakai debug signing; diverifikasi `apksigner` |
| Build release dengan `--obfuscate --split-debug-info` | **Diterima** | Diterapkan pada build APK/AAB; diverifikasi simbol terpisah dan checksum; warning DWARF dicatat |
| Pasang certificate pinning untuk domain Firebase/Google | **Ditolak** | Domain pihak ketiga merotasi sertifikat; pinning yang salah memutus Analytics/Crashlytics. Kontrol yang dipakai: TLS wajib + system CA |
| Anggap `google-services.json`/`firebase_options.dart` sebagai rahasia dan hapus/rotasi `apiKey` | **Ditolak** | Ini konfigurasi klien Firebase, bukan secret; keamanan Firebase bergantung pada Security Rules/App Check. Menghapusnya merusak inisialisasi SDK |
| Upgrade otomatis semua dependensi ke versi major terbaru | **Ditolak** | Upgrade besar tanpa rencana dapat memutus API/demo; dicatat sebagai sisa risiko dan dipantau lewat `flutter pub outdated` |

### Verifikasi saran AI

Semua perubahan yang diterapkan diverifikasi dengan `dart format`, `flutter analyze
--fatal-infos` (No issues found), `flutter test` (14/14 lulus), build APK/AAB dengan
checksum, pemeriksaan signer/manifest dengan `apksigner`/`aapt2`, uji `run-as` pada build
debug, dan uji UI build release di emulator. Keputusan akhir diambil berdasarkan bukti
tersebut, bukan klaim AI.

## Kesimpulan review

Enam temuan (3 High, 3 Medium) telah dimitigasi dan diverifikasi. Tidak ada temuan kritis
yang terbuka pada lingkup demo internal. Sisa risiko utama adalah keystore demo lokal,
tidak adanya pinning untuk layanan pihak ketiga, warning DWARF, dependensi usang, dan sesi
mock tanpa backend; semuanya dicatat dengan keputusan dan tindak lanjut di
[`risk-register.md`](./risk-register.md).
