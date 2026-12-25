import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'gold_rate_service.dart';
import 'mock_data.dart';
import 'models.dart';

/// Centralized reactive store shared across the entire demo app.
class AppStore extends ChangeNotifier {
  AppStore() {
    _rates = GoldRateService.baseline();
    _transactions = MockData.initialTransactions();
    _activeSips = MockData.initialActiveSips();
    _notifications = List.of(MockData.initialNotifications);
    _startRateEngine();
  }

  final GoldRateService _rateService = GoldRateService();
  final Random _rng = Random();
  Timer? _tickTimer;
  bool _disposed = false;

  // Navigation
  int _tabIndex = 0;
  int get tabIndex => _tabIndex;
  ProductCategory _catalogFilter = ProductCategory.all;
  ProductCategory get catalogFilter => _catalogFilter;

  // Auth
  UserProfile? _user;
  UserProfile? get user => _user;
  bool get isLoggedIn => _user != null;

  // Live Metal Rates
  late MetalRates _rates;
  MetalRates get rates => _rates;
  bool _isRefreshingRates = false;
  bool get isRefreshingRates => _isRefreshingRates;

  // Vault & Rewards
  double _goldVaultGrams = 2.418;
  double get goldVaultGrams => _goldVaultGrams;
  double _silverVaultGrams = 50.0;
  double get silverVaultGrams => _silverVaultGrams;
  int _jewelCoins = 100;
  int get jewelCoins => _jewelCoins;

  // Collections
  final Set<String> _wishlistIds = {'p1', 'p2'};
  Set<String> get wishlistIds => _wishlistIds;
  final List<BagItem> _bag = [];
  List<BagItem> get bag => List.unmodifiable(_bag);
  late List<WalletTransaction> _transactions;
  List<WalletTransaction> get transactions => List.unmodifiable(_transactions);
  late List<ActiveSip> _activeSips;
  List<ActiveSip> get activeSips => List.unmodifiable(_activeSips);
  final List<PriceAlert> _alerts = [];
  List<PriceAlert> get alerts => List.unmodifiable(_alerts);
  late List<AppNotification> _notifications;
  List<AppNotification> get notifications => List.unmodifiable(_notifications);

  int get bagCount => _bag.fold(0, (sum, item) => sum + item.quantity);
  int get wishlistCount => _wishlistIds.length;
  int get unreadNotifications =>
      _notifications.where((n) => !n.isRead).length;

  double get bagTotal => _bag.fold(0.0, (sum, item) {
    final breakup =
        item.product.priceWith(_rates, selectedMetal: item.selectedMetal);
    return sum + breakup.total * item.quantity;
  });

  double get totalVaultValue =>
      (_goldVaultGrams * _rates.ratePerGram(MetalType.gold24k)) +
      (_silverVaultGrams * _rates.ratePerGram(MetalType.silver999));

  void _startRateEngine() {
    refreshLiveRates();
    _tickTimer = Timer.periodic(const Duration(seconds: 7), (_) {
      _rates = _rateService.simulateTick(_rates, _rng);
      notifyListeners();
    });
  }

  Future<void> refreshLiveRates() async {
    if (_isRefreshingRates || _disposed) return;
    _isRefreshingRates = true;
    notifyListeners();
    final updated = await _rateService.fetchLatest(_rates);
    if (_disposed) return;
    _rates = updated;
    _isRefreshingRates = false;
    notifyListeners();
  }

  void setTab(int index, {ProductCategory? category}) {
    _tabIndex = index;
    if (category != null) _catalogFilter = category;
    notifyListeners();
  }

  void setCatalogFilter(ProductCategory category) {
    _catalogFilter = category;
    notifyListeners();
  }

  void loginWithOtp(String phone, {String name = 'Kuntal Doshi'}) {
    _user = UserProfile(
      name: name,
      phone: phone.trim().isEmpty ? '7600067036' : phone.trim(),
      memberTier: 'Royal Gold Member',
      isGuest: false,
    );
    notifyListeners();
  }

  void loginAsGuest() {
    _user = const UserProfile(
      name: 'Guest Explorer',
      phone: '9825019160',
      memberTier: 'Demo Preview',
      isGuest: true,
    );
    notifyListeners();
  }

  void logout() {
    _user = null;
    _tabIndex = 0;
    notifyListeners();
  }

  bool isWishlisted(String productId) => _wishlistIds.contains(productId);

  void toggleWishlist(String productId) {
    if (!_wishlistIds.remove(productId)) {
      _wishlistIds.add(productId);
    }
    notifyListeners();
  }

  void addToBag(
    JewelleryProduct product, {
    MetalType? metal,
    String? size,
  }) {
    final chosenMetal = metal ?? product.metal;
    final chosenSize = size ??
        (product.availableSizes.isNotEmpty
            ? product.availableSizes.first
            : 'Standard');
    final idx = _bag.indexWhere(
      (i) =>
          i.product.id == product.id &&
          i.selectedMetal == chosenMetal &&
          i.size == chosenSize,
    );
    if (idx >= 0) {
      _bag[idx] = _bag[idx].copyWith(quantity: _bag[idx].quantity + 1);
    } else {
      _bag.add(BagItem(
        product: product,
        selectedMetal: chosenMetal,
        size: chosenSize,
        quantity: 1,
      ));
    }
    notifyListeners();
  }

