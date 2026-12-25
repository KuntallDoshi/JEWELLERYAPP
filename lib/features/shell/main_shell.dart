import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/app_store.dart';
import '../../data/models.dart';
import '../catalog/catalog_screen.dart';
import '../digital_gold/digital_gold_screen.dart';
import '../gold_sip/gold_sip_screen.dart';
import '../home/home_screen.dart';
import '../tools/book_gold_screen.dart';
import '../tools/custom_order_screen.dart';
import '../tools/gift_card_screen.dart';
import '../tools/rate_calculator_screen.dart';
import '../tools/ring_sizer_screen.dart';
import '../tools/store_locator_screen.dart';
import '../wallet/bag_screen.dart';
import '../wallet/transactions_screen.dart';
import '../wallet/wallet_screen.dart';

/// Root authenticated app shell with floating frosted obsidian pill bottom navigation
/// and luxury slide-out atelier drawer.
class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.onLogout});

  final VoidCallback onLogout;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  static const _tabs = [
    _NavItem(label: 'Home', icon: Icons.auto_awesome_outlined, activeIcon: Icons.auto_awesome),
    _NavItem(label: 'Catalog', icon: Icons.grid_view_rounded, activeIcon: Icons.grid_view_rounded),
    _NavItem(label: 'Digi Gold', icon: Icons.savings_outlined, activeIcon: Icons.savings_rounded),
    _NavItem(label: 'Gold SIP', icon: Icons.trending_up_rounded, activeIcon: Icons.trending_up_rounded),
    _NavItem(label: 'Wallet', icon: Icons.account_balance_wallet_outlined, activeIcon: Icons.account_balance_wallet_rounded),
  ];

  void _openRoute(Widget page) {
    Navigator.of(context).pop();
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, _, _) => page,
        transitionsBuilder: (_, anim, _, child) => FadeTransition(
          opacity: anim,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.05, 0),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: anim, curve: AppMotion.glide)),
            child: child,
          ),
        ),
        transitionDuration: AppMotion.standard,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final idx = store.tabIndex;

    final screens = [
      HomeScreen(onOpenDrawer: () => _scaffoldKey.currentState?.openDrawer()),
      const CatalogScreen(),
      const DigitalGoldScreen(),
      const GoldSipScreen(),
      const WalletScreen(),
    ];

    return Scaffold(
      key: _scaffoldKey,
      extendBody: true,
      backgroundColor: AppColors.ivory,
      drawer: _AtelierDrawer(
        onOpenRoute: _openRoute,
        onSelectTab: (i, {ProductCategory? cat}) {
          Navigator.of(context).pop();
          store.setTab(i, category: cat);
        },
        onLogout: () {
          Navigator.of(context).pop();
          store.logout();
          widget.onLogout();
        },
      ),
      body: AnimatedSwitcher(
        duration: AppMotion.standard,
        switchInCurve: AppMotion.glide,
        transitionBuilder: (child, anim) => FadeTransition(
          opacity: anim,
          child: child,
        ),
        child: KeyedSubtree(
          key: ValueKey(idx),
          child: screens[idx],
        ),
      ),
      bottomNavigationBar: _FloatingPillNav(
        items: _tabs,
        activeIndex: idx,
        onTap: (i) {
          HapticFeedback.selectionClick();
          store.setTab(i);
        },
      ),
    );
  }
}

class _NavItem {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });
  final String label;
  final IconData icon;
  final IconData activeIcon;
}

class _FloatingPillNav extends StatelessWidget {
  const _FloatingPillNav({
    required this.items,
    required this.activeIndex,
    required this.onTap,
  });

