import 'package:flutter_test/flutter_test.dart';
import 'package:week15_secure_demo/main.dart';
import 'package:week15_secure_demo/telemetry.dart';

import 'support/fakes.dart';

Future<void> _pumpApp(
  WidgetTester tester, {
  BetaTelemetry? telemetry,
  FakeTokenStore? tokenStore,
}) async {
  await tester.pumpWidget(
    MyApp(
      telemetry: telemetry ?? FakeTelemetry(),
      tokenStore: tokenStore ?? FakeTokenStore(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('counter bertambah saat tombol ditekan', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester);

    expect(find.text('Build count: 0'), findsOneWidget);
    expect(find.text('Build count: 1'), findsNothing);

    await tester.tap(find.text('Tambah hitungan'));
    await tester.pump();

    expect(find.text('Build count: 0'), findsNothing);
    expect(find.text('Build count: 1'), findsOneWidget);
  });

  testWidgets('tombol umpan balik mengirim event Analytics non-sensitif', (
    WidgetTester tester,
  ) async {
    final telemetry = FakeTelemetry();
    await _pumpApp(tester, telemetry: telemetry);

    await tester.tap(find.text('Kirim umpan balik beta'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 750));

    expect(telemetry.events, ['beta_feedback_sent:home']);
    expect(find.text('Feedback terkirim: 1'), findsOneWidget);
    expect(find.text('Event beta_feedback_sent terkirim'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('tombol uji mengirim error non-fatal ke Crashlytics', (
    WidgetTester tester,
  ) async {
    final telemetry = FakeTelemetry();
    await _pumpApp(tester, telemetry: telemetry);

    await tester.tap(find.text('Uji error non-fatal'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 750));

    expect(telemetry.errors, hasLength(1));
    expect(telemetry.errors.single, isA<StateError>());
    expect(
      telemetry.errors.single.toString(),
      contains('Uji error non-fatal Week 15'),
    );
    expect(
      find.text('Error non-fatal buatan dikirim ke Crashlytics'),
      findsOneWidget,
    );

    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('error sensitif dikirim dalam bentuk tersamarkan', (
    WidgetTester tester,
  ) async {
    final rawTelemetry = FakeTelemetry();
    final telemetry = SanitizingTelemetry(rawTelemetry);
    await _pumpApp(tester, telemetry: telemetry);

    await tester.ensureVisible(find.text('Uji redaksi log sensitif'));
    await tester.tap(find.text('Uji redaksi log sensitif'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 750));

    expect(rawTelemetry.errors, hasLength(1));
    final sent = rawTelemetry.errors.single;
    expect(sent, isA<SanitizedTelemetryError>());
    expect(sent.toString(), contains('[REDACTED_EMAIL]'));
    expect(sent.toString(), contains('Bearer [REDACTED]'));
    expect(sent.toString(), isNot(contains('demo-rahasia-123')));
    expect(sent.toString(), isNot(contains('uji@example.com')));
    expect(find.textContaining('Pratinjau redaksi:'), findsOneWidget);
    expect(
      find.text('Error uji terkirim dengan data sensitif tersamarkan'),
      findsOneWidget,
    );

    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets(
    'sesi demo tersimpan, nilai token tidak tampil, logout menghapus',
    (WidgetTester tester) async {
      final store = FakeTokenStore();
      await _pumpApp(tester, tokenStore: store);

      expect(find.text('Status sesi: tidak ada'), findsOneWidget);

      await tester.ensureVisible(find.text('Masuk sesi demo'));
      await tester.tap(find.text('Masuk sesi demo'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 750));

      expect(find.text('Status sesi: aktif'), findsOneWidget);
      final savedAccess = await store.readAccess();
      final savedRefresh = store.savedRefresh;
      expect(savedAccess, isNotNull);
      expect(savedAccess, startsWith('demo-access-'));
      expect(savedRefresh, startsWith('demo-refresh-'));
      expect(find.textContaining(savedAccess!), findsNothing);
      expect(find.textContaining(savedRefresh!), findsNothing);
      expect(
        find.text('Token demo disimpan di secure storage'),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Logout dan hapus token'));
      await tester.tap(find.text('Logout dan hapus token'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 750));

      expect(find.text('Status sesi: tidak ada'), findsOneWidget);
      expect(await store.readAccess(), isNull);
      expect(store.savedRefresh, isNull);
      expect(
        find.text('Sesi demo dihapus dari secure storage'),
        findsOneWidget,
      );

      await tester.pump(const Duration(seconds: 5));
    },
  );

  testWidgets('kegagalan secure storage tidak mengaktifkan sesi', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MyApp(telemetry: FakeTelemetry(), tokenStore: FailingTokenStore()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Status sesi: tidak ada'), findsOneWidget);

    await tester.ensureVisible(find.text('Masuk sesi demo'));
    await tester.tap(find.text('Masuk sesi demo'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 750));

    expect(find.text('Status sesi: tidak ada'), findsOneWidget);
    expect(find.text('Gagal menyimpan token demo'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
  });
}
