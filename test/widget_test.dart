import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:khata_pro/main.dart';
import 'package:khata_pro/services/khata_store.dart';

void main() {
  test('Calculator expression evaluator handles precedence safely', () {
    expect(KhataStore.evaluateExpression('1500+250×2'), 2000);
    expect(KhataStore.evaluateExpression('1000÷4'), 250);
    expect(KhataStore.evaluateExpression('10÷0'), 0);
  });

  testWidgets('App loads dashboard &amp; demo seed cleanly', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = KhataStore();
    await store.load();

    await tester.pumpWidget(KhataApp(store: store));
    await tester.pumpAndSettle();

    expect(find.text('Khata Pro'), findsOneWidget);
    expect(store.recipients.isNotEmpty, true);
    expect(store.totalPayouts, greaterThan(0));
  });
}
