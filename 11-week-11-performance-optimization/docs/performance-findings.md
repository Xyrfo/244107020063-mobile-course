# Temuan Performa — Week 11

## Metode

Karena lingkungan hanya menyediakan Windows desktop (build memerlukan Developer Mode)
dan tidak ada emulator Android, profiling DevTools dengan `flutter run --profile`
tidak dapat dilakukan. Bukti yang dipakai adalah **audit statis kode** dan widget test,
bukan angka frame/jank yang direkayasa. Tidak ada metrik palsu dalam dokumen ini.

## Baseline (sebelum optimasi)

Sumber: salinan `10-week-10-ai-feature-integration/lib/` (Week 7 + chat AI).

| # | Temuan | Lokasi | Dampak |
|---|---|---|---|
| 1 | Daftar pengumuman dibangun eager dengan `Column` + `for` | `lib/features/announcements/presentation/pages/home_page.dart` | Semua kartu dibangun sekaligus meski sebagian di luar layar |
| 2 | `setState(() {})` dipanggil tiap kali pengguna mengetik | `lib/features/ai_chat/presentation/pages/chat_page.dart` | Seluruh halaman chat rebuild hanya untuk mengaktifkan tombol kirim |
| 3 | `ref.watch(chatProvider)` mengamati seluruh state | `lib/features/ai_chat/presentation/pages/chat_page.dart` | Perubahan `loading`/`error` ikut merebuild daftar pesan |
| 4 | `AnnouncementRepositoryImpl` selalu delay 400 ms tanpa cache | `lib/features/announcements/data/repositories/announcement_repository_impl.dart` | Fetch ulang membayar latency yang sama walaupun data statis |
| 5 | Item chat/daftar belum diisolasi untuk repaint | `chat_bubble.dart`, `home_page.dart` | Area kecil yang berubah bisa memicu repaint lebih luas |

## Rencana optimasi

1. `Column` + `for` → `CustomScrollView` + `SliverList.builder`.
2. Hilangkan `setState` tiap ketikan → `ValueListenableBuilder<TextEditingValue>`.
3. `ref.watch(chatProvider)` → tiga `select` terpisah (messages, loading, error).
4. Cache in-memory di `AnnouncementRepositoryImpl`.
5. `RepaintBoundary` pada `_AnnouncementCard` dan `ChatBubble`.

## Keterbatasan

- Tidak ada screenshot Flame Chart `before-profile.png` / `after-profile.png` karena
  DevTools profiling tidak bisa dijalankan di lingkungan ini.
- Screenshot `screenshots/01-ui-before.png` dan `02-ui-after.png` secara visual
  memang terlihat sama; perubahannya struktural (lazy build, granular rebuild),
  bukan perubahan tampilan.
- Tidak ada angka frame time, jank count, atau heap size yang diklaim.
