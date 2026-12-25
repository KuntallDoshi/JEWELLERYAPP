import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/luxury_widgets.dart';
import '../../data/app_store.dart';
import '../../data/models.dart';
import '../tools/book_gold_screen.dart';
import '../tools/gift_card_screen.dart';
import '../tools/rate_calculator_screen.dart';
import '../tools/ring_sizer_screen.dart';
import '../tools/store_locator_screen.dart';
import 'bag_screen.dart';
import 'transactions_screen.dart';

/// Wallet & Jewel Coins hub with recent ledger preview and How to Redeem guide.
class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final recent = store.transactions.take(5).toList();

    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(
        backgroundColor: AppColors.ivory,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Wallet & Coins', style: AppText.display(22)),
            Text(
              'Jewel Coins, Vault summary & ledger',
              style: AppText.body(11, color: AppColors.inkMuted),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.receipt_long_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const TransactionsScreen()),
            ),
          ),
        ],
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 112),
        children: [
          // Jewel Coin Hero Card
          GoldShimmerSweep(
            borderRadius: BorderRadius.circular(24),
            intensity: 0.16,
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: AppColors.cardGoldGlow,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.gold.withValues(alpha: 0.4)),
                boxShadow: AppShadows.lifted,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppColors.goldGradient,
                          boxShadow: AppShadows.goldGlow,
                        ),
                        child: const Icon(Icons.stars_rounded, color: AppColors.obsidian, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'TOTAL JEWEL COIN BALANCE',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.overline(size: 9.5, color: AppColors.inkOnDarkMuted),
                            ),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                '${store.jewelCoins} Jewel Coins',
                                style: AppText.display(24, color: AppColors.goldBright),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Redeem Value', style: AppText.body(11, color: AppColors.inkOnDarkMuted)),
                          Text(Fmt.inr(store.jewelCoins), style: AppText.price(16, color: AppColors.inkOnDark)),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('Vault Value', style: AppText.body(11, color: AppColors.inkOnDarkMuted)),
                          Text(Fmt.inr(store.totalVaultValue), style: AppText.price(16, color: AppColors.emeraldBright)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  GoldGradientButton(
                    height: 46,
                    label: 'Redeem in Bag / Checkout',
                    icon: Icons.redeem_rounded,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const BagScreen()),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 22),

          // Quick Utility Grid
          const SectionHeader(eyebrow: 'Concierge', title: 'Atelier Services'),
          const SizedBox(height: 12),
          Row(
            children: [
              _MiniService(
                icon: Icons.calculate_outlined,
                label: 'Rate\nCalc',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const RateCalculatorScreen()),
                ),
              ),
              const SizedBox(width: 10),
              _MiniService(
                icon: Icons.straighten_rounded,
                label: 'Ring\nSizer',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const RingSizerScreen()),
                ),
              ),
              const SizedBox(width: 10),
              _MiniService(
                icon: Icons.lock_clock_outlined,
                label: 'Book\nGold',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const BookGoldScreen()),
                ),
              ),
              const SizedBox(width: 10),
              _MiniService(
                icon: Icons.card_giftcard_rounded,
                label: 'Gift\nCard',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const GiftCardScreen()),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Recent Transactions
          SectionHeader(
            eyebrow: 'Activity Ledger',
            title: 'Recent Transactions',
            actionLabel: 'View All',
            onAction: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const TransactionsScreen()),
            ),
          ),
          const SizedBox(height: 12),
          for (final tx in recent) TransactionRowCard(tx: tx),

          const SizedBox(height: 20),

          // How to Use Jewel Coins card (from reference video)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.sandBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('How to Redeem Jewel Coins', style: AppText.display(17)),
                const SizedBox(height: 10),
                _CoinBullet('Redeem online during Gold SIP installments, Gift Cards, or jewellery bag checkout.'),
                _CoinBullet('Show your Aurelia member code at any boutique cash desk for instant showroom redemption.'),
                _CoinBullet('1 Jewel Coin = ₹1 value. Valid for 90 days from credit date.'),
                const SizedBox(height: 10),
                PressableScale(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const StoreLocatorScreen()),
                  ),
                  child: Text(
                    'Find Nearest Boutique →',
                    style: AppText.body(12.5, color: AppColors.goldDeep, weight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniService extends StatelessWidget {
  const _MiniService({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: PressableScale(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.sandBorder),
            boxShadow: AppShadows.soft,
          ),
          child: Column(
            children: [
              Icon(icon, color: AppColors.goldDeep, size: 22),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: AppText.body(11, weight: FontWeight.w600, height: 1.15),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CoinBullet extends StatelessWidget {
  const _CoinBullet(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 6),
            width: 6,
            height: 6,
            decoration: const BoxDecoration(color: AppColors.gold, shape: BoxShape.circle),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(text, style: AppText.body(12.5, color: AppColors.inkMuted, height: 1.4)),
          ),
        ],
      ),
    );
  }
}

class TransactionRowCard extends StatelessWidget {
  const TransactionRowCard({super.key, required this.tx});
  final WalletTransaction tx;

  @override
  Widget build(BuildContext context) {
    final (IconData icon, Color bg, Color fg) = switch (tx.kind) {
      TxnKind.digitalGold => (Icons.savings_rounded, AppColors.goldTint, AppColors.goldDeep),
      TxnKind.sip => (Icons.trending_up_rounded, AppColors.emeraldTint, AppColors.emerald),
      TxnKind.jewellery => (Icons.diamond_outlined, AppColors.cream, AppColors.obsidian),
      TxnKind.reward => (Icons.stars_rounded, AppColors.goldTint, AppColors.goldDeep),
      TxnKind.giftCard => (Icons.card_giftcard_rounded, AppColors.rubyTint, AppColors.ruby),
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.sandBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: fg, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tx.title, style: AppText.body(13.5, weight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(
                  '${tx.subtitle} · ${Fmt.dateShort(tx.timestamp)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body(11, color: AppColors.inkMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                tx.kind == TxnKind.reward
                    ? '+${tx.amount.round()} Coins'
                    : Fmt.inr(tx.amount),
                style: AppText.price(
                  13.5,
                  color: tx.isCredit ? AppColors.emerald : AppColors.ink,
                ),
              ),
              Text(
                tx.status,
                style: AppText.body(9.5, color: AppColors.emerald, weight: FontWeight.w600),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
