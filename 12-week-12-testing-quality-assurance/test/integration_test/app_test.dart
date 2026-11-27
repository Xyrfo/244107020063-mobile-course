import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:week7_campus_notify/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('alur login hingga membuka asisten AI', (tester) async {
    app.main();
    await tester.pumpAndSettle();

    expect(find.text('Masuk'), findsOneWidget);
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Asisten AI'), findsOneWidget);
    await tester.tap(find.byTooltip('Asisten AI'));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada percakapan.'), findsOneWidget);
  });
}
