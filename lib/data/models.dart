import 'package:material_ui/material_ui.dart';

/// Metal purity options used across rates, catalog, and calculator.
enum MetalType {
  gold24k('24KT Gold', '999', 1.0, '10 gm'),
  gold22k('22KT Gold', '916', 22 / 24, '10 gm'),
  gold18k('18KT Gold', '750', 18 / 24, '10 gm'),
  silver999('Silver 999', '999', 1.0, '1000 gm');

  const MetalType(this.label, this.hallmark, this.purityFactor, this.unitLabel);

  final String label;
  final String hallmark;
  final double purityFactor;
  final String unitLabel;
}

/// Live bullion rate snapshot.
class MetalRates {
  const MetalRates({
    required this.gold24kPer10g,
    required this.gold22kPer10g,
    required this.gold18kPer10g,
    required this.silver999PerKg,
    required this.goldChangePct,
    required this.silverChangePct,
    required this.updatedAt,
    required this.isLiveApi,
    required this.goldHistory,
    required this.silverHistory,
  });

  final double gold24kPer10g;
  final double gold22kPer10g;
  final double gold18kPer10g;
  final double silver999PerKg;
  final double goldChangePct;
  final double silverChangePct;
  final DateTime updatedAt;
  final bool isLiveApi;
  final List<double> goldHistory;
  final List<double> silverHistory;

  double ratePerGram(MetalType metal) => switch (metal) {
    MetalType.gold24k => gold24kPer10g / 10.0,
    MetalType.gold22k => gold22kPer10g / 10.0,
    MetalType.gold18k => gold18kPer10g / 10.0,
    MetalType.silver999 => silver999PerKg / 1000.0,
  };

  double displayRate(MetalType metal) => switch (metal) {
    MetalType.gold24k => gold24kPer10g,
    MetalType.gold22k => gold22kPer10g,
    MetalType.gold18k => gold18kPer10g,
    MetalType.silver999 => silver999PerKg,
  };

  MetalRates copyWith({
    double? gold24kPer10g,
    double? gold22kPer10g,
    double? gold18kPer10g,
    double? silver999PerKg,
    double? goldChangePct,
    double? silverChangePct,
    DateTime? updatedAt,
    bool? isLiveApi,
    List<double>? goldHistory,
    List<double>? silverHistory,
  }) => MetalRates(
    gold24kPer10g: gold24kPer10g ?? this.gold24kPer10g,
    gold22kPer10g: gold22kPer10g ?? this.gold22kPer10g,
    gold18kPer10g: gold18kPer10g ?? this.gold18kPer10g,
    silver999PerKg: silver999PerKg ?? this.silver999PerKg,
    goldChangePct: goldChangePct ?? this.goldChangePct,
    silverChangePct: silverChangePct ?? this.silverChangePct,
    updatedAt: updatedAt ?? this.updatedAt,
    isLiveApi: isLiveApi ?? this.isLiveApi,
    goldHistory: goldHistory ?? this.goldHistory,
    silverHistory: silverHistory ?? this.silverHistory,
  );
}

/// Pure transparent Indian jewellery price breakdown (includes 3% GST).
class PriceBreakup {
  const PriceBreakup({
    required this.metalValue,
    required this.makingCharges,
    required this.stoneCharges,
    required this.otherCharges,
    required this.gst,
    required this.total,
  });

  final double metalValue;
  final double makingCharges;
  final double stoneCharges;
  final double otherCharges;
  final double gst;
  final double total;

  factory PriceBreakup.calculate({
    required double weightGrams,
    required double ratePerGram,
    required double makingPercent,
    double stoneCharges = 0,
    double otherCharges = 0,
    double gstPercent = 3.0,
  }) {
    final metalValue = weightGrams * ratePerGram;
    final making = metalValue * (makingPercent / 100.0);
    final subtotal = metalValue + making + stoneCharges + otherCharges;
    final gst = subtotal * (gstPercent / 100.0);
    return PriceBreakup(
      metalValue: metalValue,
      makingCharges: making,
      stoneCharges: stoneCharges,
      otherCharges: otherCharges,
      gst: gst,
      total: subtotal + gst,
    );
  }
}

enum ProductCategory {
  all('All'),
  bridal('Bridal'),
  necklaces('Necklaces'),
  rings('Rings'),
  earrings('Earrings'),
  bangles('Bangles'),
  mangalsutra('Mangalsutra'),
  coins('Coins'),
  silver('Silver');

  const ProductCategory(this.label);
  final String label;
}

