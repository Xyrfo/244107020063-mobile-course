# AI Log — Week 10: Integrasi Fitur AI (Chat Asisten Kampus)

**Fitur:** chat asisten LLM pada project Week 7 `campus_notify`.
**Basis:** project Week 7 yang sudah memakai Clean Architecture, Riverpod, dan secure storage.

## 1. Prompt/system instruction yang dipakai

```text
Kamu asisten kampus yang ramah. Jawab dalam Bahasa Indonesia, maksimal dua kalimat.
Gunakan hanya konteks pengumuman publik yang diberikan. Jangan meminta atau mengulang
NIK, nomor telepon, alamat, email, atau token.
```

User prompt berasal dari input pengguna. Konteks diisi maksimal 3 pengumuman publik
dari `AnnouncementRepository`, sudah difilter oleh `SendChatMessage` agar tidak
mengandung pola sensitif.

## 2. Output AI awal (contoh)

Pertanyaan: `Jadwal kuliah besok?`

Jawaban contoh dari service demo:

```text
Besok ada Pemrograman Mobile pukul 08.00.
```

Jawaban sungguhan bergantung pada model Gemini dan konteks pengumuman yang dikirim;
tidak ada jawaban yang di-hardcode di aplikasi produksi.

## 3. Verifikasi API dan dependensi

| Klaim/Usulan | Tindakan verifikasi | Hasil |
|---|---|---|
| Contoh codelab `gemini-pro` | Cek dokumentasi model Gemini | Model lama; dipakai `gemini-3.5-flash-lite` |
| API key di query string `?key=` | Cek referensi API | Ditolak; pakai header `x-goog-api-key` |
| `riverpod ^2.5.0`, `flutter_secure_storage ^9` | Cek `pubspec.yaml` Week 7 | Versi aktual `flutter_riverpod ^3.4.3`, `flutter_secure_storage ^11.2.0` |
| `http` package baru | Cek dependency yang ada | Ditolak; `dio ^5.11.1` sudah tersedia |

## 4. Tabel keputusan terima/tolak

| Usulan AI | Keputusan | Alasan teknis + bukti |
|---|---|---|
| Kirim seluruh profil pengguna sebagai konteks | **Ditolak** | Melanggar privasi; hanya pengumuman publik yang dikirim. Diuji dengan `send_chat_message_test.dart`. |
| System prompt persona + batas 2 kalimat | **Diterima** | Menjaga konsistensi dan menekan panjang jawaban/biaya. |
| Streaming `streamGenerateContent` | **Ditolak (untuk versi ini)** | Kompleksitas parser SSE lebih tinggi; indikator loading sudah memenuhi checklist codelab. |
| API key disimpan di SharedPreferences | **Ditolak** | Week 7 sudah punya `flutter_secure_storage`; gunakan mekanisme aman platform. |
| Error ditampilkan apa adanya (`$e`) | **Diterima + refactor** | Dibungkus `AiFailure`, pesan ramah, tombol Coba lagi, dan Mode offline. |
| Cache jawaban per prompt | **Diterima** | Mengurangi request berulang; diuji lewat state notifier. |
| Batas 20 pesan per sesi | **Diterima** | Mengendalikan biaya dan panjang konteks. |

## 5. Bukti mesin

```text
flutter analyze                              -> No issues found!
dart format --set-exit-if-changed .          -> Formatted 40 files (0 changed)
flutter test                                 -> All tests passed! (15 tests)
  send_chat_message_test.dart : 5 test (sukses, failure, sensitif, kosong, batas konteks)
  chat_page_test.dart         : 3 test (empty, sukses, error+Coba lagi)
  test lama Week 7            : 7 test
grep di lib/features/ai_chat/domain           -> 0 import Flutter/Dio/secure_storage
```

Satu bug yang ditemukan saat menguji widget: tombol kirim tetap disabled karena
test belum mem-`pump()` setelah `enterText`. Bukti: `SEND_ENABLED=false` meskipun
`FIELD_TEXT=Apa jadwal?`. Perbaikan: `await tester.pump()` sebelum `tap`, lalu test hijau.

## 6. Privasi dan keamanan

- Tidak ada NIK, nomor telepon, alamat, email, atau token yang dikirim ke AI.
- API key tidak pernah ditulis ke source, log, atau README; hanya di secure storage.
- Domain tidak mengetahui cara autentikasi Gemini; detail ada di layer data.
- Screenshot memakai repository palsu agar tidak memerlukan kunci sungguhan.
