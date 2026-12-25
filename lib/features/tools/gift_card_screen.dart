import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/luxury_widgets.dart';
import '../../data/app_store.dart';

/// Luxury E-Gift Card creator with live preview card.
class GiftCardScreen extends StatefulWidget {
  const GiftCardScreen({super.key});

  @override
  State<GiftCardScreen> createState() => _GiftCardScreenState();
}

class _GiftCardScreenState extends State<GiftCardScreen> {
  final TextEditingController _nameCtrl = TextEditingController(text: 'Priya Sharma');
  final TextEditingController _msgCtrl = TextEditingController(text: 'Wishing you timeless radiance & prosperity!');
  int _amount = 10001;
  String _occasion = 'Wedding';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _msgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(title: Text('E-Gift Cards', style: AppText.display(22))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
        children: [
          // Live shimmer gift card preview
          GoldShimmerSweep(
            borderRadius: BorderRadius.circular(24),
            intensity: 0.2,
            child: Container(
              height: 204,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: AppColors.cardGoldGlow,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
                boxShadow: AppShadows.lifted,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const AureliaCrest(size: 28, color: AppColors.goldBright),
                      const SizedBox(width: 8),
                      Text(AppBrand.name, style: AppText.display(16, color: AppColors.inkOnDark, letterSpacing: 3)),
                      const Spacer(),
                      Text(_occasion.toUpperCase(), style: AppText.overline(size: 9, color: AppColors.goldBright)),
                    ],
                  ),
                  const Spacer(),
                  Text('GIFTED TO', style: AppText.overline(size: 8.5, color: AppColors.inkOnDarkMuted)),
                  Text(
                    _nameCtrl.text.trim().isEmpty ? 'Someone Special' : _nameCtrl.text.trim(),
                    style: AppText.display(22, color: AppColors.goldBright),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          _msgCtrl.text,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.body(11, color: AppColors.inkOnDarkMuted),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(Fmt.inr(_amount), style: AppText.price(22, color: AppColors.inkOnDark)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('OCCASION', style: AppText.overline(size: 10, color: AppColors.goldDeep)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final occ in const ['Wedding', 'Anniversary', 'Diwali', 'Birthday'])
                ChoiceChip(
                  label: Text(occ),
                  selected: _occasion == occ,
                  selectedColor: AppColors.goldTint,
                  onSelected: (_) => setState(() => _occasion = occ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text('SELECT VALUE', style: AppText.overline(size: 10, color: AppColors.goldDeep)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final amt in const [2501, 5001, 10001, 25001, 50001])
                PressableScale(
                  onTap: () => setState(() => _amount = amt),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: _amount == amt ? AppColors.obsidian : AppColors.card,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _amount == amt ? AppColors.gold : AppColors.sandBorder),
                    ),
                    child: Text(
                      Fmt.inr(amt),
                      style: AppText.price(13, color: _amount == amt ? AppColors.goldBright : AppColors.ink),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nameCtrl,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(labelText: 'Recipient Name'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _msgCtrl,
            onChanged: (_) => setState(() {}),
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Personal Note'),
          ),
          const SizedBox(height: 22),
          GoldGradientButton(
            label: 'Send Gift Card · ${Fmt.inr(_amount)}',
            icon: Icons.card_giftcard_rounded,
            onTap: () {
              final recipient = _nameCtrl.text.trim().isEmpty ? 'Loved One' : _nameCtrl.text.trim();
              store.buyGiftCard(recipient, _amount.toDouble());
              showLuxurySuccessSheet(
                context,
                title: 'Gift Card Sent!',
                subtitle: 'An encrypted Aurelia voucher for $recipient is ready to share via WhatsApp or Email.',
                detailLabel: 'Voucher Value',
                detailValue: Fmt.inr(_amount),
                icon: Icons.card_giftcard_rounded,
              );
            },
          ),
        ],
      ),
    );
  }
}
