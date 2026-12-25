import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/luxury_widgets.dart';
import '../../data/mock_data.dart';

/// Luxury showroom & boutique locator.
class StoreLocatorScreen extends StatelessWidget {
  const StoreLocatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(title: Text('Our Boutiques', style: AppText.display(22))),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
        itemCount: MockData.stores.length,
        itemBuilder: (_, i) {
          final store = MockData.stores[i];
          return Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: store.isFlagship
                    ? AppColors.gold.withValues(alpha: 0.55)
                    : AppColors.sandBorder,
              ),
              boxShadow: AppShadows.soft,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (store.isFlagship)
                      Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.obsidian,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text('FLAGSHIP', style: AppText.overline(size: 8.5, color: AppColors.goldBright)),
                      ),
                    Text(store.city.toUpperCase(), style: AppText.overline(size: 10, color: AppColors.goldDeep)),
                    const Spacer(),
                    Text(store.distance, style: AppText.price(12, color: AppColors.emerald)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(store.name, style: AppText.display(18)),
                const SizedBox(height: 4),
                Text(store.address, style: AppText.body(12.5, color: AppColors.inkMuted, height: 1.4)),
                const SizedBox(height: 6),
                Text(store.hours, style: AppText.body(11.5, color: AppColors.inkSubtle)),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.obsidian,
                          side: const BorderSide(color: AppColors.sandBorder),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () => showLuxuryToast(
                          context,
                          'Calling ${store.phone} (Demo)',
                          icon: Icons.call_rounded,
                        ),
                        icon: const Icon(Icons.call_outlined, size: 16),
                        label: const Text('Call Salon'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.obsidian,
                          foregroundColor: AppColors.goldBright,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () => showLuxuryToast(
                          context,
                          'Opening directions to ${store.name}',
                          icon: Icons.directions_rounded,
                        ),
                        icon: const Icon(Icons.directions_outlined, size: 16),
                        label: const Text('Directions'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
