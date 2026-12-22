import 'package:flutter_test/flutter_test.dart';
import 'package:week15_secure_demo/telemetry.dart';

import 'support/fakes.dart';

void main() {
  test('redactSensitive menyamarkan bearer token dan email', () {
    const raw =
        'Permintaan gagal untuk uji@example.com dengan Authorization: '
        'Bearer demo-rahasia-123';

    final redacted = redactSensitive(raw);

    expect(redacted, contains('Bearer [REDACTED]'));
    expect(redacted, contains('[REDACTED_EMAIL]'));
    expect(redacted, isNot(contains('demo-rahasia-123')));
    expect(redacted, isNot(contains('uji@example.com')));
  });

  test('redactSensitive menyamarkan JWT dan pasangan key-value sensitif', () {
    const raw =
        'token=demo-token password: rahasia '
        'jwt=eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxIn0.signature123';

    final redacted = redactSensitive(raw);

    expect(redacted, contains('token=[REDACTED]'));
    expect(redacted, contains('password=[REDACTED]'));
    expect(redacted, isNot(contains('demo-token')));
    expect(redacted, isNot(contains('rahasia')));
    expect(redacted, isNot(contains('eyJhbGciOiJIUzI1NiJ9')));
  });

  test('redactSensitive tidak mengubah pesan error biasa', () {
    const raw = 'Uji error non-fatal Week 15';

    expect(redactSensitive(raw), raw);
  });

  test('SanitizingTelemetry tidak meneruskan token dan email mentah', () async {
    final delegate = FakeTelemetry();
    final telemetry = SanitizingTelemetry(delegate);

    await telemetry.recordNonFatal(
      StateError(
        'Gagal memanggil API untuk uji@example.com dengan Bearer '
        'demo-rahasia-123',
      ),
      StackTrace.current,
    );

    expect(delegate.errors, hasLength(1));
    final sent = delegate.errors.single;
    expect(sent, isA<SanitizedTelemetryError>());
    expect(sent.toString(), contains('[REDACTED_EMAIL]'));
    expect(sent.toString(), contains('Bearer [REDACTED]'));
    expect(sent.toString(), isNot(contains('uji@example.com')));
    expect(sent.toString(), isNot(contains('demo-rahasia-123')));
  });
}
