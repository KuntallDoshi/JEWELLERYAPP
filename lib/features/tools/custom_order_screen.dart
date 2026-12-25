import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/luxury_widgets.dart';

/// Bespoke Custom Bridal Order inquiry screen.
class CustomOrderScreen extends StatefulWidget {
  const CustomOrderScreen({super.key});

  @override
  State<CustomOrderScreen> createState() => _CustomOrderScreenState();
}

class _CustomOrderScreenState extends State<CustomOrderScreen> {
  final TextEditingController _notesCtrl = TextEditingController();
  String _category = 'Bridal Necklace';
  String _budget = '₹2L – ₹5L';

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(title: Text('Custom Bridal Order', style: AppText.display(22))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
        children: [
          Text(
            'Commission a one-of-a-kind heirloom crafted with our master Jaipur & Ahmedabad karigars.',
            style: AppText.body(13.5, color: AppColors.inkMuted, height: 1.45),
          ),
          const SizedBox(height: 18),
          Text('JEWELLERY TYPE', style: AppText.overline(size: 10, color: AppColors.goldDeep)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in const ['Bridal Necklace', 'Solitaire Ring', 'Bangle Set', 'Temple Haram'])
                ChoiceChip(
                  label: Text(c),
                  selected: _category == c,
                  selectedColor: AppColors.goldTint,
                  onSelected: (_) => setState(() => _category = c),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text('ESTIMATED BUDGET', style: AppText.overline(size: 10, color: AppColors.goldDeep)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final b in const ['Under ₹1L', '₹1L – ₹2L', '₹2L – ₹5L', '₹5L+'])
                ChoiceChip(
                  label: Text(b),
                  selected: _budget == b,
                  selectedColor: AppColors.goldTint,
                  onSelected: (_) => setState(() => _budget = b),
                ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _notesCtrl,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Describe your dream piece',
              hintText: 'Preferred karat, stone colors, wedding date...',
            ),
          ),
          const SizedBox(height: 22),
          GoldGradientButton(
            label: 'Book Design Consultation',
            icon: Icons.design_services_rounded,
            onTap: () => showLuxurySuccessSheet(
              context,
              title: 'Consultation Requested',
              subtitle: 'Our head designer will share 3D CAD sketches and diamond options within 24 hours.',
              detailLabel: 'Commission Type',
              detailValue: _category,
              icon: Icons.design_services_rounded,
            ),
          ),
        ],
      ),
    );
  }
}
