import 'routes.dart';

/// Mengubah data payload notifikasi menjadi rute aplikasi.
/// Fungsi murni tanpa dependensi Firebase agar mudah diuji.
String routeFromMessage(Map<String, dynamic> data) {
  final raw = data['route']?.toString().trim() ?? '';
  if (raw.isEmpty) return AppRoutes.home;
  return raw.startsWith('/') ? raw : '/$raw';
}

const _bulanIndonesia = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

/// Format tanggal ramah baca, mis. `24 Desember 2026`.
String formatTanggal(DateTime? date) {
  if (date == null) return '-';
  return '${date.day} ${_bulanIndonesia[date.month - 1]} ${date.year}';
}

/// Format jam 24 jam, mis. `09.05`.
String formatJam(DateTime date) {
  final jam = date.hour.toString().padLeft(2, '0');
  final menit = date.minute.toString().padLeft(2, '0');
  return '$jam.$menit';
}

/// Sapaan berdasarkan jam perangkat.
String sapaanWaktu(int hour) {
  if (hour < 11) return 'Selamat pagi';
  if (hour < 15) return 'Selamat siang';
  if (hour < 19) return 'Selamat sore';
  return 'Selamat malam';
}
