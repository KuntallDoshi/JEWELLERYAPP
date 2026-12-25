import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/luxury_widgets.dart';
import '../../data/app_store.dart';
import '../../data/mock_data.dart';
import '../../data/models.dart';

/// Gold SIP Savings Schemes (11+1 / 7+1 / 18+1) with interactive return calculator,
/// active passbook cards, and How It Works timeline.
class GoldSipScreen extends StatefulWidget {
  const GoldSipScreen({super.key});

  @override
  State<GoldSipScreen> createState() => _GoldSipScreenState();
}

class _GoldSipScreenState extends State<GoldSipScreen> {
  int _selectedPlanIdx = 0;
  double _monthlyAmount = 5000;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final plan = MockData.sipPlans[_selectedPlanIdx];
    final rate22 = store.rates.ratePerGram(MetalType.gold22k);
    final totalPaid = _monthlyAmount * plan.payMonths;
    final bonusValue = _monthlyAmount * plan.bonusMonths;
    final maturityValue = totalPaid + bonusValue;
    final estGrams = rate22 > 0 ? maturityValue / rate22 : 0.0;

    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(
        backgroundColor: AppColors.ivory,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Gold SIP Schemes', style: AppText.display(22)),
            Text(
              'Smart monthly savings with bonus installments',
              style: AppText.body(11, color: AppColors.inkMuted),
            ),
          ],
        ),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 112),
        children: [
          // Active Passbooks Summary (if enrolled)
          if (store.activeSips.isNotEmpty) ...[
            Text('YOUR ACTIVE PASSBOOK', style: AppText.overline(size: 10, color: AppColors.goldDeep)),
            const SizedBox(height: 8),
            for (final sip in store.activeSips)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.gold.withValues(alpha: 0.45)),
                  boxShadow: AppShadows.soft,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            sip.planName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.display(16),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.emeraldTint,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'ACTIVE',
                            style: AppText.overline(size: 9, color: AppColors.emerald),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${Fmt.inr(sip.monthlyAmount)}/mo  ·  ${sip.paidMonths} of ${sip.totalMonths} paid  ·  +${sip.bonusMonths} Free',
                      style: AppText.body(12, color: AppColors.inkMuted),
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: (sip.paidMonths / sip.totalMonths).clamp(0.0, 1.0),
                        minHeight: 7,
                        backgroundColor: AppColors.cream,
                        color: AppColors.gold,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
          ],

          // Scheme Cards Selector
          const SectionHeader(
            eyebrow: 'Choose Your Plan',
            title: 'Curated Savings Plans',
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 196,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: MockData.sipPlans.length,
              itemBuilder: (_, i) {
                final s = MockData.sipPlans[i];
                final active = i == _selectedPlanIdx;
                return Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: PressableScale(
                    onTap: () => setState(() {
                      _selectedPlanIdx = i;
                      if (_monthlyAmount < s.minMonthly) {
                        _monthlyAmount = s.defaultMonthly.toDouble();
                      }
                    }),
                    child: AnimatedContainer(
                      duration: AppMotion.standard,
                      width: 264,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: s.gradientColors,
                        ),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: active
                              ? AppColors.goldBright
                              : Colors.white.withValues(alpha: 0.14),
                          width: active ? 2.0 : 1.0,
                        ),
                        boxShadow: active ? AppShadows.goldGlow : AppShadows.soft,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppColors.goldBright.withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  s.badge,
                                  style: AppText.overline(size: 8.5, color: AppColors.goldBright),
                                ),
                              ),
                              const Spacer(),
                              if (active)
                                const Icon(Icons.check_circle_rounded, color: AppColors.goldBright, size: 20),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            '${s.payMonths} + ${s.bonusMonths}',
                            style: AppText.display(
                              32,
                              color: AppColors.goldBright,
                              weight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            s.name,
                            style: AppText.display(17, color: AppColors.inkOnDark),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${s.highlight} · Min ${Fmt.inr(s.minMonthly)}/mo',
                            style: AppText.body(11.5, color: AppColors.inkOnDarkMuted),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 22),

          // Interactive SIP Return Calculator
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppColors.cardGoldGlow,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.gold.withValues(alpha: 0.35)),
              boxShadow: AppShadows.lifted,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'MONTHLY INSTALLMENT',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.overline(size: 9.5, color: AppColors.goldBright),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      Fmt.inr(_monthlyAmount),
                      style: AppText.price(22, color: AppColors.goldBright),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: AppColors.goldBright,
                    inactiveTrackColor: AppColors.obsidianBorder,
                    thumbColor: AppColors.goldBright,
                    overlayColor: AppColors.gold.withValues(alpha: 0.2),
                  ),
                  child: Slider(
                    value: _monthlyAmount.clamp(plan.minMonthly.toDouble(), 50000),
                    min: plan.minMonthly.toDouble(),
                    max: 50000,
                    divisions: ((50000 - plan.minMonthly) / 500).round().clamp(1, 100),
                    onChanged: (v) => setState(() => _monthlyAmount = (v / 500).round() * 500),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(Fmt.inr(plan.minMonthly), style: AppText.body(10.5, color: AppColors.inkOnDarkMuted)),
                    Text('₹50,000', style: AppText.body(10.5, color: AppColors.inkOnDarkMuted)),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _CalcMetric(
                        label: 'You Pay (${plan.payMonths} mo)',
                        value: Fmt.inr(totalPaid),
                      ),
                    ),
                    Expanded(
                      child: _CalcMetric(
                        label: 'Aurelia Bonus',
                        value: '+${Fmt.inr(bonusValue)}',
                        highlight: AppColors.emeraldBright,
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24, color: AppColors.obsidianBorder),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('MATURITY VALUE', style: AppText.overline(size: 9.5, color: AppColors.inkOnDarkMuted)),
                          const SizedBox(height: 3),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              Fmt.inr(maturityValue),
                              style: AppText.price(24, color: AppColors.goldBright),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.obsidianCard,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.obsidianBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('EST. 22KT GOLD', style: AppText.overline(size: 8.5, color: AppColors.inkOnDarkMuted)),
                          Text(
                            Fmt.grams(estGrams, decimals: 2),
                            style: AppText.price(15, color: AppColors.inkOnDark),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                GoldGradientButton(
                  label: 'Start ${plan.name}',
                  icon: Icons.auto_awesome_rounded,
                  onTap: () {
                    store.enrollSip(plan, _monthlyAmount);
                    showLuxurySuccessSheet(
                      context,
                      title: 'SIP Plan Activated!',
                      subtitle: 'Your 1st installment is paid and +25 Jewel Coins have been credited.',
                      detailLabel: 'Maturity Value',
                      detailValue: Fmt.inr(maturityValue),
                      icon: Icons.trending_up_rounded,
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Benefits
          const SectionHeader(eyebrow: 'Plan Privileges', title: 'Why Choose This Plan'),
          const SizedBox(height: 12),
          for (final benefit in plan.benefits)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 2),
                    width: 22,
                    height: 22,
                    decoration: const BoxDecoration(
                      color: AppColors.goldTint,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check_rounded, size: 14, color: AppColors.goldDeep),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(benefit, style: AppText.body(13, color: AppColors.inkMuted, height: 1.4)),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 16),
          const SectionHeader(eyebrow: '5 Simple Steps', title: 'How It Works'),
          const SizedBox(height: 12),
          for (final step in const [
            ('01', 'Choose Monthly Amount', 'Pick your comfortable installment starting from ₹2,000.'),
            ('02', 'Complete Quick KYC', 'Verify name & nominee inside your Aurelia profile.'),
            ('03', 'Automate Monthly Payments', 'Pay smoothly via UPI AutoPay or debit card.'),
            ('04', 'Unlock Bonus Month', 'Aurelia credits 1 full installment bonus at maturity.'),
            ('05', 'Redeem at Any Boutique', 'Handpick your bridal or diamond piece at zero hassle.'),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.sandBorder),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        gradient: AppColors.obsidianGradient,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        step.$1,
                        style: AppText.price(12, color: AppColors.goldBright),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(step.$2, style: AppText.body(13.5, weight: FontWeight.w700)),
                          Text(step.$3, style: AppText.body(11.5, color: AppColors.inkMuted)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CalcMetric extends StatelessWidget {
  const _CalcMetric({required this.label, required this.value, this.highlight});
  final String label;
  final String value;
  final Color? highlight;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.body(11.5, color: AppColors.inkOnDarkMuted)),
        const SizedBox(height: 3),
        Text(
          value,
          style: AppText.price(17, color: highlight ?? AppColors.inkOnDark),
        ),
      ],
    );
  }
}
