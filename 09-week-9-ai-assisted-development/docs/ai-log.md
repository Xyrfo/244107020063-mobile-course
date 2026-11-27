# AI Log — Pencarian Judul Catatan

## Prompt mentah

```text
Peran: Senior Flutter developer yang mengutamakan kode sederhana dan teruji.
Konteks: Aplikasi week5_offline_notes; Flutter, Riverpod, SQLite melalui
NoteRepository; NotesPage menampilkan daftar catatan; model Note memiliki title
dan body. Lihat file terkait, jangan mengarang API package.
Tugas: Tambahkan pencarian lokal berdasarkan judul catatan.
Batas: Abaikan kapital dan spasi di tepi query; jangan cari isi/body; query kosong
menampilkan semua catatan; jangan mengubah CRUD, database, repository, atau
arsitektur yang ada; pindahkan fungsi filter murni agar bisa diuji.
Output: Perubahan kode minimal, unit test untuk cocok/tidak cocok/query kosong,
widget test untuk empty state, dan ringkasan cara uji.
```

## Draft awal AI

```dart
List<Note> filterNotes(List<Note> notes, String query) =>
    notes.where((note) => note.title.contains(query)).toList();
```

Draft ini belum memenuhi kontrak: query tidak di-trim, peka kapital, dan query
kosong menghasilkan semua catatan hanya secara kebetulan. Saya tidak menerima
draft mentah. Implementasi final menormalisasi query dan judul sebelum
perbandingan, serta mengembalikan list sumber untuk query kosong.

## Pemeriksaan dan hasil

- Filter final ada di `05-week-5-local-storage-offline-first/week5_offline_notes/lib/domain/filter_notes.dart`.
- UI hanya mengirim nilai query ke helper; tidak mengakses SQLite/repository untuk
  pencarian.
- Test `note_search_test.dart` mencakup judul yang cocok (abaikan kapital dan
  spasi tepi), query tak cocok, query kosong, pencarian tidak mencocokkan body,
  dan widget empty state.
- Sebelum perubahan, `flutter test` dicoba. Eksekusi gagal saat kompilasi karena
  cache lokal kehilangan `flutter_riverpod-3.4.3` (`The system cannot find the
  path specified`). Dependensi dipulihkan dengan `flutter pub get`, lalu test
  berhasil.

## Bukti verifikasi setelah dependency restore

```text
flutter analyze -> No issues found!
flutter test    -> All tests passed! (10 tests)
dart format --set-exit-if-changed lib/domain/filter_notes.dart
  lib/pages/notes_page.dart test/note_search_test.dart
  -> Formatted 3 files (0 changed)
```

## Keputusan per perubahan

| Area | Keputusan | Catatan |
|---|---|---|
| Filter judul | Terima + refactor | Fungsi murni, query kosong mempertahankan seluruh list dan urutan. |
| Normalisasi huruf | Terima | Dibutuhkan agar `belanja` cocok dengan `Belanja`; dicakup test. |
| Pencarian body | Tolak | Requirement hanya judul; menambah pencarian body mengubah kontrak. |
| Search field dan empty state | Terima | Memudahkan interaksi dan memberi umpan balik saat hasil tidak ditemukan. |
| Perubahan repository/database | Tolak | Filter data lokal yang telah dimuat tidak membutuhkan query SQLite baru. |

## Catatan verifikasi visual

Semua test proyek lolos setelah dependensi dipulihkan. Target Windows desktop
memerlukan Developer Mode untuk symlink plugin, dan tidak ada emulator Android,
sehingga screenshot runtime SQLite tidak bisa diambil langsung dari perangkat.

Sebagai gantinya, screenshot dibuat dari build web pada **salinan sementara**
project (kode sumber asli tidak diubah). Salinan hanya menambahkan entry web,
repository demo in-memory, dan `initialQuery` agar query bisa diisi dari URL.
Data contoh memakai judul yang sama dengan `note_search_test.dart`.

Bukti visual (PNG tanpa anotasi; penjelasan tiap screenshot ada di `README.md`):

- `screenshots/01-kolom-pencarian.png` — kolom pencarian judul + 3 catatan.
- `screenshots/02-hasil-filter.png` — query `belanja` → 2 hasil, huruf besar
  tetap cocok.
- `screenshots/03-empty-state.png` — query tak cocok → empty state + tombol
  hapus pencarian.

Screenshot ini membuktikan perilaku UI, bukan koneksi SQLite runtime; untuk yang
terakhir tetap berlaku catatan keterbatasan Windows di atas.
