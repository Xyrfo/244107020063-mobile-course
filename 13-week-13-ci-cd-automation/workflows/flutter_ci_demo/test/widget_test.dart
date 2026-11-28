import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_ci_demo/main.dart';

void main() {
  testWidgets('counter bertambah saat tombol ditekan', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Build count: 0'), findsOneWidget);
    expect(find.text('Build count: 1'), findsNothing);

    await tester.tap(find.text('Tambah hitungan'));
    await tester.pump();

    expect(find.text('Build count: 0'), findsNothing);
    expect(find.text('Build count: 1'), findsOneWidget);
  });
}
