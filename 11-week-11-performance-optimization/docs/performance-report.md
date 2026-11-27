# Laporan Optimasi Performa — Week 11

## Optimasi yang diterapkan

| Teknik | File | Alasan |
|---|---|---|
| `SliverList.builder` | `lib/features/announcements/presentation/pages/home_page.dart` | Daftar pengumuman sekarang dibangun sesuai viewport, bukan eager `Column` + `for`. |
| `const` + `RepaintBoundary` | `home_page.dart`, `lib/features/ai_chat/presentation/widgets/chat_bubble.dart` | Item statis tidak ikut rebuild; area repaint diisolasi. |
| Riverpod `select` | `lib/features/ai_chat/presentation/pages/chat_page.dart` | Hanya bagian yang memakai `messages`, `loading`, atau `error` yang rebuild. |
| `ValueListenableBuilder` | `chat_page.dart` | Tombol kirim mengikuti `TextEditingController` tanpa `setState` pada seluruh halaman. |
| Cache repository | `lib/features/announcements/data/repositories/announcement_repository_impl.dart` | Fetch kedua langsung memakai list yang sama tanpa delay 400 ms. |

## Verifikasi

Dijalankan pada **project verifikasi sementara** di temp yang berisi salinan `lib/`
Week 11 plus salinan `pubspec.yaml`/test dari Week 7 (Week 5 dan Week 7 tidak diubah):

```text
flutter analyze                     -> No issues found!
dart format --set-exit-if-changed . -> Formatted 44 files (0 changed)
flutter test                        -> All tests passed! (18 tests)
```

Test yang menambah bukti:
- `announcement_cache_test.dart`: fetch pertama dan kedua mengembalikan list identik (`identical == true`).
- `optimized_widgets_test.dart`: daftar tetap tampil setelah jadi sliver; tombol kirim
  aktif setelah mengetik dan balasan tetap muncul.

## Bukti visual

Lihat caption di `README.md`:
- `screenshots/01-ui-before.png` — UI sebelum optimasi (eager list).
- `screenshots/02-ui-after.png` — UI sesudah optimasi (sliver list).
- `screenshots/03-chat-after.png` — chat sesudah `select` + `ValueListenableBuilder`.

Ketiga gambar diambil dari demo web dengan data/AI palsu; tidak memakai API key.

## Trade-off

- `CustomScrollView` sedikit lebih kompleks daripada `ListView`, tetapi memberi kontrol
  atas header sliver dan tetap lazy.
- Cache in-memory sederhana dan cepat, tetapi tidak persisten; cocok untuk data mock
  Week 7 dan bukan pengganti SQLite/Hive untuk data nyata.
- `select` menambah beberapa baris watch, namun mengurangi rebuild lintas bagian UI.

## Konsekuensi lingkungan

Tidak ada pengukuran frame time/jank/heap karena keterbatasan perangkat. Optimasi
dibuktikan lewat perubahan struktur kode dan test perilaku, bukan angka performa.
