import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:jewelleryapp/core/theme/app_theme.dart';
import 'package:jewelleryapp/data/app_store.dart';
import 'package:jewelleryapp/data/mock_data.dart';
import 'package:jewelleryapp/features/auth/otp_login_screen.dart';
import 'package:jewelleryapp/features/catalog/catalog_screen.dart';
import 'package:jewelleryapp/features/digital_gold/digital_gold_screen.dart';
import 'package:jewelleryapp/features/gold_sip/gold_sip_screen.dart';
import 'package:jewelleryapp/features/home/home_screen.dart';
import 'package:jewelleryapp/features/product/product_detail_screen.dart';
import 'package:jewelleryapp/features/rates/live_rates_sheet.dart';
import 'package:jewelleryapp/features/shell/main_shell.dart';
import 'package:jewelleryapp/features/splash/splash_screen.dart';
import 'package:jewelleryapp/features/tools/book_gold_screen.dart';
import 'package:jewelleryapp/features/tools/custom_order_screen.dart';
import 'package:jewelleryapp/features/tools/gift_card_screen.dart';
import 'package:jewelleryapp/features/tools/notifications_sheet.dart';
import 'package:jewelleryapp/features/tools/rate_calculator_screen.dart';
import 'package:jewelleryapp/features/tools/ring_sizer_screen.dart';
import 'package:jewelleryapp/features/tools/store_locator_screen.dart';
import 'package:jewelleryapp/features/wallet/bag_screen.dart';
import 'package:jewelleryapp/features/wallet/transactions_screen.dart';
import 'package:jewelleryapp/features/wallet/wallet_screen.dart';

Widget _wrap(AppStore store, Widget child) {
  return AppScope(
    store: store,
    child: MaterialApp(
      theme: buildAppTheme(),
      home: child,
    ),
  );
}

void _setPhoneSize(WidgetTester tester, Size logical, {double dpr = 3.0}) {
  tester.view.physicalSize = Size(logical.width * dpr, logical.height * dpr);
  tester.view.devicePixelRatio = dpr;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  final screens = <String, Widget Function(AppStore)>{
    'SplashScreen': (_) => SplashScreen(onComplete: () {}),
    'OtpLoginScreen': (_) => OtpLoginScreen(onAuthenticated: () {}),
    'MainShell': (_) => MainShell(onLogout: () {}),
    'HomeScreen': (_) => HomeScreen(onOpenDrawer: () {}),
    'CatalogScreen': (_) => const CatalogScreen(),
    'ProductDetailScreen (Polki)': (_) =>
        ProductDetailScreen(product: MockData.products[0]),
    'ProductDetailScreen (Ring)': (_) =>
        ProductDetailScreen(product: MockData.products[1]),
    'ProductDetailScreen (Coin)': (_) =>
        ProductDetailScreen(product: MockData.products[8]),
    'DigitalGoldScreen': (_) => const DigitalGoldScreen(),
    'GoldSipScreen': (_) => const GoldSipScreen(),
    'WalletScreen': (_) => const WalletScreen(),
    'TransactionsScreen': (_) => const TransactionsScreen(),
    'BagScreen (empty)': (_) => const BagScreen(),
    'BagScreen (with items)': (s) {
      if (s.bag.isEmpty) {
        s.addToBag(MockData.products[0]);
        s.addToBag(MockData.products[1]);
      }
      return const BagScreen();
    },
    'RateCalculatorScreen': (_) => const RateCalculatorScreen(),
    'RingSizerScreen': (_) => const RingSizerScreen(),
    'BookGoldScreen': (_) => const BookGoldScreen(),
    'GiftCardScreen': (_) => const GiftCardScreen(),
    'CustomOrderScreen': (_) => const CustomOrderScreen(),
    'StoreLocatorScreen': (_) => const StoreLocatorScreen(),
  };

  for (final entry in screens.entries) {
    testWidgets('UI audit (360x780): ${entry.key}', (tester) async {
      _setPhoneSize(tester, const Size(360, 780));
      final store = AppStore()..loginWithOtp('7600067036');
      addTearDown(store.dispose);

      await tester.pumpWidget(_wrap(store, entry.value(store)));
      await tester.pump(
        entry.key == 'SplashScreen'
            ? const Duration(milliseconds: 2600)
            : const Duration(milliseconds: 600),
      );
    });
  }

  testWidgets('UI audit (360x780): NotificationsSheet', (tester) async {
    _setPhoneSize(tester, const Size(360, 780));
    final store = AppStore()..loginWithOtp('7600067036');
    addTearDown(store.dispose);

    await tester.pumpWidget(_wrap(
      store,
      Scaffold(
        body: Builder(
          builder: (ctx) => Center(
            child: ElevatedButton(
              onPressed: () => showNotificationsSheet(ctx),
              child: const Text('Open Notifs'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Open Notifs'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Notifications'), findsOneWidget);
  });

  testWidgets('UI audit (360x780): OTP step 2 + Drawer + LiveRatesSheet', (tester) async {
    _setPhoneSize(tester, const Size(360, 780));
    final store = AppStore()..loginWithOtp('7600067036');
    addTearDown(store.dispose);

    // OTP Step 2
    await tester.pumpWidget(_wrap(store, OtpLoginScreen(onAuthenticated: () {})));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Send OTP'));
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump(const Duration(milliseconds: 400));

    // Drawer on MainShell
    await tester.pumpWidget(_wrap(store, MainShell(onLogout: () {})));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pump(const Duration(milliseconds: 500));

    // Live Rates Sheet
    await tester.pumpWidget(_wrap(
      store,
      Scaffold(
        key: const ValueKey('rates_host'),
        body: Builder(
          builder: (ctx) => Center(
            child: ElevatedButton(
              onPressed: () => showLiveRatesSheet(ctx),
              child: const Text('Open Rates'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Open Rates'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Bullion Rates & Alerts'), findsOneWidget);
  });
}
