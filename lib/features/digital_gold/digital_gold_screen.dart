import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/luxury_widgets.dart';
import '../../data/app_store.dart';
import '../../data/mock_data.dart';
import '../../data/models.dart';
import '../rates/live_rates_sheet.dart';

/// Digital Gold & Silver Vault screen featuring live locked-rate countdown timer,
/// bidirectional Rupees ⇄ Grams calculator, 3% GST preview, and Buy/Lease/Redeem FAQs.
class DigitalGoldScreen extends StatefulWidget {
  const DigitalGoldScreen({super.key});

  @override
  State<DigitalGoldScreen> createState() => _DigitalGoldScreenState();
}

class _DigitalGoldScreenState extends State<DigitalGoldScreen> {
  bool _isGold = true;
  bool _buyInRupees = true;
  int _faqTab = 0; // 0: Buy, 1: Lease, 2: Redeem
  final Set<int> _expandedFaq = {0};

  final TextEditingController _amountCtrl = TextEditingController(text: '2500');
  Timer? _lockTimer;
  int _secondsLeft = 298; // 04:58 lock timer like reference video

  @override
  void initState() {
    super.initState();
    _lockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _secondsLeft = _secondsLeft > 1 ? _secondsLeft - 1 : 300;
      });
    });
  }

  @override
  void dispose() {
    _lockTimer?.cancel();
    _amountCtrl.dispose();
    super.dispose();
  }

  void _setQuickValue(String val) {
    HapticFeedback.selectionClick();
    setState(() => _amountCtrl.text = val);
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final rates = store.rates;
    final metal = _isGold ? MetalType.gold24k : MetalType.silver999;
    final ratePerGram = rates.ratePerGram(metal);

    final rawInput = double.tryParse(_amountCtrl.text.replaceAll(',', '').trim()) ?? 0.0;
    final grams = _buyInRupees
        ? (ratePerGram > 0 ? rawInput / ratePerGram : 0.0)
        : rawInput;
    final baseAmount = _buyInRupees ? rawInput : rawInput * ratePerGram;
    final gst = baseAmount * 0.03;
    final payable = baseAmount + gst;

    final faqs = switch (_faqTab) {
      1 => MockData.leaseFaqs,
      2 => MockData.redeemFaqs,
      _ => MockData.buyFaqs,
    };

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
      backgroundColor: AppColors.ivory,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Obsidian Vault Header
          SliverToBoxAdapter(
            child: Container(
              padding: EdgeInsets.fromLTRB(
                20,
                MediaQuery.paddingOf(context).top + 16,
                20,
                24,
              ),
              decoration: const BoxDecoration(
                gradient: AppColors.obsidianGradient,
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
              ),
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: GoldDustField(particleCount: 14, opacity: 0.4),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text('Digital Vault', style: AppText.display(26, color: AppColors.inkOnDark)),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppColors.emerald.withValues(alpha: 0.25),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppColors.emeraldBright.withValues(alpha: 0.45),
                              ),
                            ),
                            child: Row(
                              children: [
                                const PulsingLiveDot(),
                                const SizedBox(width: 6),
                                Text(
                                  '999.9 Insured',
                                  style: AppText.body(
                                    10.5,
                                    color: AppColors.emeraldBright,
                                    weight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      GoldShimmerSweep(
                        borderRadius: BorderRadius.circular(20),
                        intensity: 0.14,
                        child: Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: AppColors.obsidianCard.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.gold.withValues(alpha: 0.35)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'TOTAL VAULT PORTFOLIO',
                                style: AppText.overline(size: 9.5, color: AppColors.inkOnDarkMuted),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                Fmt.inr(store.totalVaultValue),
                                style: AppText.price(28, color: AppColors.goldBright),
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: _VaultStat(
                                      label: '24KT Gold Owned',
                                      value: Fmt.grams(store.goldVaultGrams),
                                      accent: AppColors.goldBright,
                                    ),
                                  ),
                                  Container(
                                    width: 1,
                                    height: 34,
                                    color: AppColors.obsidianBorder,
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: _VaultStat(
                                      label: 'Silver 999 Owned',
                                      value: Fmt.grams(store.silverVaultGrams, decimals: 1),
                                      accent: AppColors.silver,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 112),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Metal Switcher: 24KT Gold / Silver 999
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.cream,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.sandBorder),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _DarkToggle(
                            label: '24KT Gold',
                            active: _isGold,
                            onTap: () => setState(() {
                              _isGold = true;
                              _amountCtrl.text = _buyInRupees ? '2500' : '1';
                            }),
                          ),
                        ),
                        Expanded(
                          child: _DarkToggle(
                            label: 'Silver 999',
                            active: !_isGold,
                            onTap: () => setState(() {
                              _isGold = false;
                              _amountCtrl.text = _buyInRupees ? '1000' : '10';
                            }),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Locked Buying Rate + Animated Countdown Timer Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.gold.withValues(alpha: 0.4)),
                      boxShadow: AppShadows.soft,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _isGold ? 'Gold Buying Rate (24KT)' : 'Silver Buying Rate (999)',
                                style: AppText.body(12, color: AppColors.inkMuted),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${Fmt.inr(rates.displayRate(metal))} / ${metal.unitLabel}',
                                style: AppText.price(18, color: AppColors.obsidian),
                              ),
                              Text(
                                '${Fmt.inr(ratePerGram, decimals: 2)} per gram',
                                style: AppText.body(11, color: AppColors.emerald, weight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                        // Circular countdown badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.obsidian,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  value: _secondsLeft / 300,
                                  strokeWidth: 2.4,
                                  color: AppColors.goldBright,
                                  backgroundColor: AppColors.obsidianBorder,
                                ),
                              ),
                              const SizedBox(width: 7),
                              Text(
                                Fmt.timer(_secondsLeft),
                                style: AppText.price(13, color: AppColors.goldBright),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Buy in Rupees / Buy in Grams Switcher
                  Wrap(
                    spacing: 24,
                    runSpacing: 8,
                    children: [
                      _UnderlineTab(
                        label: 'Buy in Rupees',
                        active: _buyInRupees,
                        onTap: () => setState(() {
                          _buyInRupees = true;
                          _amountCtrl.text = _isGold ? '2500' : '1000';
                        }),
                      ),
                      _UnderlineTab(
                        label: 'Buy in Grams',
                        active: !_buyInRupees,
                        onTap: () => setState(() {
                          _buyInRupees = false;
                          _amountCtrl.text = _isGold ? '1' : '10';
                        }),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Input + live conversion card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.sandBorder),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _amountCtrl,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                style: AppText.price(24, color: AppColors.obsidian),
                                onChanged: (_) => setState(() {}),
                                decoration: InputDecoration(
                                  fillColor: AppColors.cream,
                                  prefixText: _buyInRupees ? '₹ ' : null,
                                  prefixStyle: AppText.price(22, color: AppColors.goldDeep),
                                  suffixText: _buyInRupees ? null : 'gm',
                                  suffixStyle: AppText.body(14, color: AppColors.inkMuted, weight: FontWeight.w700),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  _buyInRupees ? 'YOU RECEIVE' : 'BASE VALUE',
                                  style: AppText.overline(size: 9, color: AppColors.inkSubtle),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  _buyInRupees
                                      ? Fmt.grams(grams)
                                      : Fmt.inr(baseAmount),
                                  style: AppText.price(17, color: AppColors.goldDeep),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        // Quick amount pills
                        Row(
                          children: [
                            for (final chip in _buyInRupees
                                ? (_isGold
                                    ? const ['500', '1000', '2500', '5000']
                                    : const ['250', '500', '1000', '2500'])
                                : (_isGold
                                    ? const ['0.5', '1', '2', '5']
                                    : const ['10', '25', '50', '100']))
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 3),
                                  child: PressableScale(
                                    onTap: () => _setQuickValue(chip),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(vertical: 8),
                                      decoration: BoxDecoration(
                                        color: _amountCtrl.text == chip
                                            ? AppColors.goldTint
                                            : AppColors.ivory,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: _amountCtrl.text == chip
                                              ? AppColors.gold
                                              : AppColors.sandBorder,
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        _buyInRupees ? '₹$chip' : '$chip g',
                                        style: AppText.price(
                                          12,
                                          color: AppColors.ink,
                                          weight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const Divider(height: 1),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('GST (3%)', style: AppText.body(12, color: AppColors.inkMuted)),
                            Text(Fmt.inr(gst, decimals: 2), style: AppText.price(12.5, color: AppColors.inkMuted)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text('Total Payable', overflow: TextOverflow.ellipsis, style: AppText.body(14, weight: FontWeight.w700)),
                            ),
                            const SizedBox(width: 8),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(Fmt.inr(payable, decimals: 2), style: AppText.price(17, color: AppColors.obsidian)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  GoldGradientButton(
                    label: 'Proceed to Buy ${_isGold ? '24KT Gold' : 'Silver 999'}',
                    icon: Icons.lock_rounded,
                    onTap: payable < 50
                        ? null
                        : () {
                            store.buyDigitalMetal(
                              isGold: _isGold,
                              grams: grams,
                              totalPayable: payable,
                            );
                            showLuxurySuccessSheet(
                              context,
                              title: _isGold ? 'Gold Added to Vault!' : 'Silver Added to Vault!',
                              subtitle: 'Your purchase is securely backed by 999.9 physical bullion in insured vaults.',
                              detailLabel: 'Credited Weight',
                              detailValue: Fmt.grams(grams),
                              icon: Icons.savings_rounded,
                            );
                          },
                  ),
                  const SizedBox(height: 14),

                  // Set Price Alert Callout (mirrors reference video)
                  PressableScale(
                    onTap: () => showLiveRatesSheet(context),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.goldTint,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.gold.withValues(alpha: 0.4)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: AppColors.obsidian,
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: const Icon(
                              Icons.notifications_active_outlined,
                              size: 19,
                              color: AppColors.goldBright,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Set a Price Alert', style: AppText.body(13.5, weight: FontWeight.w700)),
                                Text(
                                  'Get notified instantly when gold hits your target.',
                                  style: AppText.body(11.5, color: AppColors.inkMuted),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded, color: AppColors.goldDeep),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 26),

                  // Buy / Lease / Redeem FAQ Section
                  const SectionHeader(
                    eyebrow: 'How It Works',
                    title: 'Vault Guide & FAQs',
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      for (var i = 0; i < 3; i++)
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(right: i < 2 ? 8 : 0),
                            child: _DarkToggle(
                              label: const ['Buy', 'Lease', 'Redeem'][i],
                              active: _faqTab == i,
                              onTap: () => setState(() {
                                _faqTab = i;
                                _expandedFaq
                                  ..clear()
                                  ..add(0);
                              }),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...List.generate(faqs.length, (i) {
                    final entry = faqs[i];
                    final open = _expandedFaq.contains(i);
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.sandBorder),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => setState(() {
                          if (!open) {
                            _expandedFaq.add(i);
                          } else {
                            _expandedFaq.remove(i);
                          }
                        }),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      entry.question,
                                      style: AppText.body(13.5, weight: FontWeight.w600),
                                    ),
                                  ),
                                  Icon(
                                    open ? Icons.remove_rounded : Icons.add_rounded,
                                    size: 18,
                                    color: AppColors.goldDeep,
                                  ),
                                ],
                              ),
                              AnimatedCrossFade(
                                duration: AppMotion.fast,
                                crossFadeState: open
                                    ? CrossFadeState.showFirst
                                    : CrossFadeState.showSecond,
                                firstChild: Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(
                                    entry.answer,
                                    style: AppText.body(12.5, color: AppColors.inkMuted, height: 1.45),
                                  ),
                                ),
                                secondChild: const SizedBox.shrink(),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
    );
  }
}

class _VaultStat extends StatelessWidget {
  const _VaultStat({required this.label, required this.value, required this.accent});
  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.body(10.5, color: AppColors.inkOnDarkMuted)),
        const SizedBox(height: 2),
        Text(value, style: AppText.price(16, color: accent)),
      ],
    );
  }
}

class _DarkToggle extends StatelessWidget {
  const _DarkToggle({required this.label, required this.active, required this.onTap});
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.fast,
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          gradient: active ? AppColors.obsidianGradient : null,
          color: active ? null : AppColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: active ? AppColors.gold : AppColors.sandBorder),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppText.body(
            13,
            color: active ? AppColors.goldBright : AppColors.inkMuted,
            weight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _UnderlineTab extends StatelessWidget {
  const _UnderlineTab({required this.label, required this.active, required this.onTap});
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Text(
            label,
            style: AppText.body(
              14,
              color: active ? AppColors.obsidian : AppColors.inkSubtle,
              weight: active ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          AnimatedContainer(
            duration: AppMotion.fast,
            height: 2.5,
            width: active ? 46 : 0,
            decoration: BoxDecoration(
              color: AppColors.gold,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}
