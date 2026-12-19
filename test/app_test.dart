import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_app/app.dart';
import 'package:wallet_app/models/entry.dart';
import 'package:wallet_app/state/wallet.dart';

import 'support/fake_store.dart';

void main() {
  Future<void> openApp(WidgetTester tester, FakeStore store) async {
    tester.view.physicalSize = const Size(411, 890);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(WalletApp(wallet: Wallet(store: store)));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  FakeStore readyStore() => FakeStore({'income': '10000', 'target': '4000'});

  Future<void> addEntry(
    WidgetTester tester,
    String title,
    String amount,
  ) async {
    await tap(tester, 'إضافة عملية');
    await tester.enterText(field('المبلغ'), amount);
    await tester.enterText(field('الوصف'), title);
    await tap(tester, 'حفظ المصروف');
  }

  testWidgets('setup rejects bad input, then opens the wallet', (tester) async {
    await openApp(tester, FakeStore());
    await tap(tester, 'دخول إلى محفظتي');
    expect(find.text('أدخل مبلغًا صحيحًا'), findsOneWidget);

    await tester.enterText(field('الدخل الشهري'), '٩٠٠٠');
    await tap(tester, 'دخول إلى محفظتي');
    expect(find.text('المتبقي هذا الشهر'), findsOneWidget);
    expect(find.text('9000 ج.م'), findsWidgets);
    expect(
      Directionality.of(tester.element(find.text('المتبقي هذا الشهر'))),
      TextDirection.rtl,
    );
  });

  testWidgets('setup does not overflow when the keyboard is open', (
    tester,
  ) async {
    await openApp(tester, FakeStore());
    tester.view.viewInsets = const FakeViewPadding(bottom: 500);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('an entry can be added, analysed and swiped away', (
    tester,
  ) async {
    await openApp(tester, readyStore());
    await addEntry(tester, 'غداء', '٤٠٠٠');
    expect(find.text('6000 ج.م'), findsOneWidget);

    await tap(tester, 'التحليل');
    expect(find.textContaining('أنفقت 40% من دخلك على طعام'), findsOneWidget);

    await tap(tester, 'العمليات');
    // Right-to-left, so deleting is a swipe to the right.
    await tester.drag(find.text('غداء'), const Offset(400, 0));
    await tester.pumpAndSettle();
    expect(find.text('غداء'), findsNothing);
    expect(find.text('لا توجد عمليات في هذا الشهر.'), findsOneWidget);
  });

  testWidgets('adding an entry requires an amount and a description', (
    tester,
  ) async {
    await openApp(tester, readyStore());
    await tap(tester, 'إضافة عملية');
    await tap(tester, 'حفظ المصروف');
    expect(find.text('أدخل مبلغًا صحيحًا'), findsOneWidget);
    expect(find.text('أدخل وصفًا للعملية'), findsOneWidget);
  });

  testWidgets('the date picker opens in Arabic', (tester) async {
    await openApp(tester, readyStore());
    await tap(tester, 'إضافة عملية');
    await tap(tester, 'التاريخ');
    expect(find.text('اختيار التاريخ'), findsOneWidget);
  });

  testWidgets('a goal can be created and funded', (tester) async {
    await openApp(tester, readyStore());
    await tap(tester, 'الأهداف');
    await tap(tester, 'إنشاء هدف جديد');
    await tester.enterText(field('اسم الهدف'), 'سفر');
    await tester.enterText(field('المبلغ المطلوب'), '5000');
    await tap(tester, 'حفظ الهدف');
    await tap(tester, 'إضافة ادخار');
    await tester.enterText(field('المبلغ'), '1250');
    await tap(tester, 'حفظ');
    expect(find.text('1250 ج.م من 5000 ج.م'), findsOneWidget);
    expect(find.text('25%'), findsOneWidget);
  });

  testWidgets('settings keep decimals and reject negative amounts', (
    tester,
  ) async {
    await openApp(tester, FakeStore({'income': '1000.75'}));
    await tap(tester, 'حسابي');
    await tap(tester, 'الدخل الشهري');
    expect(find.text('1000.75'), findsOneWidget);

    await tester.enterText(field('هدف الادخار'), '-5');
    await tap(tester, 'حفظ');
    expect(find.text('أدخل مبلغًا صحيحًا'), findsOneWidget);

    await tester.enterText(field('هدف الادخار'), '200');
    await tap(tester, 'حفظ');
    expect(find.text('200 ج.م'), findsOneWidget);
  });

  testWidgets('a failed load shows an error and can be retried', (
    tester,
  ) async {
    final store = readyStore()..values['goals'] = 'broken';
    await openApp(tester, store);
    expect(find.text('تعذّر تحميل بيانات محفظتك.'), findsOneWidget);

    store.values.remove('goals');
    await tap(tester, 'إعادة المحاولة');
    expect(find.text('المتبقي هذا الشهر'), findsOneWidget);
  });

  testWidgets('a double tap saves an entry only once', (tester) async {
    final store = FakeStore({
      'income': '10000',
    }, const Duration(milliseconds: 50));
    await openApp(tester, store);
    await tap(tester, 'إضافة عملية');
    await tester.enterText(field('المبلغ'), '5');
    await tester.enterText(field('الوصف'), 'قهوة');
    await tester.tap(find.text('حفظ المصروف'));
    await tester.pump(const Duration(milliseconds: 20));
    await tester.tap(find.text('حفظ المصروف'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('المتبقي هذا الشهر'), findsOneWidget);
    expect(find.text('قهوة'), findsOneWidget);
  });

  for (final (amount, textScale) in [(20000.0, 2.0), (123456789012.55, 1.0)]) {
    testWidgets('every tab fits $amount at text scale $textScale', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final store = FakeStore();
      final wallet = Wallet(store: store);
      await wallet.updateSettings(income: amount, savingsTarget: amount);
      await wallet.addGoal(name: 'سفر', target: amount);
      await wallet.addEntry(
        title: 'إيجار',
        amount: amount,
        date: DateTime.now(),
        category: 'فواتير',
        kind: EntryKind.expense,
      );
      await openApp(tester, store);
      for (final tab in ['العمليات', 'التحليل', 'حسابي', 'الرئيسية']) {
        await tap(tester, tab);
      }
      await tap(tester, 'الأهداف');
      expect(find.text('سفر'), findsOneWidget);
    });
  }
}
