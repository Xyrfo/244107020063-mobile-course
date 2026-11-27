import 'package:flutter_test/flutter_test.dart';
import 'package:week7_campus_notify/core/format.dart';
import 'package:week7_campus_notify/core/routes.dart';

void main() {
  group('routeFromMessage', () {
    test('mengembalikan home jika route kosong', () {
      expect(routeFromMessage(const {}), AppRoutes.home);
    });

    test('menambahkan slash pada route relatif', () {
      expect(
        routeFromMessage(const {'route': 'pengumuman/1'}),
        '/pengumuman/1',
      );
    });

    test('mempertahankan route absolut', () {
      expect(routeFromMessage(const {'route': '/chat'}), '/chat');
    });

    test('memangkas spasi di sekitar route', () {
      expect(routeFromMessage(const {'route': '  /note/42  '}), '/note/42');
    });
  });
}
