# Arsitektur — Campus Notify (Final Project)

Dokumen ini menjelaskan komponen, aliran data, keputusan arsitektur, dan tradeoff aplikasi
final `campus_notify` di `16-week-16-final-project-expo/`.

## 1. Tujuan dan batasan desain

- **Tujuan:** aplikasi Android untuk membaca pengumuman kampus dan bertanya ke asisten AI
  tanpa mengirim data pribadi.
- **Batasan expo:** project individu; sumber data dan autentikasi masih mock lokal; tidak ada
  backend produksi; aplikasi hanya menyertakan target Android.
- **Prinsip utama:** UI tipis, aturan bisnis di `domain`, detail plugin/jaringan di `data` dan
  `infrastructure`, serta dependency dirakit lewat provider Riverpod.

## 2. Diagram komponen

```text
┌──────────────────────────── presentation ────────────────────────────┐
│ LoginPage   AppShell (Beranda/Tersimpan/Profil)     ChatPage         │
│ HomePage    SavedPage   ProfilePage   AnnouncementDetailPage         │
│      │          │            │               │             │         │
│ announcementsProvider / preferencesProvider / chatProvider / auth    │
└──────┼──────────┼────────────┼───────────────┼─────────────┼─────────┘
       │          │            │               │             │
       ▼          ▼            ▼               ▼             ▼
┌──────────────────────────── domain (murni Dart) ────────────────────┐
│ Login/Logout/IsLoggedIn    GetAnnouncements/GetAnnouncement         │
│ FilterAnnouncements (cari, kategori, belum dibaca, urutan)          │
│ SendChatMessage (validasi input sensitif, batas konteks, prompt)    │
│ AuthRepository / AnnouncementRepository / PreferencesRepository /   │
│ AiRepository (interface) + entity AppPreferences                    │
│ Entity: AuthSession, Announcement, ChatMessage, Failure             │
└──────┬─────────────────────┬───────────────────────┬────────────────┘
       │                     │                       │
       ▼                     ▼                       ▼
┌──────────────────────────── data ───────────────────────────────────┐
│ AuthRepositoryImpl   AnnouncementRepositoryImpl    AiRepositoryImpl │
│ TokenStore           AnnouncementModel (6 mock)    GeminiApiClient  │
│ buildApiClient (Dio) PreferencesRepositoryImpl     ApiKeyStore      │
└──────┬─────────────────────┬───────────────────────┬────────────────┘
       │                     │                       │
       ▼                     ▼                       ▼
┌──────────────────────────── infrastructure / platform ─────────────┐
│ flutter_secure_storage   mock payload lokal   Dio + REST Gemini     │
│ SharedPreferences        http_client          PushService (FCM siap)│
│ theme.dart (terang/gelap) auth_refresh_notifier                     │
└─────────────────────────────────────────────────────────────────────┘
```

### Peta folder

| Lokasi | Tanggung jawab |
|---|---|
| `lib/core/` | `Failure` sealed class, `AppRoutes`, `routeFromMessage`, helper format `formatTanggal`/`formatJam`/`sapaanWaktu` |
| `lib/shared/` | `AppShell` dengan `NavigationBar` Beranda/Tersimpan/Profil dan badge jumlah tersimpan |
| `lib/features/auth/domain/` | `AuthSession`, `AuthRepository`, use case `Login`, `Logout`, `IsLoggedIn` |
| `lib/features/auth/data/` | `AuthRepositoryImpl` (mock), `TokenStore`, `buildApiClient` (Dio + refresh 401) |
| `lib/features/announcements/domain/` | `Announcement`, `AnnouncementCategory`, `AnnouncementRepository`, `GetAnnouncements`, `GetAnnouncement`, `filterAnnouncements` |
| `lib/features/announcements/data/` | `AnnouncementModel`, `AnnouncementRepositoryImpl` dengan 6 payload mock |
| `lib/features/preferences/domain/` | `AppPreferences`, `PreferencesRepository` (interface) |
| `lib/features/preferences/data/` | `PreferencesRepositoryImpl` di atas `SharedPreferences` |
| `lib/features/ai_chat/domain/` | `ChatMessage`, `AiRepository`, `SendChatMessage` (prompt, validasi sensitif, batas konteks) |
| `lib/features/ai_chat/data/` | `ApiKeyStore`, `GeminiApiClient` (REST `generateContent`), `AiRepositoryImpl` |
| `lib/features/*/presentation/` | Halaman, widget, provider Riverpod, wiring DI per fitur |
| `lib/infrastructure/` | `theme.dart` (tema Material 3 terang/gelap), `http_client.dart`, `auth_refresh_notifier.dart`, `messaging/push_service.dart` |
| `lib/app.dart` | `MaterialApp.router`, `StatefulShellRoute.indexedStack`, redirect auth GoRouter, tema dari preferensi |
| `test/` | 37 test unit/widget tanpa jaringan nyata |

