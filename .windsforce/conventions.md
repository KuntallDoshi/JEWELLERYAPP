# Aurelia Jewels: Engineering Conventions

All WindsForce skills follow this file. To change it, add an ADR first.

## Folder layout
```
lib/
  main.dart                 # App entry point, orientation/overlay, AppScope + MaterialApp
  core/
    theme/app_theme.dart    # Dual-tone obsidian/ivory/champagne tokens, typography, motion curves
    utils/formatters.dart   # Pure INR formatting (₹1,25,360), weights, dates, relative time
    widgets/                # Reusable luxury primitives (shimmer, dust particles, glass nav,
                            #   sparkline chart, brand crest, pressable spring, animated price)
  data/
    models.dart             # Immutable domain models (Rates, Product, BagItem, SipPlan, Txn...)
    mock_data.dart          # Curated luxury catalog, banners, schemes, FAQs, stores, reviews
    gold_rate_service.dart  # Live XAU/XAG spot fetcher + web stub + safe INR fallback
    rate_fetcher_io.dart    # dart:io HttpClient implementation (mobile/desktop)
    rate_fetcher_stub.dart  # Safe stub for web compilation
    app_store.dart          # ChangeNotifier state container + AppScope InheritedNotifier
  features/
    splash/                 # Animated crest reveal + aura launch screen
    auth/                   # Mobile OTP login, 6-box spring input, countdown, verified burst
    shell/                  # Floating glass pill bottom nav + animated tab container + drawer
    home/                   # Editorial home feed, hero carousel, live rate card, stories
    rates/                  # Live rate detail modal, 7D/30D/1Y trend chart, price alerts
    catalog/                # Full product catalog, search, category/purity/sort filter sheets
    product/                # Product detail, karat switcher, live price breakup, size & visit
    digital_gold/           # Obsidian vault, Buy/Lease/Redeem, 5-min lock timer, FAQ accordion
    gold_sip/               # 11+1 / 7+1 / 18+1 schemes, interactive SIP calculator, enrollment
    wallet/                 # Jewel Coins wallet, transactions ledger, shopping bag & checkout
    tools/                  # Rate calculator, interactive Ring/Bangle sizer, Book My Gold,
                            #   E-Gift cards, Custom order, Store locator, Offers, Notifications
```

## Data layer
- Screens never hardcode prices or mutate collections directly; they read from `AppScope.of(context)` and invoke typed store actions (`buyDigitalGold`, `addToBag`, `enrollSip`, `toggleWishlist`, `createPriceAlert`, `calculateBreakup`).
- All metal/jewellery pricing flows through `PriceBreakup.calculate(...)` using current `MetalRates` so karat switches and live ticks update consistently everywhere.

## Naming
- Files: `snake_case.dart` grouped by feature (`*_screen.dart`, `*_sheet.dart`, `*_widgets.dart`).
- Branded tokens live in `AppColors`, `AppText`, `AppMotion`, `AppBrand`.
- Never embed secrets or API keys in Dart source.

## Errors & States
- Network failures in `GoldRateService` fail silently to safe demo rates with an honest status badge (`Live Market` vs `Live Demo Feed`).
- Every interactive view handles empty states (empty bag, zero search matches, no filtered txns), validation feedback (invalid phone/OTP shake), and instant confirmation feedback (haptics + animated success sheet / toast).

## Testing
- `flutter analyze` must pass with zero warnings/errors.
- `flutter test` covers pricing math (`PriceBreakup`), INR formatting, `AppStore` flows (OTP login, add to bag, Digital Gold credit, SIP enrollment), and core widget smoke tests.

## Performance & motion rules
- Animate `Transform`, `Opacity`, `CustomPaint` only where possible; use `tabularFigures` on all ticking prices and timers.
- Respect `MediaQuery.disableAnimations` when appropriate.
- Dispose every `AnimationController`, `Timer`, `ScrollController`, and `TextEditingController`.
- Keep tap targets ≥ 44×44 logical pixels.
