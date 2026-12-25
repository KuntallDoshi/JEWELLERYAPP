import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:jewelleryapp/core/utils/formatters.dart';
import 'package:jewelleryapp/data/app_store.dart';
import 'package:jewelleryapp/data/models.dart';
import 'package:jewelleryapp/main.dart';

void main() {
  test('Indian currency formatter groups lakhs and crores properly', () {
    expect(Fmt.inr(125360), '₹1,25,360');
    expect(Fmt.inr(999), '₹999');
    expect(Fmt.inr(12345678), '₹1,23,45,678');
    expect(Fmt.timer(298), '04:58');
  });

  test('PriceBreakup computes metal, making, stone, and 3% GST accurately', () {
    final b = PriceBreakup.calculate(
      weightGrams: 10,
      ratePerGram: 10000,
      makingPercent: 10,
      stoneCharges: 5000,
    );
    expect(b.metalValue, 100000);
    expect(b.makingCharges, 10000);
    expect(b.gst, closeTo(3450, 0.01));
    expect(b.total, closeTo(118450, 0.01));
  });

  test('AppStore credits digital gold vault and transaction ledger', () {
    final store = AppStore();
    final initialGold = store.goldVaultGrams;
    final initialTxns = store.transactions.length;
    store.buyDigitalMetal(isGold: true, grams: 1.5, totalPayable: 19368);
    expect(store.goldVaultGrams, closeTo(initialGold + 1.5, 0.0001));
    expect(store.transactions.length, initialTxns + 1);
    store.dispose();
  });

  testWidgets('Full demo navigation smoke test across all 5 tabs', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const AureliaJewelsApp());
    expect(find.text('AURELIA'), findsOneWidget);

    // Advance past Splash into OTP Login
    await tester.pump(const Duration(milliseconds: 2600));
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('Send OTP'), findsOneWidget);

    // Skip Demo -> Home
    await tester.tap(find.text('Skip Demo'));
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('LIVE GOLD & SILVER RATE'), findsOneWidget);

    // Switch through Catalog, Digi Gold, Gold SIP, and Wallet
    for (final tab in const ['Catalog', 'Digi Gold', 'Gold SIP', 'Wallet']) {
      await tester.tap(find.text(tab));
      await tester.pump(const Duration(milliseconds: 450));
    }
    expect(find.text('Wallet & Coins'), findsOneWidget);
  });
}