## 3. Dependency rule dan verifikasi

Aturan yang dijaga:

1. `presentation → domain ← data`; `domain` tidak mengimpor `data`/`presentation`.
2. `domain` dan `core` bebas dari Flutter, Dio, SQLite, Firebase, dan secure storage.
3. Widget UI tidak memanggil Dio, database, atau secure storage langsung; akses lewat provider
   dan use case.

Pemeriksaan aktual pada final project:

```bash
# 0 hasil: akses mentah di presentation
grep -R -E "Dio\(|openDatabase|getDatabasesPath|FlutterSecureStorage|SharedPreferences.getInstance|jsonDecode" \
  lib/features/*/presentation | wc -l

# 0 hasil: framework/plugin di domain dan core
grep -R -E "package:(flutter|dio|sqflite|firebase|flutter_secure_storage)" \
  lib/features/*/domain lib/core | wc -l
```

Pembuatan `Dio` untuk Gemini dipindahkan ke `lib/infrastructure/http_client.dart`
(`createGeminiHttpClient`) agar tidak ada referensi Dio di provider presentation. Timeout
eksplisit: connect 10 detik, receive 30 detik.

## 4. Aliran data utama

### 4.1 Login, sesi, dan logout

1. `LoginPage` memanggil `authStateProvider.login(email, password)`.
2. `AuthNotifier` memanggil use case `Login` → `AuthRepositoryImpl.login`.
3. Implementasi mock menunggu 500 ms lalu memvalidasi `email.contains('@')` dan
   `password.length >= 6`. Jika valid, ia mengembalikan `AuthSession` dengan token mock.
4. `AuthNotifier` menyimpan sesi lewat `TokenStore.save` ke `flutter_secure_storage` dengan
   key `access_token` dan `refresh_token`, lalu mengembalikan state `true`.
5. `authRefreshNotifier` memberi sinyal ke `GoRouter`; redirect di `lib/app.dart` memindahkan
   pengguna dari `/login` ke `/`.
6. Saat aplikasi dibuka ulang, `AuthNotifier.build` memanggil `IsLoggedIn` →
   `readAccessToken`. Jika token ada, pengguna langsung diarahkan ke halaman utama.
7. Logout memanggil `clearSession` → `TokenStore.clear`. Implementasi hanya menghapus
   `access_token` dan `refresh_token` (bukan `deleteAll`) supaya API key Gemini di
   `gemini_api_key` tidak ikut terhapus.

`buildApiClient` di layer data menyediakan Dio untuk API terproteksi di masa depan: menempelkan
`Authorization: Bearer`, mencoba refresh satu kali saat 401, dan menghapus sesi jika refresh
gagal. Belum ada endpoint nyata yang memakainya pada versi final.

### 4.2 Pengumuman dan beranda

1. `HomePage` membaca `announcementsProvider` (`FutureProvider<List<Announcement>>`).
2. Provider memanggil `GetAnnouncements` → `AnnouncementRepositoryImpl.fetchAnnouncements`.
3. Repository mock menunggu 400 ms lalu memetakan `_mockPayload` (6 pengumuman realistis:
   Akademik, Sistem, Kegiatan, Umum; satu dipin) lewat `AnnouncementModel` menjadi entity
   `Announcement`.
4. `filterAnnouncements` (domain, murni Dart) menerapkan pencarian case-insensitive pada
   judul/isi/kategori, filter kategori, filter belum dibaca berdasarkan `readIds`, lalu
   mengurutkan pengumuman penting lebih dulu dan tanggal terbaru. Header menampilkan
   `x dari y pengumuman` saat filter aktif.
5. UI menampilkan state loading skeleton, error + **Coba lagi**, empty, atau daftar kartu
   dengan badge kategori, `Penting`, dan `Baru`.
6. Tap kartu membuka `/pengumuman/:id`; `AnnouncementDetailPage` membaca
   `announcementDetailProvider(id)` → `GetAnnouncement` → repository (200 ms). Id yang tidak
   ada mengembalikan `AnnouncementFailure('Pengumuman tidak ditemukan (404).')`.
7. Detail menandai status baca lewat `preferencesProvider.notifier.markRead(id)` setelah
   frame pertama, menampilkan pengumuman terkait (maksimal 3, kategori sama diutamakan), dan
   tombol bookmark.

