# Week 13 — CI/CD dan Otomatisasi

**Nama:** Rifo Anggi Barbara Danuarta · **NIM:** 244107020063 · **Kelas:** TI-3F

CI/CD diterapkan pada project demo baru di folder ini. Folder Week 5, 7, 9, 10, 11, dan 12
tidak diubah, tidak di-format, tidak di-test, dan tidak di-commit. Satu-satunya file baru di
luar Week 13 adalah workflow aktif di root repository: `.github/workflows/flutter-ci.yml`.

## Struktur

Struktur mengikuti Week 1 §5 dan codelab Week 13:

```
13-week-13-ci-cd-automation/
├── README.md
├── .github/
│   └── workflows/
│       └── flutter-ci.yml
├── workflows/
│   ├── flutter-ci.yml
│   └── flutter_ci_demo/
└── screenshots/
```

`.github/workflows/flutter-ci.yml` di dalam Week 13 dan `workflows/flutter-ci.yml` adalah
salinan dokumentasi. File yang benar-benar dijalankan GitHub adalah
`.github/workflows/flutter-ci.yml` di root repository, karena GitHub hanya membaca workflow
dari root. Keduanya berisi YAML yang sama.

## Praktikum — Pipeline Flutter CI

### Langkah 1 — Event dan permission

Workflow `Flutter CI` berjalan pada `push` dan `pull_request` ke `main`, serta bisa dipicu
manual lewat `workflow_dispatch`. Permission dibatasi `contents: read`, dan `concurrency`
membatalkan run lama pada ref yang sama.

```yaml
on:
  push:
    branches: [main]
  pull_request:
    branches: [main]
  workflow_dispatch:

permissions:
  contents: read
```

### Langkah 2 — Pemeriksaan otomatis

Job `test-and-build` berjalan di `ubuntu-latest` dengan working-directory
`13-week-13-ci-cd-automation/workflows/flutter_ci_demo`.

| Step | Perintah | Tujuan |
|---|---|---|
| 1 | `actions/checkout@v4` | Mengambil source code |
| 2 | `subosito/flutter-action@v2` | Menyiapkan Flutter stable |
| 3 | `flutter pub get` | Menginstall dependency |
| 4 | `dart format --output=none --set-exit-if-changed .` | Menolak kode yang belum terformat |
| 5 | `flutter analyze --fatal-infos` | Menolak warning/info statis |
| 6 | `flutter test --coverage` | Menjalankan test dan menghasilkan coverage |
| 7 | `flutter build apk --release` | Membuat APK |
| 8 | `flutter build appbundle --release` | Membuat AAB |
| 9 | `actions/upload-artifact@v4` | Menyimpan APK/AAB sebagai artefak |

Verifikasi lokal sebelum push: format **0 changed**, analyze **No issues found**, test **1/1 lulus**.

**Screenshot 2 — Isi workflow di GitHub**

![Screenshot 2: File workflow](screenshots/02-workflow-file.png)

### Langkah 3 — Build dan artefak

Run pertama gagal di `flutter analyze`: Flutter 3.50 di runner menandai
`package:flutter/material.dart` sebagai deprecated. Perbaikan: project demo dimigrasikan ke
`package:material_ui/material_ui.dart` dan dependency `material_ui` ditambahkan.

Run kedua gagal di `flutter build apk`: AGP `9.1.0` di bawah minimum Flutter `9.1.1`.
Perbaikan: `android/settings.gradle.kts` naik ke AGP `9.1.1` dan
`android/gradle/wrapper/gradle-wrapper.properties` naik ke Gradle `9.5.0`.

Run ketiga **berhasil**:

| Informasi | Nilai |
|---|---|
| Run | `Flutter CI #3` |
| Commit | `c1d8f9b` |
| Status | Success |
| Durasi | 4m 56s |
| Artefak | `android-builds` — 61,5 MB |
| Digest | `sha256:bc04de90cfb001282d699d1d5acbde88b36fc5ad6a29f1f7d21a3e4476b9df83` |
| Retensi | 7 hari |

[Buka run di GitHub](https://github.com/Xyrfo/244107020063-mobile-course/actions/runs/46103711547)

**Screenshot 1 — Run #3 sukses dengan artefak `android-builds`**

![Screenshot 1: Hasil run CI](screenshots/01-workflow-success.png)

Build sukses belum berarti siap rilis. Signing, izin aplikasi, dan uji perangkat masih perlu
ditinjau manual. Workflow ini **tidak** mengunggah ke Play Store.

### Langkah 4 — Versi dan keamanan

`pubspec.yaml` demo memakai versi `1.2.0+16`: `1.2.0` sebagai versi aplikasi dan `16` sebagai
build number. Versi berikutnya sebaiknya `1.2.1+17` untuk patch, atau `1.3.0+17` untuk fitur
kompatibel. Tag `v1.2.0` belum dibuat, jadi tidak diklaim sudah ada.

- Token, password, dan keystore tidak disimpan di repository.
- `permissions: contents: read` sudah minimum untuk job ini.
- `--dart-define` tidak dipakai untuk secret karena nilainya bisa diekstrak dari klien.
- Pull request dari fork tidak mendapat akses GitHub Secrets repository.
- Tersisa warning `Node.js 20 is deprecated` dari `actions/checkout@v4` dan
  `actions/upload-artifact@v4`; warning ini tidak menggagalkan job dan sesuai versi action
  pada codelab.

## Refleksi

- **Masalah yang terdeteksi otomatis sebelum merge:** depresasi `material.dart` di Flutter
  3.50 dan AGP yang di bawah minimum Flutter. Keduanya tidak terlihat saat verifikasi lokal
  dengan Flutter 3.47.2, tetapi ketemu oleh runner CI 3.50.1.
- **Informasi untuk menyelidiki build gagal:** nomor run, commit SHA, nama job, step yang
  gagal, annotation, dan log lengkap dari halaman Actions.
- **Yang masih butuh persetujuan manual:** signing rilis, kebijakan izin aplikasi, review
  ukuran APK/AAB, dan pengujian pada perangkat nyata sebelum distribusi.

## Commit terkait

- `ci(week13): tambah demo Flutter dan workflow CI`
- `fix(week13): migrate demo ke material_ui`
- `fix(week13): upgrade AGP dan Gradle wrapper`
- `docs(week13): laporan CI/CD dan perbarui progres`
