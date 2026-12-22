# Risk Register — Secure Demo Week 15

**Nama:** Rifo Anggi Barbara Danuarta · **NIM:** 244107020063 · **Kelas:** TI-3F
**Tanggal:** 22 Desember 2026
**Versi aplikasi:** `week15_secure_demo` `1.4.0+18`

Register ini mencatat sisa risiko setelah hardening Week 15, keputusan yang diambil, dan
tindak lanjut untuk produksi. Skala **Kemungkinan** dan **Dampak**: `Rendah / Sedang / Tinggi`.

## Sisa risiko dan keputusan

| ID | Sisa risiko | Sumber | Kemungkinan | Dampak | Level | Keputusan | Tindak lanjut |
|---|---|---|---|---|---|---|---|
| R-001 | Keystore release (`week15-upload.jks`) adalah kunci demo lokal di luar repo; belum ada Play App Signing, escrow, atau rotasi | SEC-002 | Sedang | Tinggi | **Sedang–Tinggi** | **Terima sementara** untuk demo internal | Untuk produksi: buat upload key terkelola, aktifkan Play App Signing, simpan cadangan kunci di tempat aman, dokumentasikan rotasi |
| R-002 | Bila `android/key.properties` tidak ada, release dibangun **unsigned** (bukan debug-signed) sehingga tidak bisa dipasang/diunggah | SEC-002 | Sedang | Sedang | **Sedang** | **Terima** — perilaku sengaja agar tidak salah tanda tangan | Siapkan signing di CI lewat secret/variabel aman, bukan commit `key.properties`; gagalkan pipeline bila signing tidak tersedia untuk rilis resmi |
| R-003 | Tidak ada certificate pinning untuk domain Firebase/Google | SEC-004 | Rendah | Sedang | **Rendah–Sedang** | **Terima** — pinning pihak ketiga rapuh terhadap rotasi sertifikat | Pantau dokumentasi Firebase; andalkan TLS wajib + system CA; pertimbangkan App Check untuk melindungi backend |
| R-004 | Perangkat dengan root, malware, atau CA pengguna terpasang dapat membaca data/menyadap koneksi | SEC-004, SEC-006 | Rendah | Tinggi | **Sedang** | **Terima** sebagai keterbatasan platform | Untuk produksi: deteksi root opsional, `FLAG_SECURE` pada layar sensitif, kebijakan perangkat terkelola |
| R-005 | Warning Flutter: ELF berisi DWARF debugging information yang belum di-strip meskipun `--obfuscate` | SEC-005 | Sedang | Rendah–Sedang | **Rendah–Sedang** | **Terima sementara** — `flutter build apk -h` tidak menyediakan `--strip` di toolchain ini | Periksa ulang saat update Flutter/toolchain; pastikan simbol `build/symbols` tidak pernah dipublikasikan/di-commit |
| R-006 | Permission `AD_ID` dan `ACCESS_ADSERVICES_*` dari Firebase Analytics meningkatkan pengumpulan metadata perangkat | SEC-001, T7 | Sedang | Rendah–Sedang | **Rendah–Sedang** | **Terima** untuk demo internal | Untuk produksi: evaluasi kebutuhan Analytics/AD_ID, tambah kebijakan privasi dan persetujuan pengguna, atau ganti ke telemetry tanpa ID iklan |
| R-007 | Sesi masih mock lokal: tidak ada backend autentikasi, masa berlaku token, refresh, atau revocation nyata | SEC-006 | Sedang | Tinggi | **Sedang–Tinggi** | **Terima** untuk demo | Implementasikan autentikasi nyata, token berumur pendek, rotasi refresh, dan revocation di server sebelum produksi |
| R-008 | Layar tidak memakai `FLAG_SECURE` sehingga screenshot/screen recording diizinkan | T9 | Rendah | Sedang | **Rendah** | **Terima** untuk demo | Aktifkan `FLAG_SECURE` pada layar yang menampilkan data sensitif di produksi |
| R-009 | Dependensi usang: `material_ui` 1.11.1 (tersedia 1.14.0), `cupertino_icons` 1.0.9 (tersedia 2.0.0), `cupertino_ui` 1.1.7 (1.1.8), `material_color_utilities` 0.13.0 (0.13.1) | SEC-005/T8 | Sedang | Sedang | **Sedang** | **Terima sementara** — `pubspec.lock` terkunci dan build/test lulus | Jadwalkan upgrade minor `material_ui` ke 1.14.0 dan tinjau major `cupertino_icons`; jalankan ulang format/analyze/test setelah upgrade |
| R-010 | Data telemetry (Analytics/Crashlytics) dikirim ke layanan Firebase pihak ketiga | SEC-001, T7 | Sedang | Sedang | **Sedang** | **Terima** untuk demo internal dengan minimalisasi data | Pastikan redaksi tetap berlaku untuk semua jalur error; dokumentasikan data yang dikirim; siapkan pemberitahuan privasi untuk produksi |
| R-011 | Warning dukungan AGP `9.1.1` dan Kotlin `2.4.10` yang akan di-drop Flutter | Build toolchain | Sedang | Rendah | **Rendah–Sedang** | **Terima sementara** | Naikkan ke AGP ≥ 9.3.1 dan Kotlin ≥ 2.4.20 saat tersedia/stabil, lalu verifikasi build ulang |
| R-012 | Kode dan saran AI berpotensi keliru atau menambah kerentanan | Proses pengembangan | Rendah | Sedang | **Rendah–Sedang** | **Mitigasi** — semua saran diverifikasi | Pertahankan tinjauan manual, test, analyze, dan pemeriksaan artefak untuk setiap perubahan berbantuan AI |

