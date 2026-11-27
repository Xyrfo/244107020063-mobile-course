# Week 11 — Optimasi Performa

**Nama:** Rifo Anggi Barbara Danuarta · **NIM:** 244107020063 · **Kelas:** TI-3F

Optimasi dilakukan **hanya pada salinan kode** di folder ini. Project Week 5, Week 7,
Week 9, dan Week 10 tidak diubah, tidak di-format, tidak di-test, dan tidak di-commit.

## Dasar

Salinan `lib/` diambil dari `10-week-10-ai-feature-integration/lib/` (Week 7 +
fitur chat AI Week 10). Struktur folder mengikuti codelab Week 1 §5: `README.md`,
`lib/`, `docs/`, `screenshots/`.

## Praktikum — Optimasi Performa Aplikasi Nyata

### Langkah 1 — Baseline Profiling

Codelab meminta `flutter run --profile` + DevTools. Lingkungan ini hanya memiliki
Windows desktop (build butuh Developer Mode) dan tidak ada emulator Android, jadi
baseline diganti dengan **audit statis kode** pada salinan Week 10. Tidak ada angka
frame time atau jank yang dikarang.

Bukti: [`docs/performance-findings.md`](docs/performance-findings.md) dan
[`screenshots/01-ui-before.png`](screenshots/01-ui-before.png).

### Langkah 2 — Identifikasi Masalah

| # | Temuan | Lokasi | Dampak |
|---|---|---|---|
| 1 | Daftar pengumuman dibangun eager dengan `Column` + `for` | `lib/features/announcements/presentation/pages/home_page.dart` | Semua kartu dibangun sekaligus meski sebagian di luar layar |
| 2 | `setState(() {})` tiap kali pengguna mengetik | `lib/features/ai_chat/presentation/pages/chat_page.dart` | Seluruh halaman chat rebuild hanya untuk mengaktifkan tombol kirim |
| 3 | `ref.watch(chatProvider)` mengamati seluruh state | `lib/features/ai_chat/presentation/pages/chat_page.dart` | Perubahan `loading`/`error` ikut merebuild daftar pesan |
| 4 | `AnnouncementRepositoryImpl` selalu delay 400 ms tanpa cache | `lib/features/announcements/data/repositories/announcement_repository_impl.dart` | Fetch ulang membayar latency yang sama untuk data statis |
| 5 | Item daftar/chat belum diisolasi untuk repaint | `home_page.dart`, `chat_bubble.dart` | Area kecil bisa memicu repaint lebih luas |

### Langkah 3 — Terapkan Optimasi

1. `CustomScrollView` + `SliverList.builder` menggantikan `Column` + `for`.
2. Riverpod `select` terpisah untuk `messages`, `loading`, dan `error`.
3. `ValueListenableBuilder<TextEditingValue>` menggantikan `setState` tiap ketikan.
4. `RepaintBoundary` pada kartu pengumuman dan bubble chat.
5. Cache in-memory di `AnnouncementRepositoryImpl` (fetch kedua memakai list yang sama).

Tidak ada network image di project, jadi tidak ditambahkan URL buatan; contoh
`CachedNetworkImage` dengan `memCacheWidth/Height` tercatat di
[`docs/performance-findings.md`](docs/performance-findings.md).

### Langkah 4 — Verifikasi Profiling

Profile ulang dengan DevTools tidak mungkin di lingkungan ini, jadi verifikasi
memakai project sementara (salinan Week 11 + salinan `pubspec.yaml`/test; Week 7
tidak disentuh):

```text
flutter analyze                     -> No issues found!
dart format --set-exit-if-changed . -> Formatted 44 files (0 changed)
flutter test                        -> All tests passed! (18 tests)
```

Bukti: [`screenshots/02-ui-after.png`](screenshots/02-ui-after.png) dan
[`screenshots/03-chat-after.png`](screenshots/03-chat-after.png). Rincian di
[`docs/performance-report.md`](docs/performance-report.md).

### Langkah 5 — Memory Profiling

`TextEditingController` dan `ScrollController` di `ChatPage` sudah dilepas di
`dispose()`; tidak ada listener/subscription baru yang dibiarkan. Heap Snapshot
sebelum/sesudah navigasi tidak dapat diambil karena tidak ada perangkat/emulator,
jadi tidak ada klaim "tidak ada leak" berdasarkan angka memori.

## Bukti visual

**Screenshot 1 — UI daftar pengumuman sebelum optimasi (eager `Column` + `for`)**

![Screenshot 1: UI sebelum optimasi](screenshots/01-ui-before.png)

**Screenshot 2 — UI daftar pengumuman sesudah optimasi (`SliverList.builder`)**

![Screenshot 2: UI sesudah optimasi](screenshots/02-ui-after.png)

**Screenshot 3 — Chat sesudah `select` + `ValueListenableBuilder`**

![Screenshot 3: Chat sesudah optimasi](screenshots/03-chat-after.png)

## Keterbatasan

Tidak ada screenshot Flame Chart `before-profile.png`/`after-profile.png` dan tidak
ada metrik frame/jank/heap. Screenshot sebelum/sesudah sengaja tampak identik karena
perubahannya struktural, bukan visual.

## Refleksi

- Dampak terbesar secara struktural ada pada penghapusan `setState` tiap ketikan dan
  `select`, karena keduanya mengurangi cakupan rebuild secara nyata.
- Verifikasi memakai test perilaku dan audit kode, bukan angka yang dipalsukan.
- Trade-off: `CustomScrollView` dan `select` sedikit menambah kompleksitas, tetapi
  batas rebuild menjadi lebih jelas dan mudah diuji.
- Optimasi premature dihindari: hanya bagian yang terbukti boros dari audit yang diubah.
