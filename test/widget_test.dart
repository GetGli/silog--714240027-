import 'package:flutter_test/flutter_test.dart';

import 'package:silog_app/main.dart';

void main() {
  testWidgets('SiLog app loads', (WidgetTester tester) async {
    await tester.pumpWidget(const SiLogApp());

    expect(find.text('Sistem Informasi Logistik'), findsOneWidget);
    expect(find.text('Lingkungan pengembangan siap digunakan'), findsOneWidget);
  });
}