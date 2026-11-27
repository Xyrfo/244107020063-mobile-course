# Week 10 — Integrasi Fitur AI: Asisten Kampus (Chat LLM)

**Nama:** Rifo Anggi Barbara Danuarta · **NIM:** 244107020063 · **Kelas:** TI-3F

Fitur AI ditambahkan ke project [Week 7 Campus Notify](../07-week-7-clean-architecture/week7_campus_notify/README.md),
bukan project baru. Implementasi lengkap dan test tetap ada di project Week 7;
folder ini berisi salinan `lib/`, dokumentasi, dan bukti visual sesuai struktur codelab.

## Fitur yang diintegrasikan

- Chat asisten kampus dengan LLM Gemini melalui REST API.
- API key dimasukkan pengguna lewat tombol kunci, disimpan di `flutter_secure_storage`.
- Indikator "AI mengetik..." saat menunggu jawaban utuh (bukan streaming).
- Konteks hanya **pengumuman publik** (judul + isi), tidak ada data pribadi/token.
- Validasi input: menolak pola NIK, nomor telepon, dan email.
- Error handling: pesan ramah, tombol **Coba lagi**, dan **Mode offline** kembali ke daftar pengumuman.
- Batas 20 pesan per sesi dan cache jawaban per prompt di memori untuk menekan biaya.

## Prompt yang digunakan

**System prompt**

```text
Kamu asisten kampus yang ramah. Jawab dalam Bahasa Indonesia, maksimal dua kalimat.
Gunakan hanya konteks pengumuman publik yang diberikan. Jangan meminta atau mengulang
NIK, nomor telepon, alamat, email, atau token.
```

**User prompt:** teks bebas dari kolom chat, setelah di-`trim()` dan divalidasi.

**Konteks:** maksimal 3 pengumuman publik dari `AnnouncementRepository`, difilter
lagi agar tidak mengandung pola data sensitif.

Prompt lengkap, output awal, dan keputusan ada di [`docs/ai-log.md`](docs/ai-log.md).

## Model dan API

- Endpoint: `POST https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash-lite:generateContent`
- Autentikasi: header `x-goog-api-key` (bukan query string).
- Contoh lama di codelab (`gemini-pro`, `?key=...`) sudah usang; model dan header
  diverifikasi terhadap dokumentasi Gemini sebelum dipakai.
- Dependensi memakai ulang `dio ^5.11.1` dan `flutter_secure_storage ^11.2.0`
  yang sudah ada di Week 7 — tidak ada paket baru.

## Arsitektur (lanjutan Week 7)

```text
features/ai_chat/
├── domain/    : ChatMessage, AiRepository (interface), SendChatMessage
├── data/      : ApiKeyStore, GeminiApiClient, AiRepositoryImpl
└── presentation/ : AiProviders/ChatNotifier, ChatPage, ChatBubble
```

`domain/` tetap murni Dart; tidak mengimpor Flutter, Dio, atau secure storage.
Rute `/chat` ditambahkan di `core/routes.dart` dan `app.dart`, tombol masuk ada
di AppBar `HomePage`.

## Tabel risiko dan mitigasi

| Risiko | Mitigasi |
|---|---|
| Bocor data pengguna | Input sensitif ditolak; konteks hanya pengumuman publik; tidak ada email/token/NIK |
| Kunci API bocor | Disimpan di `flutter_secure_storage`, dikirim sebagai header, tidak di-log, tidak di-commit |
| Biaya melonjak | Cache per prompt, blokir kirim saat loading, batas 20 pesan, `maxOutputTokens: 256` |
| API error / down | `AiFailure` → pesan ramah + Coba lagi + Mode offline |
| Respons tidak relevan | System prompt membatasi persona/batas; validasi teks kosong; fallback ke pengumuman lokal |

## Bukti verifikasi

Dijalankan dari `../07-week-7-clean-architecture/week7_campus_notify`:

```text
flutter analyze                     -> No issues found!
dart format --set-exit-if-changed . -> Formatted 40 files (0 changed)
flutter test                        -> All tests passed! (15 tests)
grep import Flutter/Dio/SecureStorage di lib/features/ai_chat/domain -> 0 hasil
```

Test baru: 5 unit test `send_chat_message_test.dart` dan 3 widget test
`chat_page_test.dart` (empty state, sukses, error + Coba lagi).

## Bukti visual

**Screenshot 1 — Empty state chat sebelum percakapan dimulai**

![Screenshot 1: chat kosong](screenshots/01-chat-empty.png)

**Screenshot 2 — Percakapan sukses: pertanyaan pengguna dan jawaban AI**

![Screenshot 2: chat sukses](screenshots/02-chat-success.png)

**Screenshot 3 — Error AI: pesan ramah, Coba lagi, dan Mode offline**

![Screenshot 3: fallback error](screenshots/03-chat-error-fallback.png)

Screenshot dibuat dari build web pada salinan sementara Week 7 dengan
`AiRepository` palsu yang deterministik; tidak memakai API key sungguhan dan
tidak mengubah source asli.

## Cara mencoba

1. Buka project Week 7, jalankan `flutter pub get`, `flutter test`, `flutter run`.
2. Login demo (`mahasiswa@polinema.ac.id` / `password`), buka menu **Asisten AI** di Home.
3. Tekan tombol kunci, masukkan API key Gemini dari Google AI Studio.
4. Tanyakan misalnya "Jadwal kuliah besok?"; jawaban akan muncul setelah indikator mengetik.
5. Jika API error, gunakan **Coba lagi** atau **Mode offline**.

## Refleksi

- Fitur chat dipilih karena paling langsung memperlihatkan prompt, respons, dan fallback.
- Privasi dijaga lewat validasi input, konteks publik saja, dan secure storage.
- Streaming tidak dipakai; indikator loading dipilih agar integrasi tetap sederhana
  dan mudah diuji, sesuai checklist codelab ("streaming atau indikator pemuatan").
- Uji pengguna sungguhan belum dilakukan karena tidak ada API key; validasi memakai
  widget test dan screenshot demo.
