import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/luxury_widgets.dart';
import '../../data/app_store.dart';
import '../../data/mock_data.dart';
import '../../data/models.dart';
import '../product/product_detail_screen.dart';
import '../rates/live_rates_sheet.dart';
import '../tools/book_gold_screen.dart';
import '../tools/gift_card_screen.dart';
import '../tools/notifications_sheet.dart';
import '../tools/rate_calculator_screen.dart';
import '../tools/ring_sizer_screen.dart';
import '../wallet/bag_screen.dart';

/// Flagship luxury home screen with parallax hero banners, live metallic rate ticker,
/// quick actions, gold coin showcase, curated edits, and testimonials.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onOpenDrawer});

  final VoidCallback onOpenDrawer;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _heroCtrl = PageController();
  Timer? _autoSlide;
  int _heroIndex = 0;

  @override
  void initState() {
    super.initState();
    _autoSlide = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !_heroCtrl.hasClients) return;
      final next = (_heroIndex + 1) % MockData.banners.length;
      _heroCtrl.animateToPage(
        next,
        duration: const Duration(milliseconds: 680),
        curve: AppMotion.glide,
      );
    });
  }

  @override
  void dispose() {
    _autoSlide?.cancel();
    _heroCtrl.dispose();
    super.dispose();
  }

  void _openProduct(JewelleryProduct product) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ProductDetailScreen(product: product)),
    );
  }

  void _openPage(Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final rates = store.rates;
    final topPad = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: AppColors.ivory,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Frosted Top App Bar
          SliverAppBar(
            pinned: true,
            backgroundColor: AppColors.ivory.withValues(alpha: 0.96),
            toolbarHeight: 62,
            leadingWidth: 54,
            leading: IconButton(
              icon: const Icon(Icons.menu_rounded, color: AppColors.ink, size: 24),
              onPressed: widget.onOpenDrawer,
            ),
            titleSpacing: 0,
            title: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AureliaCrest(size: 24, color: AppColors.goldDeep, strokeWidth: 1.8),
                  const SizedBox(width: 7),
                  Text(
                    AppBrand.name,
                    style: AppText.display(
                      17,
                      color: AppColors.ink,
                      letterSpacing: 3.0,
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.search_rounded, size: 22),
                onPressed: () => store.setTab(1),
              ),
              Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_none_rounded, size: 22),
                    onPressed: () => showNotificationsSheet(context),
                  ),
                  if (store.unreadNotifications > 0)
                    Positioned(
                      right: 11,
                      top: 14,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.ruby,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
              Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.shopping_bag_outlined, size: 22),
                    onPressed: () => _openPage(const BagScreen()),
                  ),
                  if (store.bagCount > 0)
                    Positioned(
                      right: 7,
                      top: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: AppColors.obsidian,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.goldBright, width: 0.8),
                        ),
                        child: Text(
                          '${store.bagCount}',
                          style: AppText.price(9.5, color: AppColors.goldBright),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 6),
            ],
          ),

          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Editorial Hero Banner Carousel
                SizedBox(
                  height: 292,
                  child: Stack(
                    children: [
                      PageView.builder(
                        controller: _heroCtrl,
                        itemCount: MockData.banners.length,
                        onPageChanged: (i) => setState(() => _heroIndex = i),
                        itemBuilder: (ctx, i) {
                          final banner = MockData.banners[i];
                          return _HeroBannerCard(
                            banner: banner,
                            active: i == _heroIndex,
                            onTap: () => store.setTab(
                              1,
                              category: banner.targetCategory,
                            ),
                          );
                        },
                      ),
                      Positioned(
                        bottom: 18,
                        right: 28,
                        child: Row(
                          children: List.generate(MockData.banners.length, (i) {
                            final active = i == _heroIndex;
                            return AnimatedContainer(
                              duration: AppMotion.standard,
                              curve: AppMotion.glide,
                              margin: const EdgeInsets.only(left: 5),
                              width: active ? 22 : 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: active
                                    ? AppColors.goldBright
                                    : Colors.white.withValues(alpha: 0.45),
                                borderRadius: BorderRadius.circular(6),
                              ),
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // 2. Signature Live Gold & Silver Rate Ticker Card
                FadeSlideIn(
                  delay: const Duration(milliseconds: 90),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _LiveRateTickerCard(
                      rates: rates,
                      onTap: () => showLiveRatesSheet(context),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // 3. Quick Action Luxury Strip (matching reference video flows!)
                FadeSlideIn(
                  delay: const Duration(milliseconds: 160),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        _QuickActionTile(
                          icon: Icons.savings_outlined,
                          label: 'Digital\nGold',
                          highlight: true,
                          onTap: () => store.setTab(2),
                        ),
                        const SizedBox(width: 10),
                        _QuickActionTile(
                          icon: Icons.trending_up_rounded,
                          label: 'Gold\nSIP',
                          onTap: () => store.setTab(3),
                        ),
                        const SizedBox(width: 10),
                        _QuickActionTile(
                          icon: Icons.card_giftcard_rounded,
                          label: 'Gift\nCards',
                          onTap: () => _openPage(const GiftCardScreen()),
                        ),
                        const SizedBox(width: 10),
                        _QuickActionTile(
                          icon: Icons.lock_clock_outlined,
                          label: 'Book My\nGold',
                          onTap: () => _openPage(const BookGoldScreen()),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 26),

                // 4. Shop By Category Stories
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SectionHeader(
                    eyebrow: 'Curated Departments',
                    title: 'Shop by Category',
                    actionLabel: 'All Pieces',
                    onAction: () => store.setTab(1, category: ProductCategory.all),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 112,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      _CategoryBubble(
                        label: 'Bridal',
                        asset: 'assets/images/hero_bridal.jpg',
                        onTap: () => store.setTab(1, category: ProductCategory.bridal),
                      ),
                      _CategoryBubble(
                        label: 'Rings',
                        asset: 'assets/images/prod_ring.jpg',
                        onTap: () => store.setTab(1, category: ProductCategory.rings),
                      ),
                      _CategoryBubble(
                        label: 'Necklaces',
                        asset: 'assets/images/prod_necklace.jpg',
                        onTap: () => store.setTab(1, category: ProductCategory.necklaces),
                      ),
                      _CategoryBubble(
                        label: 'Earrings',
                        asset: 'assets/images/prod_earrings.jpg',
                        onTap: () => store.setTab(1, category: ProductCategory.earrings),
                      ),
                      _CategoryBubble(
                        label: 'Bangles',
                        asset: 'assets/images/prod_bangles.jpg',
                        onTap: () => store.setTab(1, category: ProductCategory.bangles),
                      ),
                      _CategoryBubble(
                        label: 'Mangalsutra',
                        asset: 'assets/images/prod_mangalsutra.jpg',
                        onTap: () => store.setTab(1, category: ProductCategory.mangalsutra),
                      ),
                      _CategoryBubble(
                        label: 'Coins',
                        asset: 'assets/images/gold_coin.jpg',
                        onTap: () => store.setTab(1, category: ProductCategory.coins),
                      ),
                      _CategoryBubble(
                        label: 'Silver',
                        asset: 'assets/images/prod_silver.jpg',
                        onTap: () => store.setTab(1, category: ProductCategory.silver),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // 5. Featured Sovereign Gold Coin Spotlight Card
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _GoldCoinSpotlight(
                    rates: rates,
                    onBuyNow: () => store.setTab(2),
                    onViewCoin: () => _openProduct(
                      MockData.products.firstWhere((p) => p.category == ProductCategory.coins),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // 6. Signature Creations Horizontal Carousel
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SectionHeader(
                    eyebrow: 'Most Coveted',
                    title: 'Radiate Bridal Elegance',
                    actionLabel: 'Explore',
                    onAction: () => store.setTab(1, category: ProductCategory.all),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 278,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: 5,
                    itemBuilder: (_, i) {
                      final product = MockData.products[i];
                      return Padding(
                        padding: const EdgeInsets.only(right: 14),
                        child: _FeaturedProductCard(
                          product: product,
                          rates: rates,
                          wishlisted: store.isWishlisted(product.id),
                          onToggleWish: () => store.toggleWishlist(product.id),
                          onTap: () => _openProduct(product),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 26),

                // 7. Smart Atelier Tools Row (Rate Calculator & Ring Sizer)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: _ToolPromoCard(
                          eyebrow: 'TRANSPARENT',
                          title: 'Rate\nCalculator',
                          icon: Icons.calculate_outlined,
                          dark: true,
                          onTap: () => _openPage(const RateCalculatorScreen()),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ToolPromoCard(
                          eyebrow: 'PRECISION FIT',
                          title: 'Ring & Bangle\nSizer',
                          icon: Icons.straighten_rounded,
                          dark: false,
                          onTap: () => _openPage(const RingSizerScreen()),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // 8. Diamond Spotlight Banner
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: PressableScale(
                    onTap: () => store.setTab(1, category: ProductCategory.necklaces),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: SizedBox(
                        height: 178,
                        width: double.infinity,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            const JewelleryImage(assetPath: 'assets/images/hero_diamond.jpg'),
                            const DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                  colors: [
                                    Color(0xE80E0D0B),
                                    Color(0x990E0D0B),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'SPARKLE AROUND YOUR NECK',
                                    style: AppText.overline(
                                      size: 9.5,
                                      color: AppColors.goldBright,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Diamond Sparkle\nAtelier',
                                    style: AppText.display(
                                      24,
                                      color: AppColors.inkOnDark,
                                      height: 1.12,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: AppColors.goldGradient,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      'Discover Suite',
                                      style: AppText.body(
                                        11.5,
                                        color: AppColors.obsidian,
                                        weight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // 9. Client Testimonials
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: const SectionHeader(
                    eyebrow: 'Stories of Trust',
                    title: 'Voices of Aurelia',
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 176,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: MockData.testimonials.length,
                    itemBuilder: (_, i) {
                      final t = MockData.testimonials[i];
                      return Container(
                        width: 288,
                        margin: const EdgeInsets.only(right: 12),
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.sandBorder),
                          boxShadow: AppShadows.soft,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                for (var s = 0; s < t.rating; s++)
                                  const Icon(
                                    Icons.star_rounded,
                                    size: 16,
                                    color: AppColors.gold,
                                  ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Align(
                                    alignment: Alignment.centerRight,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.goldTint,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        t.tag,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppText.body(
                                          10,
                                          color: AppColors.goldDeep,
                                          weight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Expanded(
                              child: Text(
                                '“${t.quote}”',
                                maxLines: 4,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.body(
                                  12.5,
                                  color: AppColors.inkMuted,
                                  height: 1.42,
                                ),
                              ),
                            ),
                            Text(
                              '${t.name}  ·  ${t.city}',
                              style: AppText.body(
                                12,
                                color: AppColors.ink,
                                weight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // Footer trust pledge
                SizedBox(height: 24 + topPad * 0.1),
                Center(
                  child: Column(
                    children: [
                      const AureliaCrest(size: 26, color: AppColors.gold),
                      const SizedBox(height: 6),
                      Text(
                        AppBrand.bisLicense.toUpperCase(),
                        style: AppText.overline(size: 9.5, color: AppColors.inkSubtle),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Lifetime Exchange  ·  Insured Shipping  ·  Zero Hidden Fees',
                        style: AppText.body(11, color: AppColors.inkSubtle),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 106),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroBannerCard extends StatelessWidget {
  const _HeroBannerCard({
    required this.banner,
    required this.active,
    required this.onTap,
  });

  final HeroBanner banner;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Subtle Ken Burns zoom on active slide
              AnimatedScale(
                scale: active ? 1.06 : 1.0,
                duration: const Duration(milliseconds: 4800),
                curve: Curves.easeOut,
                child: JewelleryImage(assetPath: banner.imageAsset),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0.0, 0.42, 1.0],
                    colors: [
                      Color(0x280E0D0B),
                      Color(0x550E0D0B),
                      Color(0xEA0E0D0B),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.obsidian.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.goldBright.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Text(
                        banner.eyebrow,
                        style: AppText.overline(
                          size: 9,
                          color: AppColors.goldBright,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      banner.title,
                      style: AppText.display(
                        28,
                        color: AppColors.inkOnDark,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      banner.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(
                        12.5,
                        color: AppColors.inkOnDark.withValues(alpha: 0.82),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                      decoration: BoxDecoration(
                        gradient: AppColors.goldGradient,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: AppShadows.goldGlow,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            banner.ctaLabel,
                            style: AppText.body(
                              12.5,
                              color: AppColors.obsidian,
                              weight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            size: 14,
                            color: AppColors.obsidian,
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
    );
  }
}

class _LiveRateTickerCard extends StatelessWidget {
  const _LiveRateTickerCard({required this.rates, required this.onTap});

  final MetalRates rates;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final gUp = rates.goldChangePct >= 0;
    final sUp = rates.silverChangePct >= 0;
    return PressableScale(
      onTap: onTap,
      child: GoldShimmerSweep(
        borderRadius: BorderRadius.circular(22),
        intensity: 0.14,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: AppColors.cardGoldGlow,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.35)),
            boxShadow: AppShadows.lifted,
          ),
          child: Column(
            children: [
              Row(
                children: [
                  const PulsingLiveDot(),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      'LIVE GOLD & SILVER RATE',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.overline(size: 10, color: AppColors.goldBright),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    rates.isLiveApi ? 'Market' : 'Demo Live',
                    style: AppText.body(10.5, color: AppColors.emeraldBright, weight: FontWeight.w600),
                  ),
                  const SizedBox(width: 2),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 16,
                    color: AppColors.goldBright,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _TickerColumn(
                      label: '22KT Gold · 10g',
                      value: Fmt.inr(rates.gold22kPer10g),
                      pct: Fmt.percent(rates.goldChangePct),
                      isUp: gUp,
                      sub: '24KT ${Fmt.inr(rates.gold24kPer10g)}',
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 52,
                    margin: const EdgeInsets.symmetric(horizontal: 12),
                    color: AppColors.obsidianBorder,
                  ),
                  Expanded(
                    child: _TickerColumn(
                      label: 'Silver 999 · 1kg',
                      value: Fmt.inr(rates.silver999PerKg),
                      pct: Fmt.percent(rates.silverChangePct),
                      isUp: sUp,
                      sub: '18KT ${Fmt.inr(rates.gold18kPer10g)}',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TickerColumn extends StatelessWidget {
  const _TickerColumn({
    required this.label,
    required this.value,
    required this.pct,
    required this.isUp,
    required this.sub,
  });

  final String label;
  final String value;
  final String pct;
  final bool isUp;
  final String sub;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppText.body(11, color: AppColors.inkOnDarkMuted),
        ),
        const SizedBox(height: 3),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          child: Text(
            value,
            key: ValueKey(value),
            style: AppText.price(18, color: AppColors.goldBright),
          ),
        ),
        const SizedBox(height: 3),
        Row(
          children: [
            Text(
              '${isUp ? '▲' : '▼'} $pct',
              style: AppText.body(
                10,
                color: isUp ? AppColors.emeraldBright : const Color(0xFFFF8A8E),
                weight: FontWeight.w700,
                tabular: true,
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                sub,
                overflow: TextOverflow.ellipsis,
                style: AppText.body(
                  10,
                  color: AppColors.inkOnDarkMuted.withValues(alpha: 0.78),
                  tabular: true,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.highlight = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: PressableScale(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
          decoration: BoxDecoration(
            color: highlight ? AppColors.goldTint : AppColors.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: highlight
                  ? AppColors.gold.withValues(alpha: 0.55)
                  : AppColors.sandBorder,
            ),
            boxShadow: AppShadows.soft,
          ),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: highlight ? AppColors.goldGradient : null,
                  color: highlight ? null : AppColors.cream,
                  borderRadius: BorderRadius.circular(13),
                ),
                alignment: Alignment.center,
                child: Icon(
                  icon,
                  size: 20,
                  color: highlight ? AppColors.obsidian : AppColors.goldDeep,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: AppText.body(
                  11,
                  color: AppColors.ink,
                  weight: FontWeight.w600,
                  height: 1.18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryBubble extends StatelessWidget {
  const _CategoryBubble({
    required this.label,
    required this.asset,
    required this.onTap,
  });

  final String label;
  final String asset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: Container(
        width: 76,
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          children: [
            Container(
              width: 70,
              height: 70,
              padding: const EdgeInsets.all(2.5),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.goldGradient,
              ),
              child: Container(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.ivory,
                ),
                padding: const EdgeInsets.all(2),
                child: ClipOval(
                  child: JewelleryImage(assetPath: asset),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.body(11.5, color: AppColors.ink, weight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoldCoinSpotlight extends StatelessWidget {
  const _GoldCoinSpotlight({
    required this.rates,
    required this.onBuyNow,
    required this.onViewCoin,
  });

  final MetalRates rates;
  final VoidCallback onBuyNow;
  final VoidCallback onViewCoin;

  @override
  Widget build(BuildContext context) {
    final coinPrice = rates.ratePerGram(MetalType.gold24k) * 5;
    return PressableScale(
      onTap: onViewCoin,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: AppColors.obsidianGradient,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.32)),
          boxShadow: AppShadows.lifted,
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: SizedBox(
                width: 108,
                height: 108,
                child: const JewelleryImage(assetPath: 'assets/images/gold_coin.jpg'),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '24KT · 999.9 PURE',
                    style: AppText.overline(size: 9.5, color: AppColors.goldBright),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Lakshmi-Ganesh\nSovereign Coin',
                    style: AppText.display(18, color: AppColors.inkOnDark, height: 1.15),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '5 gm from ${Fmt.inr(coinPrice)}',
                    style: AppText.price(13, color: AppColors.goldBright),
                  ),
                  const SizedBox(height: 10),
                  PressableScale(
                    onTap: onBuyNow,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        gradient: AppColors.goldGradient,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        'Start from ₹100',
                        style: AppText.body(
                          11.5,
                          color: AppColors.obsidian,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ),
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

class _FeaturedProductCard extends StatelessWidget {
  const _FeaturedProductCard({
    required this.product,
    required this.rates,
    required this.wishlisted,
    required this.onToggleWish,
    required this.onTap,
  });

  final JewelleryProduct product;
  final MetalRates rates;
  final bool wishlisted;
  final VoidCallback onToggleWish;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final total = product.priceWith(rates).total;
    return PressableScale(
      onTap: onTap,
      child: Container(
        width: 192,
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.sandBorder),
          boxShadow: AppShadows.soft,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Hero(
                  tag: 'prod_${product.id}',
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(21)),
                    child: SizedBox(
                      height: 170,
                      width: double.infinity,
                      child: JewelleryImage(assetPath: product.imageAsset),
                    ),
                  ),
                ),
                if (product.badge != null)
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.obsidian.withValues(alpha: 0.82),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        product.badge!,
                        style: AppText.body(
                          9.5,
                          color: AppColors.goldBright,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: WishlistHeartButton(
                    active: wishlisted,
                    onTap: onToggleWish,
                    size: 32,
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.display(14, height: 1.2),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${product.metal.hallmark} · ${product.weightGrams.toStringAsFixed(1)} g',
                    style: AppText.body(11, color: AppColors.inkMuted),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    Fmt.inr(total),
                    style: AppText.price(15, color: AppColors.obsidian),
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

class _ToolPromoCard extends StatelessWidget {
  const _ToolPromoCard({
    required this.eyebrow,
    required this.title,
    required this.icon,
    required this.dark,
    required this.onTap,
  });

  final String eyebrow;
  final String title;
  final IconData icon;
  final bool dark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: dark ? AppColors.obsidianGradient : null,
          color: dark ? null : AppColors.goldTint,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: dark
                ? AppColors.gold.withValues(alpha: 0.35)
                : AppColors.gold.withValues(alpha: 0.45),
          ),
          boxShadow: AppShadows.soft,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: dark
                    ? AppColors.gold.withValues(alpha: 0.16)
                    : AppColors.card,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Icon(
                icon,
                size: 20,
                color: dark ? AppColors.goldBright : AppColors.goldDeep,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              eyebrow,
              style: AppText.overline(
                size: 9,
                color: dark ? AppColors.goldBright : AppColors.goldDeep,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              title,
              style: AppText.display(
                17,
                color: dark ? AppColors.inkOnDark : AppColors.ink,
                height: 1.15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
