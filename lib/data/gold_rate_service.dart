import 'dart:convert';
import 'dart:math';

import 'models.dart';
import 'rate_fetcher_stub.dart'
    if (dart.library.io) 'rate_fetcher_io.dart';

/// Fetches live XAU/XAG spot prices in USD, converts to Indian retail parity (INR),
/// and falls back cleanly to realistic Dec 2026 Indian bullion rates when offline.
class GoldRateService {
  static const double _troyOunceGrams = 31.1034768;
  // Approximate Indian landed retail parity multiplier (import duty + local bullion spread).
  static const double _indianGoldParity = 1.075;
  static const double _indianSilverParity = 1.085;

  static MetalRates baseline() {
    return MetalRates(
      gold24kPer10g: 125360,
      gold22kPer10g: 114874,
      gold18kPer10g: 94772,
      silver999PerKg: 155371,
      goldChangePct: 0.64,
      silverChangePct: 1.18,
      updatedAt: DateTime.now(),
      isLiveApi: false,
      goldHistory: const [
        121800, 122350, 122120, 122900, 123450, 123100,
        123880, 124250, 124050, 124720, 125010, 125360,
      ],
      silverHistory: const [
        148200, 149100, 148850, 150200, 151100, 150600,
        152300, 152950, 153600, 154100, 154820, 155371,
      ],
    );
  }

  Future<MetalRates> fetchLatest(MetalRates current) async {
    try {
      final results = await Future.wait([
        fetchJsonText('https://api.gold-api.com/price/XAU'),
        fetchJsonText('https://api.gold-api.com/price/XAG'),
        fetchJsonText('https://open.er-api.com/v6/latest/USD'),
      ]);

      final xauRaw = results[0];
      final xagRaw = results[1];
      final fxRaw = results[2];

      if (xauRaw == null || xagRaw == null) {
        return current.copyWith(updatedAt: DateTime.now());
      }

      final xauJson = jsonDecode(xauRaw) as Map<String, dynamic>;
      final xagJson = jsonDecode(xagRaw) as Map<String, dynamic>;
      final xauUsd = (xauJson['price'] as num?)?.toDouble();
      final xagUsd = (xagJson['price'] as num?)?.toDouble();

      double usdInr = 85.8;
      if (fxRaw != null) {
        final fxJson = jsonDecode(fxRaw) as Map<String, dynamic>;
        final rates = fxJson['rates'] as Map<String, dynamic>?;
        final parsed = (rates?['INR'] as num?)?.toDouble();
        if (parsed != null && parsed > 60 && parsed < 140) {
          usdInr = parsed;
        }
      }

      if (xauUsd == null || xagUsd == null || xauUsd < 500 || xagUsd < 5) {
        return current.copyWith(updatedAt: DateTime.now());
      }

      final gold24k10g =
          ((xauUsd / _troyOunceGrams) * 10.0 * usdInr * _indianGoldParity)
              .roundToDouble();
      final gold22k10g = (gold24k10g * (22 / 24)).roundToDouble();
      final gold18k10g = (gold24k10g * (18 / 24)).roundToDouble();
      final silver1kg =
          ((xagUsd / _troyOunceGrams) * 1000.0 * usdInr * _indianSilverParity)
              .roundToDouble();

      final nextGoldHistory = [...current.goldHistory.skip(1), gold24k10g];
      final nextSilverHistory = [...current.silverHistory.skip(1), silver1kg];

      return MetalRates(
        gold24kPer10g: gold24k10g,
        gold22kPer10g: gold22k10g,
        gold18kPer10g: gold18k10g,
        silver999PerKg: silver1kg,
        goldChangePct: current.goldChangePct,
        silverChangePct: current.silverChangePct,
        updatedAt: DateTime.now(),
        isLiveApi: true,
        goldHistory: nextGoldHistory,
        silverHistory: nextSilverHistory,
      );
    } catch (_) {
      return current.copyWith(updatedAt: DateTime.now());
    }
  }

  /// Applies a realistic gentle market micro-tick for live showroom demos.
  MetalRates simulateTick(MetalRates current, Random rng) {
    final gDelta = (rng.nextInt(140) - 62).toDouble();
    final sDelta = (rng.nextInt(260) - 118).toDouble();
    final g24 = (current.gold24kPer10g + gDelta).clamp(115000.0, 140000.0);
    final s999 = (current.silver999PerKg + sDelta).clamp(140000.0, 175000.0);
    final baseG = current.goldHistory.first;
    final baseS = current.silverHistory.first;
    return current.copyWith(
      gold24kPer10g: g24.roundToDouble(),
      gold22kPer10g: (g24 * (22 / 24)).roundToDouble(),
      gold18kPer10g: (g24 * (18 / 24)).roundToDouble(),
      silver999PerKg: s999.roundToDouble(),
      goldChangePct: ((g24 - baseG) / baseG) * 100.0,
      silverChangePct: ((s999 - baseS) / baseS) * 100.0,
      updatedAt: DateTime.now(),
    );
  }
}