  void updateBagQuantity(int index, int delta) {
    if (index < 0 || index >= _bag.length) return;
    final nextQty = _bag[index].quantity + delta;
    if (nextQty <= 0) {
      _bag.removeAt(index);
    } else {
      _bag[index] = _bag[index].copyWith(quantity: nextQty);
    }
    notifyListeners();
  }

  double checkoutBag({bool redeemCoins = false}) {
    final subtotal = bagTotal;
    final discount = redeemCoins ? min(subtotal * 0.05, _jewelCoins * 1.0) : 0.0;
    final payable = (subtotal - discount).clamp(0.0, double.infinity);
    final earnedCoins = (payable / 2500).floor().clamp(5, 500);
    if (redeemCoins && discount > 0) {
      _jewelCoins -= discount.round();
    }
    _jewelCoins += earnedCoins;
    _transactions.insert(
      0,
      WalletTransaction(
        id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Jewellery Order Placed',
        subtitle: '$bagCount item(s) · +$earnedCoins Jewel Coins earned',
        amount: payable,
        kind: TxnKind.jewellery,
        timestamp: DateTime.now(),
        status: 'Confirmed',
      ),
    );
    _notifications.insert(
      0,
      AppNotification(
        id: 'n_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Order Confirmed',
        body: 'Your curated Aurelia order is confirmed with insured delivery.',
        timeLabel: 'Just now',
        isRead: false,
      ),
    );
    _bag.clear();
    notifyListeners();
    return payable;
  }

  void buyDigitalMetal({
    required bool isGold,
    required double grams,
    required double totalPayable,
  }) {
    if (isGold) {
      _goldVaultGrams += grams;
    } else {
      _silverVaultGrams += grams;
    }
    final bonusCoins = (totalPayable / 500).floor().clamp(5, 250);
    _jewelCoins += bonusCoins;
    _transactions.insert(
      0,
      WalletTransaction(
        id: 'dg_${DateTime.now().millisecondsSinceEpoch}',
        title: isGold ? '24KT Digital Gold Purchase' : 'Silver 999 Vault Purchase',
        subtitle: 'Credited ${grams.toStringAsFixed(3)} g · +$bonusCoins Coins',
        amount: totalPayable,
        kind: TxnKind.digitalGold,
        timestamp: DateTime.now(),
        grams: grams,
      ),
    );
    _notifications.insert(
      0,
      AppNotification(
        id: 'n_${DateTime.now().millisecondsSinceEpoch}',
        title: isGold ? 'Gold Added to Vault' : 'Silver Added to Vault',
        body:
            '${grams.toStringAsFixed(3)} g safely insured in your Aurelia Digital Vault.',
        timeLabel: 'Just now',
        isRead: false,
      ),
    );
    notifyListeners();
  }

  void enrollSip(SipPlan plan, double monthlyAmount) {
    _activeSips.insert(
      0,
      ActiveSip(
        id: 'sip_${DateTime.now().millisecondsSinceEpoch}',
        planName: plan.name,
        monthlyAmount: monthlyAmount,
        paidMonths: 1,
        totalMonths: plan.payMonths,
        bonusMonths: plan.bonusMonths,
        startedAt: DateTime.now(),
      ),
    );
    _jewelCoins += 25;
    _transactions.insert(
      0,
      WalletTransaction(
        id: 'ts_${DateTime.now().millisecondsSinceEpoch}',
        title: '${plan.name} Enrolled',
        subtitle: '1st installment paid · +25 Jewel Coins',
        amount: monthlyAmount,
        kind: TxnKind.sip,
        timestamp: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void createPriceAlert(MetalType metal, double targetRate) {
    _alerts.insert(
      0,
      PriceAlert(
        id: 'al_${DateTime.now().millisecondsSinceEpoch}',
        metal: metal,
        targetRate: targetRate,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void bookGoldLock(MetalType metal, double grams, double lockedTotal) {
    _transactions.insert(
      0,
      WalletTransaction(
        id: 'lk_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Rate Locked · ${metal.label}',
        subtitle: '${grams.toStringAsFixed(1)} g locked for 7 days',
        amount: lockedTotal,
        kind: TxnKind.digitalGold,
        timestamp: DateTime.now(),
        grams: grams,
        status: 'Rate Locked',
      ),
    );
    notifyListeners();
  }

  void buyGiftCard(String recipient, double amount) {
    _transactions.insert(
      0,
      WalletTransaction(
        id: 'gc_${DateTime.now().millisecondsSinceEpoch}',
        title: 'E-Gift Card for $recipient',
        subtitle: 'Digital voucher delivered instantly',
        amount: amount,
        kind: TxnKind.giftCard,
        timestamp: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void markAllNotificationsRead() {
    _notifications = _notifications
        .map(
          (n) => AppNotification(
            id: n.id,
            title: n.title,
            body: n.body,
            timeLabel: n.timeLabel,
            isRead: true,
          ),
        )
        .toList();
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _tickTimer?.cancel();
    super.dispose();
  }
}

/// Lightweight InheritedNotifier scope for accessing [AppStore].
class AppScope extends InheritedNotifier<AppStore> {
  const AppScope({
    super.key,
    required AppStore store,
    required super.child,
  }) : super(notifier: store);

  static AppStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in widget tree');
    return scope!.notifier!;
  }
}