  final List<_NavItem> items;
  final int activeIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(14, 0, 14, bottom > 0 ? bottom : 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            height: 66,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.obsidian.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: AppColors.gold.withValues(alpha: 0.3),
              ),
              boxShadow: AppShadows.lifted,
            ),
            child: Row(
              children: List.generate(items.length, (i) {
                final item = items[i];
                final active = i == activeIndex;
                return Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onTap(i),
                    child: AnimatedContainer(
                      duration: AppMotion.standard,
                      curve: AppMotion.glide,
                      decoration: BoxDecoration(
                        gradient: active ? AppColors.goldGradient : null,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedScale(
                            scale: active ? 1.08 : 1.0,
                            duration: AppMotion.fast,
                            child: Icon(
                              active ? item.activeIcon : item.icon,
                              size: 20,
                              color: active
                                  ? AppColors.obsidian
                                  : AppColors.inkOnDarkMuted,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.body(
                              10,
                              weight: active ? FontWeight.w700 : FontWeight.w500,
                              color: active
                                  ? AppColors.obsidian
                                  : AppColors.inkOnDarkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _AtelierDrawer extends StatelessWidget {
  const _AtelierDrawer({
    required this.onOpenRoute,
    required this.onSelectTab,
    required this.onLogout,
  });

  final ValueChanged<Widget> onOpenRoute;
  final void Function(int, {ProductCategory? cat}) onSelectTab;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final user = store.user;
    return Drawer(
      backgroundColor: AppColors.ivory,
      width: MediaQuery.sizeOf(context).width * 0.82,
      child: Column(
        children: [
          // Obsidian luxury member header
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              22,
              MediaQuery.paddingOf(context).top + 22,
              22,
              22,
            ),
            decoration: const BoxDecoration(
              gradient: AppColors.obsidianGradient,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        gradient: AppColors.goldGradient,
                        shape: BoxShape.circle,
                        boxShadow: AppShadows.goldGlow,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        (user?.name.isNotEmpty ?? false)
                            ? user!.name[0].toUpperCase()
                            : 'A',
                        style: AppText.display(
                          24,
                          color: AppColors.obsidian,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.name ?? 'Valued Guest',
                            style: AppText.display(19, color: AppColors.inkOnDark),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            Fmt.maskedPhone(user?.phone ?? '7600067036'),
                            style: AppText.body(
                              12,
                              color: AppColors.inkOnDarkMuted,
                              tabular: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.obsidianCard,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.obsidianBorder),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(Icons.stars_rounded, size: 16, color: AppColors.goldBright),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                user?.memberTier ?? 'Royal Gold',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.body(11.5, color: AppColors.goldBright, weight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${store.jewelCoins} Coins',
                        style: AppText.price(12, color: AppColors.inkOnDark),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
              children: [
                _DrawerSectionLabel('ATELIER TOOLS'),
                _DrawerTile(
                  icon: Icons.calculate_outlined,
                  title: 'Jewellery Rate Calculator',
                  subtitle: 'Live karat, making & GST',
                  onTap: () => onOpenRoute(const RateCalculatorScreen()),
                ),
                _DrawerTile(
                  icon: Icons.straighten_rounded,
                  title: 'Ring & Bangle Sizer',
                  subtitle: 'Interactive millimeter guide',
                  onTap: () => onOpenRoute(const RingSizerScreen()),
                ),
                _DrawerTile(
                  icon: Icons.lock_clock_outlined,
                  title: 'Book My Gold',
                  subtitle: 'Freeze today’s bullion rate',
                  onTap: () => onOpenRoute(const BookGoldScreen()),
                ),
                _DrawerTile(
                  icon: Icons.card_giftcard_rounded,
                  title: 'E-Gift Cards',
                  subtitle: 'Instant festive gifting',
                  onTap: () => onOpenRoute(const GiftCardScreen()),
                ),
                _DrawerTile(
                  icon: Icons.design_services_outlined,
                  title: 'Custom Bridal Order',
                  subtitle: 'Bespoke design studio',
                  onTap: () => onOpenRoute(const CustomOrderScreen()),
                ),
                const Divider(height: 24),
                _DrawerSectionLabel('ACCOUNT & BOUTIQUES'),
                _DrawerTile(
                  icon: Icons.shopping_bag_outlined,
                  title: 'My Shopping Bag',
                  subtitle: '${store.bagCount} curated piece(s)',
                  onTap: () => onOpenRoute(const BagScreen()),
                ),
                _DrawerTile(
                  icon: Icons.receipt_long_outlined,
                  title: 'Transactions & Orders',
                  subtitle: 'Gold vault & SIP passbook',
                  onTap: () => onOpenRoute(const TransactionsScreen()),
                ),
                _DrawerTile(
                  icon: Icons.location_on_outlined,
                  title: 'Store Locator',
                  subtitle: '3 luxury salons nearby',
                  onTap: () => onOpenRoute(const StoreLocatorScreen()),
                ),
                _DrawerTile(
                  icon: Icons.diamond_outlined,
                  title: 'Bridal Trousseau Edit',
                  onTap: () => onSelectTab(1, cat: ProductCategory.bridal),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          SafeArea(
            top: false,
            child: ListTile(
              onTap: onLogout,
              leading: const Icon(Icons.logout_rounded, color: AppColors.ruby, size: 20),
              title: Text(
                'Sign Out (Return to OTP)',
                style: AppText.body(13.5, color: AppColors.ruby, weight: FontWeight.w600),
              ),
              trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.inkSubtle, size: 18),
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerSectionLabel extends StatelessWidget {
  const _DrawerSectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
      child: Text(
        text,
        style: AppText.overline(size: 9.5, color: AppColors.goldDeep),
      ),
    );
  }
}

class _DrawerTile extends StatelessWidget {
  const _DrawerTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.goldTint,
          borderRadius: BorderRadius.circular(10),
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: 19, color: AppColors.goldDeep),
      ),
      title: Text(title, style: AppText.body(13.5, weight: FontWeight.w600)),
      subtitle: subtitle != null
          ? Text(subtitle!, style: AppText.body(11.5, color: AppColors.inkMuted))
          : null,
      trailing: const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.inkSubtle),
      onTap: onTap,
    );
  }
}