Payload mock sengaja berada di layer data sehingga penggantian ke API/Dio tidak menyentuh
domain maupun presentation.

### 4.3 Preferensi lokal (bookmark, status baca, tema, notifikasi)

1. `preferencesProvider` (`AsyncNotifierProvider<PreferencesNotifier, AppPreferences>`)
   membaca `PreferencesRepository.load()` saat build.
2. `PreferencesRepositoryImpl` memakai `SharedPreferences` dengan key
   `bookmarked_announcement_ids`, `read_announcement_ids`, `dark_mode_enabled`, dan
   `notifications_enabled`.
3. Aksi `toggleBookmark`, `markRead`, `setDarkMode`, dan `setNotificationsEnabled`
   mengubah `AsyncData` lebih dulu agar UI responsif, lalu menyimpan ke disk.
4. `CampusNotifyApp` mengamati `darkMode` untuk memilih `buildLightTheme()` atau
   `buildDarkTheme()`; `AppShell` menampilkan badge jumlah bookmark; `HomePage`,
   `SavedPage`, `AnnouncementDetailPage`, dan `ProfilePage` membaca state yang sama.
5. Data ini **non-sensitif** sehingga disimpan di `SharedPreferences`; token sesi dan API key
   Gemini tetap di `flutter_secure_storage`.

### 4.4 Asisten AI

1. `ChatPage` menampilkan empty state atau daftar `ChatMessage`, lalu memanggil
   `chatProvider.notifier.send(input)`.
2. `ChatNotifier`:
   - menolak input kosong atau request ganda saat `loading`;
   - memeriksa cache jawaban per prompt;
   - membatasi maksimal 20 pesan per sesi;
   - mengambil konteks pengumuman publik dari `getAnnouncementsProvider`.
3. `SendChatMessage` (domain):
   - menolak prompt kosong;
   - mencocokkan pola sensitif `\b\d{16}\b` (NIK), nomor telepon `\+?\d[\d\s-]{7,}\d`, dan
     email `[\w.+-]+@[\w.-]+\.\w+` sebelum request;
   - mengambil maksimal 3 item konteks publik yang tidak mengandung pola sensitif;
   - mengirim system prompt: jawab Bahasa Indonesia, maksimal dua kalimat, hanya gunakan
     konteks publik, jangan meminta/mengulang NIK, telepon, alamat, email, atau token.
4. `AiRepositoryImpl` meneruskan ke `GeminiApiClient.ask`.
5. `GeminiApiClient`:
   - membaca API key dari `ApiKeyStore` (`flutter_secure_storage`, key `gemini_api_key`);
     jika kosong melempar `AiFailure('API key belum diatur...')`;
   - memanggil endpoint REST
     `https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash-lite:generateContent`;
   - mengirim API key di header `x-goog-api-key` (bukan query string);
   - memakai `Dio` dari `createGeminiHttpClient` (connect 10 s, receive 30 s) dan
     `maxOutputTokens: 256`;
   - mengambil `candidates[0].content.parts[0].text`; jawaban kosong menjadi `AiFailure`.
6. Kegagalan apa pun dibungkus `AiFailure` ramah. `AiRepositoryImpl` menyembunyikan pesan
   exception mentah dengan pesan generik `Layanan AI tidak tersedia...`.
7. UI menampilkan banner error dengan **Coba lagi** (`ChatNotifier.retry`) dan **Mode offline**
   (kembali ke `/`). Jawaban sukses disimpan di cache memori; percakapan tidak dipersistensi
   ke disk.

### 4.5 Notifikasi push dan deep link (siap, belum aktif)

- `PushService` berada di `lib/infrastructure/messaging/push_service.dart` karena bergantung
  pada plugin Firebase dan local notification.
- Ia menyediakan permission, token, `onTokenRefresh`, topic `pengumuman-kampus`, handler
  foreground/background/terminated, dan `routeFromMessage` untuk mengubah payload `route`
  menjadi path aplikasi.
- `routeFromMessage` murni dan diuji di `test/route_from_message_test.dart`.
- `main.dart` saat ini hanya menjalankan `ProviderScope(child: CampusNotifyApp())`; FCM belum
  diinisialisasi karena aplikasi final belum memiliki `google-services.json`/Firebase project
  sendiri.

## 5. State management dan navigasi

- **Riverpod** menjadi satu-satunya container DI dan state; tidak ada `get_it` atau provider
  generator.
