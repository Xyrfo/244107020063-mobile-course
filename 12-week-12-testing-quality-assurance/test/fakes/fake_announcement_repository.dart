import 'package:week7_campus_notify/core/failures.dart';
import 'package:week7_campus_notify/features/announcements/domain/entities/announcement.dart';
import 'package:week7_campus_notify/features/announcements/domain/repositories/announcement_repository.dart';

class FakeAnnouncementRepository implements AnnouncementRepository {
  const FakeAnnouncementRepository({
    this.items = const <Announcement>[],
    this.failure,
  });

  final List<Announcement> items;
  final Failure? failure;

  @override
  Future<({List<Announcement> announcements, Failure? failure})>
  fetchAnnouncements() async {
    if (failure != null) {
      return (announcements: const <Announcement>[], failure: failure);
    }
    return (announcements: items, failure: null);
  }

  @override
  Future<({Announcement? announcement, Failure? failure})> fetchAnnouncement(
    String id,
  ) async {
    final match = items.where((item) => item.id == id).toList();
    if (match.isEmpty) {
      return (
        announcement: null,
        failure: const AnnouncementFailure('Tidak ditemukan.'),
      );
    }
    return (announcement: match.first, failure: null);
  }
}
