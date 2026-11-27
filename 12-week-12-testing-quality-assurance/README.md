# Week 12 — Pengujian dan Jaminan Kualitas

**Nama:** Rifo Anggi Barbara Danuarta · **NIM:** 244107020063 · **Kelas:** TI-3F

Pengujian ditulis **hanya di folder Week 12**. Project Week 5, 7, 9, 10, dan 11
tidak diubah, tidak di-format, tidak di-test, dan tidak di-commit. Kode yang diuji
adalah salinan `lib/` dari Week 11 (Campus Notify + chat AI) di folder ini.

## Praktikum — Uji Fitur Daftar Tugas

### Langkah 1 — Catat skenario

| Fitur | Skenario sukses | Kasus tepi / tidak valid | Kegagalan |
|---|---|---|---|
| Chat AI | Prompt valid menghasilkan jawaban | Query kosong dan NIK/email ditolak | `AiFailure` ditampilkan + tombol Coba lagi |
| Pengumuman | Daftar berisi dua item | Daftar kosong → empty state | Error repository → pesan + Coba lagi |
| Route notifikasi | `route` absolut/relatif | `route` kosong → home | — |

### Langkah 2 — Uji logika

Unit test memakai pola **Arrange–Act–Assert** dan `group`:

- `test/send_chat_message_test.dart` — 5 test: prompt di-trim, query kosong, data sensitif, failure repository, batas 3 konteks.
- `test/route_from_message_test.dart` — 4 test: route kosong, relatif, absolut, spasi.

### Langkah 3 — Uji dependensi dengan fake

- `test/fakes/fake_ai_repository.dart` — mengendalikan jawaban sukses dan `AiFailure`.
- `test/fakes/fake_announcement_repository.dart` — mengendalikan daftar, empty, dan `AnnouncementFailure`.

Keduanya dipakai lewat override provider Riverpod, sehingga test tidak bergantung
pada jaringan, API key, atau SQLite.

### Langkah 4 — Uji UI

Widget test:

- `test/chat_page_test.dart` — empty state, input sensitif ditolak, balasan sukses, error + Coba lagi.
- `test/home_page_test.dart` — daftar terisi, empty state, error + Coba lagi.

**Screenshot 1 — Widget test `empty state muncul sebelum percakapan`**

![Screenshot 1: Chat kosong](screenshots/01-chat-empty.png)

**Screenshot 2 — Widget test `kegagalan AI menampilkan pesan dan tombol coba lagi`**

![Screenshot 2: Error dan retry](screenshots/02-chat-error.png)

**Screenshot 3 — Widget test `pertanyaan valid menghasilkan balasan AI`**

![Screenshot 3: Chat sukses](screenshots/03-chat-success.png)

Screenshot diambil dari demo web dengan repository palsu, bukan dari perangkat.

### Langkah 5 — Uji alur utama

File `test/integration_test/app_test.dart` berisi alur: **login → Home → tombol Asisten AI → Chat**.

```bash
flutter test test/integration_test/app_test.dart -d <device_id>
```

Test ini **tidak dijalankan** karena tidak ada emulator/perangkat fisik dan build
Windows memerlukan Developer Mode. Jadi tidak ada klaim bahwa integration test lulus.

### Langkah 6 — Jalankan semua pemeriksaan

Dijalankan pada project verifikasi sementara (Week 12 lib + salinan `pubspec.yaml`;
Week 7 tidak disentuh):

```text
flutter analyze                     -> No issues found!
dart format --set-exit-if-changed . -> Formatted 45 files (0 changed)
flutter test                        -> All tests passed! (16 tests)
flutter test --coverage             -> 182/367 baris ter-cover (49,6%)
```

Laporan mentah: [`coverage/lcov.info`](coverage/lcov.info). Angka cakupan hanya
petunjuk; cabang penting dan kasus tepi sudah diperiksa secara eksplisit di atas.

## Keterbatasan

Integration test tidak dieksekusi; screenshot berasal dari demo web; tidak ada
pengujian nyata pada perangkat Android dalam codelab ini.

## Refleksi

- Bug yang mudah terlewat: error AI diam-diam berubah menjadi daftar kosong — dicegah
  dengan test failure repository dan fake yang melempar `AiFailure`.
- Fake membuat test deterministik karena tidak ada jaringan/API key/SQLite.
- Widget test memeriksa apa yang dilihat pengguna; integration test akan memeriksa
  alur lintas halaman, tetapi tidak bisa dijalankan di lingkungan ini.