- `authStateProvider` (`AsyncNotifierProvider<AuthNotifier, bool>`) menentukan status sesi.
- `preferencesProvider` (`AsyncNotifierProvider<PreferencesNotifier, AppPreferences>`)
  menyimpan bookmark, status baca, tema gelap, dan preferensi notifikasi.
- `announcementsProvider`/`announcementDetailProvider` memakai `FutureProvider` dan
  `FutureProvider.family`.
- `chatProvider` memakai `NotifierProvider<ChatNotifier, ChatState>` dengan flag loading,
  error, query terakhir, dan cache jawaban.
- **GoRouter** memiliki rute top-level `/login` dan `/chat`, rute detail
  `/pengumuman/:id`, serta `StatefulShellRoute.indexedStack` dengan tiga branch: Beranda
  (`/`), Tersimpan (`/tersimpan`), dan Profil (`/profil`). Redirect auth dipicu
  `authRefreshNotifier`; navigasi antar-tab mempertahankan state masing-masing branch.

## 6. Keputusan arsitektur dan tradeoff

| Keputusan | Alasan | Tradeoff / konsekuensi |
|---|---|---|
| Feature-first Clean Architecture | Fitur mudah dipisah dan diuji; domain stabil saat sumber data berubah | Lebih banyak file kecil dibanding aplikasi satu folder |
| Interface repository di domain, implementasi di data | Memenuhi dependency rule; fake repository mudah dibuat untuk test | Perlu wiring provider per fitur |
| Record `(data, failure)` daripada `Either` | Tanpa dependency tambahan; eksplisit untuk dua hasil | Tidak ada combinators fungsional seperti `map/flatMap` |
| Riverpod sebagai DI | Sudah dipakai sejak Week 7; override provider di widget test mudah | Provider menjadi tempat wiring yang harus disiplin dijaga |
| Mock repository di data | Expo bisa didemokan tanpa jaringan/backend | Perlu penggantian nyata untuk produksi |
| API key Gemini disimpan di secure storage pengguna | Tidak ada secret di repo; setiap pengguna memakai key sendiri | Key tetap ada di perangkat dan bisa disalahgunakan bila perangkat tidak aman; produksi sebaiknya memakai proxy backend |
| Token dan API key memakai key terpisah | Logout tidak menghapus API key | Perlu disiplin saat membersihkan storage (tidak memakai `deleteAll`) |
| REST `generateContent` non-streaming | Implementasi sederhana; cukup untuk chat pendek | Tidak ada streaming token per token; menunggu respons penuh |
| Batas 3 konteks, 20 pesan, cache memori | Menekan biaya/panjang prompt dan request berulang | Cache hilang saat aplikasi ditutup; bukan riwayat persisten |
| Plugin-dependent code di `infrastructure` | `core`/`domain` tetap murni | `push_service.dart` belum terpakai di runtime |
| Timeout HTTP eksplisit di infrastructure | Menghindari request menggantung | Nilai 10 s/30 s belum diuji terhadap jaringan nyata |
| Preferensi UI di `SharedPreferences` | Cepat, cukup untuk bookmark/status baca/tema lokal | Tidak sinkron antarperangkat dan hilang saat data aplikasi dibersihkan |
| Tema terang/gelap di `infrastructure/theme.dart` | Token warna terpusat, kontras chip/tombol/kartu diatur eksplisit | Perubahan warna harus lewat tema agar konsisten |
| `StatefulShellRoute.indexedStack` | Navigasi bawah mempertahankan state tab dan mendukung deep link | Redirect logout harus mempertahankan `/login` sebagai rute top-level |
| FCM tidak diinisialisasi | Tidak ada konfigurasi Firebase untuk aplikasi final; menghindari crash saat start | Fitur push belum bisa didemokan sebagai fitur aktif |

## 7. Utang teknis dan batasan arsitektur

- Autentikasi mock belum memiliki expiry, refresh nyata, atau revocation; `buildApiClient`
  belum dipakai endpoint nyata.
- Pengumuman belum memiliki cache lokal/offline-first maupun backend; daftar dan detail
  selalu berasal dari mock repository.
- Bookmark, status baca, tema, dan preferensi notifikasi belum tersinkron ke akun.
- `PushService` belum dipanggil dari `main.dart`; deep link dari notifikasi belum diuji
  end-to-end.
- Tidak ada integration test untuk alur lintas layer; pengujian UI release dilakukan manual
  di emulator.
- Tidak ada limitasi ukuran daftar pengumuman karena data mock hanya 6 item; pencarian dan
  filter dilakukan di memori setelah daftar dimuat.
