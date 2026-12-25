import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/luxury_widgets.dart';
import '../../data/app_store.dart';
import '../../data/mock_data.dart';
import '../../data/models.dart';
import '../product/product_detail_screen.dart';
import '../wallet/bag_screen.dart';

enum _SortOrder { featured, priceLow, priceHigh, weightHigh }

/// Full searchable, filterable luxury product catalog with live metal-linked pricing.
class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  MetalType? _metalFilter;
  _SortOrder _sort = _SortOrder.featured;
  bool _onlyWishlist = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<JewelleryProduct> _filtered(AppStore store) {
    final q = _searchCtrl.text.trim().toLowerCase();
    final cat = store.catalogFilter;
    var items = MockData.products.where((p) {
      if (_onlyWishlist && !store.isWishlisted(p.id)) return false;
      if (cat != ProductCategory.all && p.category != cat) return false;
      if (_metalFilter != null && p.metal != _metalFilter) return false;
      if (q.isNotEmpty) {
        final hay = '${p.name} ${p.subtitle} ${p.category.label} ${p.occasion}'.toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();

    switch (_sort) {
      case _SortOrder.priceLow:
        items.sort((a, b) => a.priceWith(store.rates).total.compareTo(b.priceWith(store.rates).total));
      case _SortOrder.priceHigh:
        items.sort((a, b) => b.priceWith(store.rates).total.compareTo(a.priceWith(store.rates).total));
      case _SortOrder.weightHigh:
        items.sort((a, b) => b.weightGrams.compareTo(a.weightGrams));
      case _SortOrder.featured:
        break;
    }
    return items;
  }

  void _openFilterSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.ivory,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Refine Collection', style: AppText.display(22)),
              const SizedBox(height: 16),
              Text('METAL PURITY', style: AppText.overline(size: 10, color: AppColors.goldDeep)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _FilterPill(
                    label: 'All Metals',
                    active: _metalFilter == null,
                    onTap: () {
                      setSheetState(() {});
                      setState(() => _metalFilter = null);
                    },
                  ),
                  for (final m in MetalType.values)
                    _FilterPill(
                      label: m.label,
                      active: _metalFilter == m,
                      onTap: () {
                        setSheetState(() {});
                        setState(() => _metalFilter = m);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 18),
              Text('SORT BY', style: AppText.overline(size: 10, color: AppColors.goldDeep)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final entry in const [
                    (_SortOrder.featured, 'Featured'),
                    (_SortOrder.priceLow, 'Price: Low → High'),
                    (_SortOrder.priceHigh, 'Price: High → Low'),
                    (_SortOrder.weightHigh, 'Heaviest First'),
                  ])
                    _FilterPill(
                      label: entry.$2,
                      active: _sort == entry.$1,
                      onTap: () {
                        setSheetState(() {});
                        setState(() => _sort = entry.$1);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 22),
              GoldGradientButton(
                label: 'Apply Filters',
                onTap: () => Navigator.of(ctx).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final items = _filtered(store);
    final activeCategory = store.catalogFilter;

    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(
        backgroundColor: AppColors.ivory,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Collection', style: AppText.display(22)),
            Text(
              '${items.length} hallmarked creations · Live priced',
              style: AppText.body(11, color: AppColors.inkMuted),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Wishlist filter',
            icon: Icon(
              _onlyWishlist ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: _onlyWishlist ? AppColors.ruby : AppColors.ink,
            ),
            onPressed: () => setState(() => _onlyWishlist = !_onlyWishlist),
          ),
          IconButton(
            tooltip: 'Shopping bag',
            icon: const Icon(Icons.shopping_bag_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const BagScreen()),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          // Search & Filter bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (_) => setState(() {}),
                    style: AppText.body(14),
                    decoration: InputDecoration(
                      hintText: 'Search polki, solitaire, kada...',
                      prefixIcon: const Icon(Icons.search_rounded, size: 20, color: AppColors.inkMuted),
                      suffixIcon: _searchCtrl.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded, size: 18),
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() {});
                              },
                            )
                          : null,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                PressableScale(
                  onTap: _openFilterSheet,
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: (_metalFilter != null || _sort != _SortOrder.featured)
                          ? AppColors.obsidian
                          : AppColors.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: (_metalFilter != null || _sort != _SortOrder.featured)
                            ? AppColors.gold
                            : AppColors.sandBorder,
                      ),
                    ),
                    child: Icon(
                      Icons.tune_rounded,
                      size: 20,
                      color: (_metalFilter != null || _sort != _SortOrder.featured)
                          ? AppColors.goldBright
                          : AppColors.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Category chip strip
          SizedBox(
            height: 42,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: ProductCategory.values.length,
              itemBuilder: (_, i) {
                final cat = ProductCategory.values[i];
                final active = cat == activeCategory;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: PressableScale(
                    onTap: () => store.setCatalogFilter(cat),
                    child: AnimatedContainer(
                      duration: AppMotion.fast,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: active ? AppColors.obsidianGradient : null,
                        color: active ? null : AppColors.card,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: active ? AppColors.gold : AppColors.sandBorder,
                        ),
                      ),
                      child: Text(
                        cat.label,
                        style: AppText.body(
                          12.5,
                          color: active ? AppColors.goldBright : AppColors.inkMuted,
                          weight: active ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          // Product grid
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const AureliaCrest(size: 52, color: AppColors.gold),
                          const SizedBox(height: 14),
                          Text('No matching pieces', style: AppText.display(20)),
                          const SizedBox(height: 6),
                          Text(
                            'Try clearing your search or switching purity filters.',
                            textAlign: TextAlign.center,
                            style: AppText.body(13, color: AppColors.inkMuted),
                          ),
                          const SizedBox(height: 16),
                          PressableScale(
                            onTap: () {
                              _searchCtrl.clear();
                              store.setCatalogFilter(ProductCategory.all);
                              setState(() {
                                _metalFilter = null;
                                _onlyWishlist = false;
                                _sort = _SortOrder.featured;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                              decoration: BoxDecoration(
                                color: AppColors.obsidian,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'Reset Filters',
                                style: AppText.body(13, color: AppColors.goldBright, weight: FontWeight.w600),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : GridView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 108),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.68,
                    ),
                    itemCount: items.length,
                    itemBuilder: (_, i) {
                      final product = items[i];
                      return FadeSlideIn(
                        delay: Duration(milliseconds: (i % 6) * 55),
                        offsetY: 16,
                        child: _CatalogCard(
                          product: product,
                          rates: store.rates,
                          wishlisted: store.isWishlisted(product.id),
                          onToggleWish: () => store.toggleWishlist(product.id),
                          onQuickAdd: () {
                            store.addToBag(product);
                            showLuxuryToast(context, '${product.name} added to bag');
                          },
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ProductDetailScreen(product: product),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _CatalogCard extends StatelessWidget {
  const _CatalogCard({
    required this.product,
    required this.rates,
    required this.wishlisted,
    required this.onToggleWish,
    required this.onQuickAdd,
    required this.onTap,
  });

  final JewelleryProduct product;
  final MetalRates rates;
  final bool wishlisted;
  final VoidCallback onToggleWish;
  final VoidCallback onQuickAdd;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final price = product.priceWith(rates).total;
    return PressableScale(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.sandBorder),
          boxShadow: AppShadows.soft,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'prod_${product.id}',
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(19)),
                      child: JewelleryImage(assetPath: product.imageAsset),
                    ),
                  ),
                  if (product.badge != null)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.obsidian.withValues(alpha: 0.84),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          product.badge!,
                          style: AppText.body(9, color: AppColors.goldBright, weight: FontWeight.w700),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 7,
                    right: 7,
                    child: WishlistHeartButton(
                      active: wishlisted,
                      onTap: onToggleWish,
                      size: 30,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 9, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.display(13.5),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${product.metal.hallmark} · ${product.weightGrams.toStringAsFixed(1)} g',
                    style: AppText.body(10.5, color: AppColors.inkMuted),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            Fmt.inr(price),
                            style: AppText.price(14, color: AppColors.obsidian),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      PressableScale(
                        onTap: onQuickAdd,
                        scale: 0.88,
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            gradient: AppColors.goldGradient,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: const Icon(
                            Icons.add_rounded,
                            size: 18,
                            color: AppColors.obsidian,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.fast,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: active ? AppColors.obsidian : AppColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active ? AppColors.gold : AppColors.sandBorder,
          ),
        ),
        child: Text(
          label,
          style: AppText.body(
            12.5,
            color: active ? AppColors.goldBright : AppColors.inkMuted,
            weight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
