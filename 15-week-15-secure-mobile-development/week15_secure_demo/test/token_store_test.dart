import 'package:flutter_test/flutter_test.dart';
import 'package:week15_secure_demo/token_store.dart';

import 'support/fakes.dart';

void main() {
  test('logout menghapus token akses dan refresh', () async {
    final store = FakeTokenStore();
    await store.save('access', 'refresh');
    await store.clear();

    expect(await store.readAccess(), isNull);
    expect(store.savedRefresh, isNull);
  });

  test('save menyimpan pasangan token untuk sesi aktif', () async {
    final store = FakeTokenStore();
    expect(await store.readAccess(), isNull);

    await store.save('akses-baru', 'refresh-baru');

    expect(await store.readAccess(), 'akses-baru');
    expect(store.savedRefresh, 'refresh-baru');
  });

  test('save menimpa token lama setelah login ulang', () async {
    final store = FakeTokenStore();
    await store.save('akses-lama', 'refresh-lama');
    await store.save('akses-baru', 'refresh-baru');

    expect(await store.readAccess(), 'akses-baru');
    expect(store.savedRefresh, 'refresh-baru');
  });

  test('kontrak TokenStore kompatibel dengan implementasi secure storage', () {
    expect(SecureTokenStore(), isA<TokenStore>());
  });
}
