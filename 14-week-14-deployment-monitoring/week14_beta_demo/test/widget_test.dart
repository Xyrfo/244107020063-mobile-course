import 'package:flutter_test/flutter_test.dart';

import 'package:week14_beta_demo/main.dart';
import 'package:week14_beta_demo/telemetry.dart';

class _FakeTelemetry implements BetaTelemetry {
  final List<String> events = [];
  final List<Object> errors = [];

  @override
  Future<void> logFeedbackSent({required String screenName}) async {
    events.add('beta_feedback_sent:$screenName');
  }

  @override
  Future<void> recordNonFatal(Object error, StackTrace stackTrace) async {
    errors.add(error);
  }
}

void main() {
  testWidgets('counter bertambah saat tombol ditekan', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(MyApp(telemetry: _FakeTelemetry()));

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
    final telemetry = _FakeTelemetry();
    await tester.pumpWidget(MyApp(telemetry: telemetry));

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
    final telemetry = _FakeTelemetry();
    await tester.pumpWidget(MyApp(telemetry: telemetry));

    await tester.tap(find.text('Uji error non-fatal'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 750));

    expect(telemetry.errors, hasLength(1));
    expect(telemetry.errors.single, isA<StateError>());
    expect(
      find.text('Error non-fatal buatan dikirim ke Crashlytics'),
      findsOneWidget,
    );

    await tester.pump(const Duration(seconds: 5));
  });
}