## Keputusan risiko utama

1. **Terima sisa risiko signing untuk demo internal.** Kunci lokal sudah cukup untuk
   memastikan APK/AAB tidak lagi memakai debug key dan dapat diverifikasi dengan
   `apksigner`. Kunci ini bukan kunci produksi dan tidak boleh dipakai untuk publikasi Play
   Store. Tidak ada password/isi keystore yang disimpan di repo atau laporan.
2. **Tolak certificate pinning Firebase.** Pinning pada domain yang sertifikatnya dikelola
   Google berisiko membuat aplikasi gagal terhubung saat rotasi. Mitigasi yang dipilih
   adalah `cleartextTrafficPermitted=false` dan trust anchor sistem.
3. **Tolak penghapusan `google-services.json`/`firebase_options.dart`.** Keduanya konfigurasi
   klien, bukan rahasia. Melindungi backend Firebase harus lewat Security Rules/App Check,
   bukan menganggap `apiKey` Firebase sebagai secret.
4. **Tunda upgrade dependensi besar.** `material_ui` dan `cupertino_icons` tidak di-upgrade
   buta pada demo ini agar hasil verifikasi tetap stabil; risiko dicatat dan dijadwalkan.
5. **Batasi lingkup.** Tidak ada pemindaian layanan pihak ketiga, tidak ada penggunaan data
   pribadi/produksi nyata, dan semua bukti (test, build, screenshot, `run-as`) berasal dari
   aplikasi dan emulator sendiri.

## Kriteria rilis / kesiapan produksi

Sebelum aplikasi dianggap siap produksi, minimal hal berikut harus selesai:

- [ ] Upload key produksi dikelola aman + Play App Signing aktif.
- [ ] Autentikasi backend nyata, token berumur pendek, rotasi refresh, dan revocation.
- [ ] Pemberitahuan privasi/consent dan evaluasi permission `AD_ID`.
- [ ] Upgrade dependensi dan toolchain (AGP/Kotlin) yang tertunda.
- [ ] `FLAG_SECURE` untuk layar sensitif dan kebijakan perangkat terkelola bila perlu.
- [ ] Verifikasi simbol debug (`build/symbols`) tidak pernah terunggah ke repo/artefak publik.
- [ ] Audit ulang threat model untuk fitur baru.

## Riwayat tinjauan

| Tanggal | Versi | Catatan |
|---|---|---|
| 22 Desember 2026 | 1.4.0+18 | Register awal setelah hardening dan verifikasi Week 15 |
