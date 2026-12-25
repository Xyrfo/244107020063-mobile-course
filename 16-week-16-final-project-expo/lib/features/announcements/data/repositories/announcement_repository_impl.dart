import '../../../../core/failures.dart';
import '../../domain/entities/announcement.dart';
import '../../domain/repositories/announcement_repository.dart';
import '../models/announcement_model.dart';

/// Implementasi repository pengumuman.
/// Saat ini memakai data mock; ganti sumbernya dengan Dio/API kapan saja
/// tanpa mengubah domain atau presentation.
class AnnouncementRepositoryImpl implements AnnouncementRepository {
  AnnouncementRepositoryImpl();

  static const _mockPayload = <Map<String, dynamic>>[
    {
      'id': '1',
      'title': 'Jadwal kuliah semester ini',
      'body':
          'Perkuliahan dan praktikum berjalan sesuai jadwal akademik. '
          'Pantau portal akademik secara berkala untuk memastikan tidak ada '
          'perubahan ruang kelas atau jadwal praktikum.',
      'category': 'akademik',
      'publishedAt': '2026-12-24T09:00:00',
      'isPinned': true,
      'readMinutes': 2,
    },
    {
      'id': '2',
      'title': 'Pemeliharaan sistem akademik',
      'body':
          'Layanan akademik akan dipelihara malam ini pukul 22.00-23.00. '
          'Simpan pekerjaan dan pengisian formulir sebelum layanan sementara '
          'tidak tersedia.',
      'category': 'sistem',
      'publishedAt': '2026-12-23T15:30:00',
      'isPinned': false,
      'readMinutes': 1,
    },
    {
      'id': '3',
      'title': 'Pengisian KRS semester ganjil',
      'body':
          'Pengisian KRS dibuka 5-10 Januari 2027 melalui portal akademik. '
          'Konsultasikan rencana studi dengan dosen wali sebelum mengisi agar '
          'beban mata kuliah tetap sesuai kurikulum.',
      'category': 'akademik',
      'publishedAt': '2026-12-22T10:15:00',
      'isPinned': false,
      'readMinutes': 2,
    },
    {
      'id': '4',
      'title': 'Seminar karier dan portofolio digital',
      'body':
          'Himpunan mahasiswa mengadakan seminar karier di Aula Polinema pada '
          'Sabtu, 10 Januari 2027 pukul 09.00. Pendaftaran gratis melalui '
          'sekretariat himpunan.',
      'category': 'kegiatan',
      'publishedAt': '2026-12-20T08:00:00',
      'isPinned': false,
      'readMinutes': 2,
    },
    {
      'id': '5',
      'title': 'Beasiswa prestasi semester genap',
      'body':
          'Pendaftaran beasiswa prestasi semester genap dibuka hingga '
          '31 Januari 2027. Siapkan transkrip nilai dan sertifikat prestasi '
          'sebagai dokumen pendukung.',
      'category': 'umum',
      'publishedAt': '2026-12-18T13:45:00',
      'isPinned': false,
      'readMinutes': 2,
    },
    {
      'id': '6',
      'title': 'Pembaruan aplikasi Campus Notify',
      'body':
          'Versi terbaru menghadirkan pencarian pengumuman, kategori, simpan '
          'pengumuman, status baca, dan mode gelap agar pengalaman membaca '
          'pengumuman semakin nyaman.',
      'category': 'sistem',
      'publishedAt': '2026-12-15T16:20:00',
      'isPinned': false,
      'readMinutes': 1,
    },
  ];

  @override
  Future<({List<Announcement> announcements, Failure? failure})>
  fetchAnnouncements() async {
    try {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      final announcements = _mockPayload
          .map((json) => AnnouncementModel.fromJson(json).toEntity())
          .toList();
      return (announcements: announcements, failure: null);
    } catch (e) {
      return (
        announcements: const <Announcement>[],
        failure: AnnouncementFailure('Gagal memuat pengumuman: $e'),
      );
    }
  }

  @override
  Future<({Announcement? announcement, Failure? failure})> fetchAnnouncement(
    String id,
  ) async {
    try {
      await Future<void>.delayed(const Duration(milliseconds: 200));
      final match = _mockPayload.firstWhere(
        (json) => json['id'] == id,
        orElse: () => const <String, dynamic>{},
      );
      if (match.isEmpty) {
        return (
          announcement: null,
          failure: const AnnouncementFailure(
            'Pengumuman tidak ditemukan (404).',
          ),
        );
      }
      return (
        announcement: AnnouncementModel.fromJson(match).toEntity(),
        failure: null,
      );
    } catch (e) {
      return (
        announcement: null,
        failure: AnnouncementFailure('Gagal memuat detail: $e'),
      );
    }
  }
}
