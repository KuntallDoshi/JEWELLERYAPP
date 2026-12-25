import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/luxury_widgets.dart';
import '../../data/app_store.dart';
import '../../data/models.dart';

/// Book My Gold — freeze today's live bullion rate for 7 days with a small booking deposit.
class BookGoldScreen extends StatefulWidget {
  const BookGoldScreen({super.key});

  @override
  State<BookGoldScreen> createState() => _BookGoldScreenState();
}

class _BookGoldScreenState extends State<BookGoldScreen> {
  MetalType _metal = MetalType.gold22k;
  double _grams = 10;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final ratePerG = store.rates.ratePerGram(_metal);
    final total = ratePerG * _grams;
    final deposit = total * 0.10;

    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(title: Text('Book My Gold', style: AppText.display(22))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppColors.obsidianGradient,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.gold.withValues(alpha: 0.4)),
              boxShadow: AppShadows.lifted,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('RATE PROTECTION · 7 DAYS', style: AppText.overline(size: 9.5, color: AppColors.goldBright)),
                const SizedBox(height: 8),
                Text(
                  'Lock today’s rate with just 10% advance',
                  style: AppText.display(22, color: AppColors.inkOnDark),
                ),
                const SizedBox(height: 6),
                Text(
                  'Protect your bridal or festive budget against market spikes. If rates dip, you still pay the lower price at checkout.',
                  style: AppText.body(12.5, color: AppColors.inkOnDarkMuted, height: 1.45),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('SELECT PURITY', style: AppText.overline(size: 10, color: AppColors.goldDeep)),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final m in const [MetalType.gold24k, MetalType.gold22k, MetalType.gold18k])
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: m == MetalType.gold18k ? 0 : 8),
                    child: PressableScale(
                      onTap: () => setState(() => _metal = m),
                      child: AnimatedContainer(
                        duration: AppMotion.fast,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _metal == m ? AppColors.obsidian : AppColors.card,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: _metal == m ? AppColors.gold : AppColors.sandBorder),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          m.label.replaceAll(' Gold', ''),
                          style: AppText.body(
                            13,
                            color: _metal == m ? AppColors.goldBright : AppColors.inkMuted,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('WEIGHT TO LOCK', style: AppText.overline(size: 10, color: AppColors.goldDeep)),
              Text(Fmt.grams(_grams, decimals: 0), style: AppText.price(20, color: AppColors.goldDeep)),
            ],
          ),
          Slider(
            value: _grams,
            min: 5,
            max: 100,
            divisions: 19,
            activeColor: AppColors.goldDeep,
            onChanged: (v) => setState(() => _grams = v),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.sandBorder),
            ),
            child: Column(
              children: [
                _LockRow('Locked Rate (${_metal.label})', '${Fmt.inr(store.rates.displayRate(_metal))} / 10g'),
                _LockRow('Total Gold Value', Fmt.inr(total)),
                const Divider(height: 22),
                _LockRow('10% Booking Deposit', Fmt.inr(deposit), highlight: true),
              ],
            ),
          ),
          const SizedBox(height: 22),
          GoldGradientButton(
            label: 'Lock Rate · Pay ${Fmt.inr(deposit)}',
            icon: Icons.lock_clock_rounded,
            onTap: () {
              store.bookGoldLock(_metal, _grams, deposit);
              showLuxurySuccessSheet(
                context,
                title: 'Gold Rate Locked!',
                subtitle: 'Your ${_metal.label} rate is guaranteed for the next 7 days across all Aurelia salons.',
                detailLabel: 'Locked Quantity',
                detailValue: Fmt.grams(_grams, decimals: 1),
                icon: Icons.lock_rounded,
              );
            },
          ),
        ],
      ),
    );
  }
}

class _LockRow extends StatelessWidget {
  const _LockRow(this.label, this.value, {this.highlight = false});
  final String label;
  final String value;
  final bool highlight;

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
              style: AppText.body(highlight ? 14 : 13, color: highlight ? AppColors.ink : AppColors.inkMuted, weight: highlight ? FontWeight.w700 : FontWeight.w400),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(value, style: AppText.price(highlight ? 18 : 14, color: highlight ? AppColors.goldDeep : AppColors.ink)),
            ),
          ),
        ],
      ),
    );
  }
}
