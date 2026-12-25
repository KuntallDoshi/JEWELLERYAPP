import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/luxury_widgets.dart';
import '../../data/app_store.dart';

/// Luxury shopping bag with live rate recalculation, Jewel Coin redemption, and checkout.
class BagScreen extends StatefulWidget {
  const BagScreen({super.key});

  @override
  State<BagScreen> createState() => _BagScreenState();
}

class _BagScreenState extends State<BagScreen> {
  bool _useCoins = true;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final items = store.bag;
    final subtotal = store.bagTotal;
    final coinDiscount =
        _useCoins ? min(subtotal * 0.05, store.jewelCoins.toDouble()) : 0.0;
    final payable = (subtotal - coinDiscount).clamp(0.0, double.infinity);

    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(
        title: Text('Shopping Bag (${store.bagCount})', style: AppText.display(22)),
      ),
      body: items.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const AureliaCrest(size: 56, color: AppColors.gold),
                    const SizedBox(height: 16),
                    Text('Your Bag is Empty', style: AppText.display(22)),
                    const SizedBox(height: 6),
                    Text(
                      'Explore curated bridal sets, solitaires, and 24KT sovereign coins.',
                      textAlign: TextAlign.center,
                      style: AppText.body(13, color: AppColors.inkMuted),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: 210,
                      child: GoldGradientButton(
                        label: 'Explore Catalog',
                        onTap: () {
                          store.setTab(1);
                          Navigator.of(context).pop();
                        },
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 150),
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  _BagItemCard(
                    index: i,
                    store: store,
                  ),
                ],
                const SizedBox(height: 12),
                // Jewel Coin redemption toggle
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.goldTint,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.gold.withValues(alpha: 0.45)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.stars_rounded, color: AppColors.goldDeep, size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Apply Jewel Coins (${store.jewelCoins})',
                              style: AppText.body(13.5, weight: FontWeight.w700),
                            ),
                            Text(
                              'Save ${Fmt.inr(coinDiscount)} on this order',
                              style: AppText.body(11.5, color: AppColors.emerald, weight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _useCoins,
                        activeThumbColor: AppColors.goldDeep,
                        onChanged: (v) => setState(() => _useCoins = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.sandBorder),
                  ),
                  child: Column(
                    children: [
                      _SummaryRow('Bag Total (incl. 3% GST)', Fmt.inr(subtotal)),
                      if (_useCoins && coinDiscount > 0)
                        _SummaryRow(
                          'Jewel Coins Discount',
                          '-${Fmt.inr(coinDiscount)}',
                          valueColor: AppColors.emerald,
                        ),
                      _SummaryRow('Insured Express Delivery', 'FREE', valueColor: AppColors.emerald),
                      const Divider(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text('Payable Amount', style: AppText.body(15, weight: FontWeight.w700)),
                          ),
                          const SizedBox(width: 8),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(Fmt.inr(payable), style: AppText.price(20, color: AppColors.goldDeep)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
      bottomSheet: items.isEmpty
          ? null
          : Container(
              padding: EdgeInsets.fromLTRB(
                16,
                12,
                16,
                MediaQuery.paddingOf(context).bottom + 12,
              ),
              decoration: BoxDecoration(
                color: AppColors.ivory,
                border: Border(top: BorderSide(color: AppColors.sandBorder)),
                boxShadow: AppShadows.lifted,
              ),
              child: GoldGradientButton(
                label: 'Confirm Order · ${Fmt.inr(payable)}',
                icon: Icons.verified_rounded,
                onTap: () {
                  final paid = store.checkoutBag(redeemCoins: _useCoins);
                  showLuxurySuccessSheet(
                    context,
                    title: 'Order Placed Successfully',
                    subtitle: 'Your hallmarked jewellery is scheduled for insured white-glove delivery.',
                    detailLabel: 'Amount Paid',
                    detailValue: Fmt.inr(paid),
                    icon: Icons.shopping_bag_rounded,
                  );
                },
              ),
            ),
    );
  }
}

class _BagItemCard extends StatelessWidget {
  const _BagItemCard({required this.index, required this.store});
  final int index;
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final item = store.bag[index];
    final price = item.product
            .priceWith(store.rates, selectedMetal: item.selectedMetal)
            .total *
        item.quantity;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.sandBorder),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              width: 82,
              height: 82,
              child: JewelleryImage(assetPath: item.product.imageAsset),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.display(14.5),
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.selectedMetal.label} · Size ${item.size}',
                  style: AppText.body(11.5, color: AppColors.inkMuted),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(Fmt.inr(price), style: AppText.price(15, color: AppColors.obsidian)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _QtyBtn(
                      icon: Icons.remove_rounded,
                      onTap: () => store.updateBagQuantity(index, -1),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text('${item.quantity}', style: AppText.price(13.5)),
                    ),
                    _QtyBtn(
                      icon: Icons.add_rounded,
                      onTap: () => store.updateBagQuantity(index, 1),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QtyBtn extends StatelessWidget {
  const _QtyBtn({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      scale: 0.88,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: AppColors.cream,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.sandBorder),
        ),
        child: Icon(icon, size: 16, color: AppColors.ink),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.label, this.value, {this.valueColor});
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.body(13, color: AppColors.inkMuted),
            ),
          ),
          const SizedBox(width: 8),
          Text(value, style: AppText.price(13.5, color: valueColor ?? AppColors.ink)),
        ],
      ),
    );
  }
}
