import 'package:flutter_test/flutter_test.dart';

import 'package:najm_modem/main.dart';

void main() {
  testWidgets('app renders the router login screen', (tester) async {
    await tester.pumpWidget(const NajmModemApp());

    expect(find.text('مودم نجم'), findsWidgets);
    expect(find.text('دخول إلى الراوتر'), findsOneWidget);
  });
}
