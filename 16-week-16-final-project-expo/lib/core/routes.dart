/// Rute aplikasi terpusat agar mudah dipakai router dan payload notifikasi.
class AppRoutes {
  const AppRoutes._();

  static const login = '/login';
  static const home = '/';
  static const saved = '/tersimpan';
  static const profile = '/profil';
  static const chat = '/chat';
  static const announcement = '/pengumuman';

  static String announcementDetail(String id) => '$announcement/$id';
}
