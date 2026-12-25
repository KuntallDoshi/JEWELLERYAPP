import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/luxury_widgets.dart';
import '../../data/app_store.dart';
import '../../data/models.dart';

/// Live Jewellery Rate Calculator (mirrors reference video tool with luxury UI).
class RateCalculatorScreen extends StatefulWidget {
  const RateCalculatorScreen({super.key});

  @override
  State<RateCalculatorScreen> createState() => _RateCalculatorScreenState();
}

class _RateCalculatorScreenState extends State<RateCalculatorScreen> {
  MetalType _metal = MetalType.gold22k;
  final TextEditingController _weightCtrl = TextEditingController(text: '10');
  final TextEditingController _makingCtrl = TextEditingController(text: '14');
  final TextEditingController _diamondCtrl = TextEditingController(text: '0');
  final TextEditingController _otherCtrl = TextEditingController(text: '0');

  @override
  void dispose() {
    _weightCtrl.dispose();
    _makingCtrl.dispose();
    _diamondCtrl.dispose();
    _otherCtrl.dispose();
    super.dispose();
  }

  void _reset() {
    setState(() {
      _metal = MetalType.gold22k;
      _weightCtrl.text = '10';
      _makingCtrl.text = '14';
      _diamondCtrl.text = '0';
      _otherCtrl.text = '0';
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final ratePerGram = store.rates.ratePerGram(_metal);
    final weight = double.tryParse(_weightCtrl.text.trim()) ?? 0;
    final makingPct = double.tryParse(_makingCtrl.text.trim()) ?? 0;
    final diamond = double.tryParse(_diamondCtrl.text.trim()) ?? 0;
    final other = double.tryParse(_otherCtrl.text.trim()) ?? 0;

    final breakup = PriceBreakup.calculate(
      weightGrams: weight,
      ratePerGram: ratePerGram,
      makingPercent: makingPct,
      stoneCharges: diamond,
      otherCharges: other,
    );

    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(
        title: Text('Rate Calculator', style: AppText.display(22)),
        actions: [
          TextButton(
            onPressed: _reset,
            child: Text('Reset', style: AppText.body(13, color: AppColors.goldDeep, weight: FontWeight.w700)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
        children: [
          Text('CHOOSE KARAT / PURITY', style: AppText.overline(size: 10, color: AppColors.goldDeep)),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final m in MetalType.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: PressableScale(
                      onTap: () => setState(() => _metal = m),
                      child: AnimatedContainer(
                        duration: AppMotion.fast,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          gradient: _metal == m ? AppColors.obsidianGradient : null,
                          color: _metal == m ? null : AppColors.card,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: _metal == m ? AppColors.gold : AppColors.sandBorder,
                          ),
                        ),
                        child: Text(
                          m.label,
                          style: AppText.body(
                            12.5,
                            color: _metal == m ? AppColors.goldBright : AppColors.inkMuted,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.goldTint,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.gold.withValues(alpha: 0.4)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Live Rate · ${_metal.label}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(12.5, weight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      '${Fmt.inr(store.rates.displayRate(_metal))} / ${_metal.unitLabel}',
                      style: AppText.price(13.5, color: AppColors.goldDeep),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _CalcInput(
                  label: 'Weight (Grams)',
                  controller: _weightCtrl,
                  suffix: 'g',
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _CalcInput(
                  label: 'Making Charges',
                  controller: _makingCtrl,
                  suffix: '%',
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _CalcInput(
                  label: 'Diamond / Stone',
                  controller: _diamondCtrl,
                  prefix: '₹',
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _CalcInput(
                  label: 'Other Charges',
                  controller: _otherCtrl,
                  prefix: '₹',
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Live Obsidian Receipt Breakdown
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppColors.obsidianGradient,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.gold.withValues(alpha: 0.35)),
              boxShadow: AppShadows.lifted,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ESTIMATED BREAKDOWN', style: AppText.overline(size: 10, color: AppColors.goldBright)),
                const SizedBox(height: 14),
                _ReceiptRow('Metal Weight', Fmt.grams(weight, decimals: 2)),
                _ReceiptRow('Metal Value', Fmt.inr(breakup.metalValue)),
                _ReceiptRow('Making (${makingPct.toStringAsFixed(1)}%)', Fmt.inr(breakup.makingCharges)),
                if (diamond > 0) _ReceiptRow('Diamond / Stone', Fmt.inr(diamond)),
                if (other > 0) _ReceiptRow('Other Charges', Fmt.inr(other)),
                _ReceiptRow('GST (3%)', Fmt.inr(breakup.gst)),
                const Divider(height: 26, color: AppColors.obsidianBorder),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Payable Amount',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.display(18, color: AppColors.inkOnDark),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: AnimatedSwitcher(
                          duration: AppMotion.fast,
                          child: Text(
                            Fmt.inr(breakup.total),
                            key: ValueKey(breakup.total.round()),
                            style: AppText.price(24, color: AppColors.goldBright),
                          ),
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
    );
  }
}

class _CalcInput extends StatelessWidget {
  const _CalcInput({
    required this.label,
    required this.controller,
    this.prefix,
    this.suffix,
    required this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final String? prefix;
  final String? suffix;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.body(12, color: AppColors.inkMuted, weight: FontWeight.w600)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: AppText.price(16, color: AppColors.obsidian),
          onChanged: onChanged,
          decoration: InputDecoration(
            prefixText: prefix != null ? '$prefix ' : null,
            suffixText: suffix,
            prefixStyle: AppText.price(15, color: AppColors.goldDeep),
            suffixStyle: AppText.body(13, color: AppColors.inkMuted, weight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppText.body(13, color: AppColors.inkOnDarkMuted)),
          Text(value, style: AppText.price(14, color: AppColors.inkOnDark)),
        ],
      ),
    );
  }
}