class JewelleryProduct {
  const JewelleryProduct({
    required this.id,
    required this.sku,
    required this.name,
    required this.subtitle,
    required this.category,
    required this.metal,
    required this.weightGrams,
    required this.makingPercent,
    required this.stoneCharges,
    required this.imageAsset,
    required this.description,
    required this.occasion,
    required this.rating,
    required this.reviewCount,
    this.badge,
    this.availableSizes = const [],
    this.availableMetals = const [],
    this.diamondCarats,
  });

  final String id;
  final String sku;
  final String name;
  final String subtitle;
  final ProductCategory category;
  final MetalType metal;
  final double weightGrams;
  final double makingPercent;
  final double stoneCharges;
  final String imageAsset;
  final String description;
  final String occasion;
  final double rating;
  final int reviewCount;
  final String? badge;
  final List<String> availableSizes;
  final List<MetalType> availableMetals;
  final String? diamondCarats;

  PriceBreakup priceWith(MetalRates rates, {MetalType? selectedMetal}) {
    final activeMetal = selectedMetal ?? metal;
    final stoneFactor = activeMetal == MetalType.gold18k ? 1.0 : 0.92;
    return PriceBreakup.calculate(
      weightGrams: weightGrams,
      ratePerGram: rates.ratePerGram(activeMetal),
      makingPercent: makingPercent,
      stoneCharges: stoneCharges * (stoneCharges > 0 ? stoneFactor : 1.0),
    );
  }
}

class HeroBanner {
  const HeroBanner({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.imageAsset,
    required this.targetCategory,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final String ctaLabel;
  final String imageAsset;
  final ProductCategory targetCategory;
}

class Testimonial {
  const Testimonial({
    required this.name,
    required this.city,
    required this.quote,
    required this.tag,
    required this.rating,
  });

  final String name;
  final String city;
  final String quote;
  final String tag;
  final int rating;
}

class BagItem {
  const BagItem({
    required this.product,
    required this.selectedMetal,
    required this.size,
    required this.quantity,
  });

  final JewelleryProduct product;
  final MetalType selectedMetal;
  final String size;
  final int quantity;

  BagItem copyWith({int? quantity}) => BagItem(
    product: product,
    selectedMetal: selectedMetal,
    size: size,
    quantity: quantity ?? this.quantity,
  );
}

class SipPlan {
  const SipPlan({
    required this.id,
    required this.name,
    required this.sanskritSubtitle,
    required this.payMonths,
    required this.bonusMonths,
    required this.minMonthly,
    required this.defaultMonthly,
    required this.highlight,
    required this.benefits,
    required this.gradientColors,
    required this.badge,
  });

  final String id;
  final String name;
  final String sanskritSubtitle;
  final int payMonths;
  final int bonusMonths;
  final int minMonthly;
  final int defaultMonthly;
  final String highlight;
  final List<String> benefits;
  final List<Color> gradientColors;
  final String badge;
}

class ActiveSip {
  const ActiveSip({
    required this.id,
    required this.planName,
    required this.monthlyAmount,
    required this.paidMonths,
    required this.totalMonths,
    required this.bonusMonths,
    required this.startedAt,
  });

  final String id;
  final String planName;
  final double monthlyAmount;
  final int paidMonths;
  final int totalMonths;
  final int bonusMonths;
  final DateTime startedAt;
}

enum TxnKind { digitalGold, sip, jewellery, reward, giftCard }

class WalletTransaction {
  const WalletTransaction({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.kind,
    required this.timestamp,
    this.isCredit = false,
    this.grams,
    this.status = 'Completed',
  });

  final String id;
  final String title;
  final String subtitle;
  final double amount;
  final TxnKind kind;
  final DateTime timestamp;
  final bool isCredit;
  final double? grams;
  final String status;
}

class PriceAlert {
  const PriceAlert({
    required this.id,
    required this.metal,
    required this.targetRate,
    required this.createdAt,
  });

  final String id;
  final MetalType metal;
  final double targetRate;
  final DateTime createdAt;
}

class FaqEntry {
  const FaqEntry({required this.question, required this.answer});
  final String question;
  final String answer;
}

class ShowroomStore {
  const ShowroomStore({
    required this.name,
    required this.city,
    required this.address,
    required this.hours,
    required this.phone,
    required this.distance,
    required this.isFlagship,
  });

  final String name;
  final String city;
  final String address;
  final String hours;
  final String phone;
  final String distance;
  final bool isFlagship;
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.timeLabel,
    required this.isRead,
  });

  final String id;
  final String title;
  final String body;
  final String timeLabel;
  final bool isRead;
}

class UserProfile {
  const UserProfile({
    required this.name,
    required this.phone,
    required this.memberTier,
    required this.isGuest,
  });

  final String name;
  final String phone;
  final String memberTier;
  final bool isGuest;
}
