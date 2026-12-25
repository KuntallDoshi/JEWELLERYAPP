import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/luxury_widgets.dart';
import '../../data/app_store.dart';
import '../../data/models.dart';
import '../tools/ring_sizer_screen.dart';
import '../wallet/bag_screen.dart';

/// Product detail view with Hero imagery, live karat price recalculation,
/// expandable transparent price breakup, size picker, and showroom booking.
class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.product});

  final JewelleryProduct product;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late MetalType _selectedMetal;
  late String _selectedSize;
  bool _breakupExpanded = true;

  @override
  void initState() {
    super.initState();
    _selectedMetal = widget.product.metal;
    _selectedSize = widget.product.availableSizes.isNotEmpty
        ? widget.product.availableSizes.first
        : 'Standard';
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final p = widget.product;
    final breakup = p.priceWith(store.rates, selectedMetal: _selectedMetal);
    final wishlisted = store.isWishlisted(p.id);
    final metals = p.availableMetals.isNotEmpty ? p.availableMetals : [p.metal];

    return Scaffold(
      backgroundColor: AppColors.ivory,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 390,
            pinned: true,
            backgroundColor: AppColors.obsidian,
            foregroundColor: AppColors.inkOnDark,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                backgroundColor: AppColors.obsidian.withValues(alpha: 0.65),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 17, color: AppColors.inkOnDark),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: WishlistHeartButton(
                  active: wishlisted,
                  onTap: () => store.toggleWishlist(p.id),
                  size: 38,
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'prod_${p.id}',
                    child: JewelleryImage(assetPath: p.imageAsset),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: [0.0, 0.5, 1.0],
                        colors: [
                          Color(0x550E0D0B),
                          Colors.transparent,
                          Color(0xB80E0D0B),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 18,
                    left: 20,
                    right: 20,
                    child: Row(
                      children: [
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppColors.obsidian.withValues(alpha: 0.8),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
                            ),
                            child: Text(
                              'BIS ${_selectedMetal.hallmark} · ${p.sku}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.overline(size: 9.5, color: AppColors.goldBright),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppColors.obsidian.withValues(alpha: 0.8),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.star_rounded, size: 14, color: AppColors.goldBright),
                              const SizedBox(width: 4),
                              Text(
                                '${p.rating} (${p.reviewCount})',
                                style: AppText.body(11.5, color: AppColors.inkOnDark, weight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.occasion.toUpperCase(),
                    style: AppText.overline(size: 10, color: AppColors.goldDeep),
                  ),
                  const SizedBox(height: 6),
                  Text(p.name, style: AppText.display(26, height: 1.15)),
                  const SizedBox(height: 6),
                  Text(p.subtitle, style: AppText.body(13.5, color: AppColors.inkMuted)),
                  const SizedBox(height: 16),

                  // Live Price Readout
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.end,
                    spacing: 10,
                    runSpacing: 4,
                    children: [
                      AnimatedSwitcher(
                        duration: AppMotion.fast,
                        child: Text(
                          Fmt.inr(breakup.total),
                          key: ValueKey(breakup.total.round()),
                          style: AppText.price(30, color: AppColors.obsidian),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 5),
                        child: Text(
                          'Incl. 3% GST · Live Rate',
                          style: AppText.body(12, color: AppColors.emerald, weight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Metal Purity Selector
                  if (metals.length > 1) ...[
                    Text('SELECT PURITY', style: AppText.overline(size: 10, color: AppColors.goldDeep)),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        for (final m in metals)
                          PressableScale(
                            onTap: () => setState(() => _selectedMetal = m),
                            child: AnimatedContainer(
                              duration: AppMotion.fast,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                gradient: _selectedMetal == m ? AppColors.obsidianGradient : null,
                                color: _selectedMetal == m ? null : AppColors.card,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: _selectedMetal == m ? AppColors.gold : AppColors.sandBorder,
                                ),
                              ),
                              child: Text(
                                '${m.label} (${m.hallmark})',
                                style: AppText.body(
                                  12.5,
                                  color: _selectedMetal == m ? AppColors.goldBright : AppColors.inkMuted,
                                  weight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                  ],

                  // Size Selector
                  if (p.availableSizes.isNotEmpty) ...[
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Text('SELECT SIZE / LENGTH', style: AppText.overline(size: 10, color: AppColors.goldDeep)),
                        PressableScale(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const RingSizerScreen()),
                          ),
                          child: Text(
                            'Open Sizer Guide →',
                            style: AppText.body(12, color: AppColors.goldDeep, weight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final sz in p.availableSizes)
                          PressableScale(
                            onTap: () => setState(() => _selectedSize = sz),
                            child: AnimatedContainer(
                              duration: AppMotion.fast,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                              decoration: BoxDecoration(
                                color: _selectedSize == sz ? AppColors.goldTint : AppColors.card,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _selectedSize == sz ? AppColors.gold : AppColors.sandBorder,
                                  width: _selectedSize == sz ? 1.5 : 1,
                                ),
                              ),
                              child: Text(
                                sz,
                                style: AppText.body(
                                  12.5,
                                  color: _selectedSize == sz ? AppColors.ink : AppColors.inkMuted,
                                  weight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 22),
                  ],

                  // Quick spec pills
                  Row(
                    children: [
                      _SpecBox(label: 'Net Weight', value: '${p.weightGrams.toStringAsFixed(1)} g'),
                      const SizedBox(width: 10),
                      _SpecBox(label: 'Making', value: '${p.makingPercent.toStringAsFixed(0)}%'),
                      const SizedBox(width: 10),
                      _SpecBox(
                        label: p.diamondCarats != null ? 'Stones' : 'Purity',
                        value: p.diamondCarats ?? _selectedMetal.hallmark,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Expandable Live Price Breakup Card
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.sandBorder),
                      boxShadow: AppShadows.soft,
                    ),
                    child: Column(
                      children: [
                        InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => setState(() => _breakupExpanded = !_breakupExpanded),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                const Icon(Icons.receipt_long_outlined, size: 19, color: AppColors.goldDeep),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Transparent Price Breakup',
                                    style: AppText.body(14, weight: FontWeight.w700),
                                  ),
                                ),
                                Icon(
                                  _breakupExpanded
                                      ? Icons.keyboard_arrow_up_rounded
                                      : Icons.keyboard_arrow_down_rounded,
                                  color: AppColors.inkMuted,
                                ),
                              ],
                            ),
                          ),
                        ),
                        AnimatedCrossFade(
                          duration: AppMotion.standard,
                          crossFadeState: _breakupExpanded
                              ? CrossFadeState.showFirst
                              : CrossFadeState.showSecond,
                          firstChild: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            child: Column(
                              children: [
                                const Divider(height: 1),
                                const SizedBox(height: 12),
                                _BreakupLine(
                                  '${_selectedMetal.label} (${p.weightGrams.toStringAsFixed(1)} g × ${Fmt.inr(store.rates.ratePerGram(_selectedMetal))})',
                                  Fmt.inr(breakup.metalValue),
                                ),
                                _BreakupLine(
                                  'Making Charges (${p.makingPercent.toStringAsFixed(0)}%)',
                                  Fmt.inr(breakup.makingCharges),
                                ),
                                if (breakup.stoneCharges > 0)
                                  _BreakupLine(
                                    'Diamond / Stone Charges',
                                    Fmt.inr(breakup.stoneCharges),
                                  ),
                                _BreakupLine('GST (3%)', Fmt.inr(breakup.gst)),
                                const Divider(height: 20),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text('Grand Total', style: AppText.body(14.5, weight: FontWeight.w700)),
                                    ),
                                    const SizedBox(width: 8),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        Fmt.inr(breakup.total),
                                        style: AppText.price(18, color: AppColors.goldDeep),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          secondChild: const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),
                  Text('CRAFT & STORY', style: AppText.overline(size: 10, color: AppColors.goldDeep)),
                  const SizedBox(height: 8),
                  Text(
                    p.description,
                    style: AppText.body(13.5, color: AppColors.inkMuted, height: 1.55),
                  ),
                  const SizedBox(height: 22),

                  // Trust Guarantees Grid
                  Row(
                    children: const [
                      Expanded(child: _GuaranteeTile(icon: Icons.verified_outlined, label: 'BIS\nHallmarked')),
                      Expanded(child: _GuaranteeTile(icon: Icons.autorenew_rounded, label: 'Lifetime\nExchange')),
                      Expanded(child: _GuaranteeTile(icon: Icons.local_shipping_outlined, label: 'Insured\nDelivery')),
                      Expanded(child: _GuaranteeTile(icon: Icons.diamond_outlined, label: 'Certified\nStones')),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomSheet: Container(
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
        child: Row(
          children: [
            PressableScale(
              onTap: () => showLuxurySuccessSheet(
                context,
                title: 'Showroom Visit Reserved',
                subtitle: 'A senior bridal stylist will prepare ${p.name} for your private viewing.',
                detailLabel: 'Selected Piece',
                detailValue: p.sku,
                icon: Icons.storefront_rounded,
              ),
              child: Container(
                height: 54,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.obsidian, width: 1.2),
                ),
                alignment: Alignment.center,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.storefront_outlined, size: 18, color: AppColors.obsidian),
                    Text(
                      'Try at Store',
                      style: AppText.body(9.5, weight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GoldGradientButton(
                label: 'Add to Bag',
                icon: Icons.shopping_bag_outlined,
                onTap: () {
                  store.addToBag(p, metal: _selectedMetal, size: _selectedSize);
                  showLuxuryToast(context, 'Added to your Aurelia bag');
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const BagScreen()),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpecBox extends StatelessWidget {
  const _SpecBox({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.cream,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.sandBorder),
        ),
        child: Column(
          children: [
            Text(label, style: AppText.body(10.5, color: AppColors.inkMuted)),
            const SizedBox(height: 3),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: AppText.price(13.5, color: AppColors.ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BreakupLine extends StatelessWidget {
  const _BreakupLine(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(label, style: AppText.body(12.5, color: AppColors.inkMuted)),
          ),
          Text(value, style: AppText.price(13, color: AppColors.ink)),
        ],
      ),
    );
  }
}

class _GuaranteeTile extends StatelessWidget {
  const _GuaranteeTile({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.goldTint,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.35)),
          ),
          child: Icon(icon, size: 20, color: AppColors.goldDeep),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          textAlign: TextAlign.center,
          style: AppText.body(10.5, color: AppColors.inkMuted, height: 1.2),
        ),
      ],
    );
  }
}
