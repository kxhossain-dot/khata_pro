import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:khata_pro/main.dart';
import 'package:khata_pro/models/khata_models.dart';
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

  test('Clearing app data persists empty financial state and snapshots',
      () async {
    SharedPreferences.setMockInitialValues({});
    final store = KhataStore();
    await store.load();
    store.snapshots = [
      const CloudSnapshot(
        id: 'snapshot-1',
        label: 'Previous backup',
        sizeKb: 1,
        cashCount: 1,
        bakiCount: 0,
        payoutCount: 0,
        provider: 'drive',
        checksum: 'checksum',
      ),
    ];
    store.settings = store.settings.copyWith(lang: 'bn');

    await store.clearAllAppData();

    expect(store.transactions, isEmpty);
    expect(store.recipients, isEmpty);
    expect(store.bakiList, isEmpty);
    expect(store.budgets, isEmpty);
    expect(store.savingsGoals, isEmpty);
    expect(store.recurringBills, isEmpty);
    expect(store.snapshots, isEmpty);
    expect(store.totalCashIn, 0);
    expect(store.totalCashOut, 0);
    expect(store.netBalance, 0);
    expect(store.settings.lang, 'bn');

    final reloadedStore = KhataStore();
    await reloadedStore.load();
    expect(reloadedStore.transactions, isEmpty);
    expect(reloadedStore.snapshots, isEmpty);
    expect(reloadedStore.netBalance, 0);
    expect(reloadedStore.settings.lang, 'bn');
  });
}
