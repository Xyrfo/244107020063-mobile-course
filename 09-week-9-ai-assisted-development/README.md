# Week 9 — AI-Assisted Development: Pencarian Catatan

## Fitur yang dikerjakan

Menambahkan pencarian judul pada aplikasi [Week 5 Offline Notes](../05-week-5-local-storage-offline-first/week5_offline_notes/README.md).
Pencarian mengabaikan kapital dan spasi di tepi query. Isi catatan tidak dicari.
Saat tidak ada judul yang cocok, aplikasi menampilkan empty state dan tindakan
untuk menghapus pencarian.

Logika filter berada di `week5_offline_notes/lib/domain/filter_notes.dart`,
terpisah dari widget dan akses SQLite.

## Praktikum 1 — Generate & Verifikasi Fitur Search

### Prompt (formula 5 slot)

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

### Hasil Praktikum 1

- File baru `week5_offline_notes/lib/domain/filter_notes.dart` berisi fungsi murni
  `filterNotesByTitle(List<Note>, String)`.
- `week5_offline_notes/lib/pages/notes_page.dart` mendapat kolom **Cari catatan**,
  tombol hapus query, dan empty state saat hasil kosong.
- `week5_offline_notes/test/note_search_test.dart`: 4 test unit (kapital/spasi,
  tak cocok, query kosong, body tidak ikut dicari) + 1 widget test empty state.
- Bukti mesin:

```text
flutter analyze -> No issues found!
flutter test    -> All tests passed! (10 tests)
dart format --set-exit-if-changed <changed Dart files> -> no files changed
grep import Flutter/Dio/SQLite di lib/domain -> tidak ada hasil
```

Sebelum pemulihan dependensi, baseline test tidak bisa dikompilasi karena cache
lokal belum memiliki package `flutter_riverpod`. Setelah `flutter pub get`,
seluruh test lama dan baru berhasil dijalankan.

### Keputusan terhadap saran AI

| Saran/temuan AI | Keputusan | Alasan dan bukti |
|---|---|---|
| Menaruh `contains(query)` langsung di widget | Terima + refactor | Filter dipindahkan ke fungsi Dart murni `filterNotesByTitle`, supaya perilaku terpisah dari UI dan dapat diuji. |
| Perbandingan awal sensitif kapital | Ditolak setelah diverifikasi | Uji `belanja` terhadap judul `Belanja Bulanan` menunjukkan kebutuhan normalisasi; filter final memakai `toLowerCase()`. |
| Pencarian sebaiknya mencakup body/isi catatan | Ditolak | Lingkup prompt hanya judul. Uji pencarian judul tidak menemukan query yang hanya ada di body menjaga kontrak fitur tetap spesifik. |

## Praktikum 2 — Debug, Refactor & Verifikasi Akhir

### Hasil Praktikum 2

1. **Reproduksi bug:** draft AI memakai `note.title.contains(query)` sehingga query
   `belanja` gagal mencocokkan judul `Belanja Bulanan`.
2. **Isolasi:** filter dipindah dari widget ke `lib/domain/filter_notes.dart`
   sebagai fungsi Dart murni.
3. **Test merah → hijau:** test `pencarian judul mengabaikan kapital dan spasi tepi`
   membuktikan kegagalan; perbaikan dengan `query.trim().toLowerCase()` dan
   `note.title.toLowerCase()` membuat test lulus. Query kosong mengembalikan list
   sumber tanpa mengubah urutan.
4. **Refactor:** widget hanya mengatur input dan tampilan; tidak ada pemanggilan
   SQLite/Dio untuk pencarian. CRUD, database, dan repository tidak diubah.
5. **Verifikasi akhir:** `flutter analyze`, `dart format --set-exit-if-changed .`,
   dan `flutter test` semuanya hijau (10 test).

## Kode sumber di folder Week 9

Sesuai struktur portfolio codelab, folder ini berisi artefak Week 9:

```text
09-week-9-ai-assisted-development/
├── README.md
├── lib/
│   ├── domain/filter_notes.dart   <- filter judul murni (ditambahkan)
│   ├── pages/notes_page.dart      <- kolom cari + empty state (diubah)
│   ├── data/, widgets/, main.dart <- pendukung dari Week 5
│   └── ...
├── docs/ai-log.md
└── screenshots/
```

Implementasi lengkap dan test tetap berada di project Week 5 asli
(`05-week-5-local-storage-offline-first/week5_offline_notes/`). Salinan `lib/` di
sini sudah diverifikasi identik (SHA-256 sama) untuk tiga file yang diubah.

## Cara menjalankan

Jalankan verifikasi dari project Week 5 yang memiliki `pubspec.yaml`:

```powershell
cd "05-week-5-local-storage-offline-first\week5_offline_notes"
flutter pub get
flutter analyze
flutter test
flutter test test\note_search_test.dart
```

## Bukti visual

**Screenshot 1 — Kolom pencarian judul ditambahkan (query kosong, 3 catatan tampil)**

![Screenshot 1: kolom pencarian dengan query kosong](screenshots/01-kolom-pencarian.png)

**Screenshot 2 — Hasil filter judul `belanja` (2 catatan cocok, abaikan kapital)**

![Screenshot 2: hasil pencarian belanja](screenshots/02-hasil-filter.png)

**Screenshot 3 — Empty state untuk query `zzz-tidak-ada` + tombol Hapus pencarian**

![Screenshot 3: empty state pencarian](screenshots/03-empty-state.png)



## Refleksi

1. **Halusinasi/kesalahan logika:** draft awal memakai pencarian yang peka kapital.
   Saya membuktikannya dengan query `belanja` terhadap `Belanja Bulanan`, lalu
   memperbaikinya dengan normalisasi huruf dan test regresi.
2. **Prompt paling membantu:** instruksi yang membatasi pencarian ke judul,
   menyebut model dan repository yang relevan, serta meminta test berhasil dan
   gagal. Saya menambahkan batasan agar database dan CRUD tidak disentuh.
3. **Refactor:** filter yang semula berpotensi berada di widget dipindahkan ke
   fungsi murni `filterNotesByTitle`; widget hanya mengatur input dan tampilan hasil.
4. **Keputusan tersulit:** menolak pencarian body. Itu dapat terasa lebih lengkap,
   tetapi akan melanggar requirement pencarian judul dan memperluas perilaku tanpa
   permintaan; batasnya dicatat dan dibuktikan lewat test.

## Cara mencoba

1. Jalankan aplikasi Week 5.
2. Ketik `belanja` untuk melihat semua judul yang memuat kata tersebut, tanpa
   memperhatikan kapital.
3. Ketik kata yang tidak ada untuk melihat empty state.
4. Tekan **Hapus pencarian** untuk kembali ke daftar lengkap.

Prompt, draft awal, bukti pemeriksaan, dan keputusan lebih lengkap ada di
[`docs/ai-log.md`](docs/ai-log.md).
