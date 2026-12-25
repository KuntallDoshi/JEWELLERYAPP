import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/luxury_widgets.dart';
import '../../data/app_store.dart';
import '../../data/models.dart';

/// Interactive Live Gold & Silver Market sheet with sparkline trends & Price Alert setup.
Future<void> showLiveRatesSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _LiveRatesSheetBody(),
  );
}

class _LiveRatesSheetBody extends StatefulWidget {
  const _LiveRatesSheetBody();

  @override
  State<_LiveRatesSheetBody> createState() => _LiveRatesSheetBodyState();
}

class _LiveRatesSheetBodyState extends State<_LiveRatesSheetBody> {
  bool _showGold = true;
  int _rangeIdx = 0; // 0: 7D, 1: 30D, 2: 1Y
  final TextEditingController _alertCtrl = TextEditingController();

  @override
  void dispose() {
    _alertCtrl.dispose();
    super.dispose();
  }

  List<double> _seriesForRange(List<double> base) {
    if (_rangeIdx == 0) return base;
    if (_rangeIdx == 1) {
      return [
        for (var i = 0; i < base.length; i++)
          base[i] * (0.97 + i * 0.0028),
      ];
    }
    return [
      for (var i = 0; i < base.length; i++)
        base[i] * (0.86 + i * 0.0127),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final rates = store.rates;
    final series = _seriesForRange(
      _showGold ? rates.goldHistory : rates.silverHistory,
    );
    final pct = _showGold ? rates.goldChangePct : rates.silverChangePct;
    final isUp = pct >= 0;

    return Container(
      margin: const EdgeInsets.only(top: 72),
      padding: EdgeInsets.fromLTRB(
        20,
        14,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: AppColors.obsidian,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(
          top: BorderSide(color: AppColors.gold, width: 0.7),
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.obsidianBorder,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                const PulsingLiveDot(),
                const SizedBox(width: 8),
                Text(
                  rates.isLiveApi ? 'LIVE MARKET FEED' : 'LIVE DEMO FEED',
                  style: AppText.overline(
                    size: 10,
                    color: AppColors.emeraldBright,
                  ),
                ),
                const Spacer(),
                PressableScale(
                  onTap: () => store.refreshLiveRates(),
                  child: Row(
                    children: [
                      if (store.isRefreshingRates)
                        const SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(
                            strokeWidth: 1.8,
                            color: AppColors.goldBright,
                          ),
                        )
                      else
                        const Icon(
                          Icons.refresh_rounded,
                          size: 15,
                          color: AppColors.goldBright,
                        ),
                      const SizedBox(width: 5),
                      Text(
                        Fmt.clock(rates.updatedAt),
                        style: AppText.body(
                          11.5,
                          color: AppColors.inkOnDarkMuted,
                          tabular: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Bullion Rates & Alerts',
              style: AppText.display(26, color: AppColors.inkOnDark),
            ),
            const SizedBox(height: 16),
            // Gold / Silver segmented toggle
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.obsidianCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.obsidianBorder),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _SegChip(
                      label: 'Gold (24KT)',
                      active: _showGold,
                      onTap: () => setState(() => _showGold = true),
                    ),
                  ),
                  Expanded(
                    child: _SegChip(
                      label: 'Silver (999)',
                      active: !_showGold,
                      onTap: () => setState(() => _showGold = false),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            // Big price readout + trend chart
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: AppColors.cardGoldGlow,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.obsidianBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                Fmt.inr(
                                  _showGold ? rates.gold24kPer10g : rates.silver999PerKg,
                                ),
                                style: AppText.price(30, color: AppColors.goldBright),
                              ),
                              const SizedBox(width: 8),
                              Padding(
                                padding: const EdgeInsets.only(bottom: 5),
                                child: Text(
                                  _showGold ? '/ 10 gm' : '/ 1000 gm',
                                  style: AppText.body(
                                    12.5,
                                    color: AppColors.inkOnDarkMuted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: (isUp
                                  ? AppColors.emeraldBright
                                  : AppColors.ruby)
                              .withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${isUp ? '▲' : '▼'} ${Fmt.percent(pct)}',
                          style: AppText.body(
                            11.5,
                            color: isUp
                                ? AppColors.emeraldBright
                                : const Color(0xFFFF8A8E),
                            weight: FontWeight.w700,
                            tabular: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SparklineChart(
                    values: series,
                    height: 92,
                    lineColor: _showGold ? AppColors.goldBright : AppColors.silver,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      for (var i = 0; i < 3; i++)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: PressableScale(
                            onTap: () => setState(() => _rangeIdx = i),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: _rangeIdx == i
                                    ? AppColors.gold.withValues(alpha: 0.24)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: _rangeIdx == i
                                      ? AppColors.gold
                                      : AppColors.obsidianBorder,
                                ),
                              ),
                              child: Text(
                                const ['7D', '30D', '1Y'][i],
                                style: AppText.body(
                                  11,
                                  color: _rangeIdx == i
                                      ? AppColors.goldBright
                                      : AppColors.inkOnDarkMuted,
                                  weight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Full purity matrix
            Row(
              children: [
                Expanded(
                  child: _MiniRateTile(
                    label: '22KT (916)',
                    value: Fmt.inr(rates.gold22kPer10g),
                    unit: '/ 10g',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MiniRateTile(
                    label: '18KT (750)',
                    value: Fmt.inr(rates.gold18kPer10g),
                    unit: '/ 10g',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MiniRateTile(
                    label: 'Silver 999',
                    value: Fmt.inr(rates.silver999PerKg),
                    unit: '/ kg',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            // Set price alert
            Text(
              'SET INSTANT PRICE ALERT',
              style: AppText.overline(size: 10, color: AppColors.goldBright),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _alertCtrl,
                    keyboardType: TextInputType.number,
                    style: AppText.price(15, color: AppColors.inkOnDark),
                    decoration: InputDecoration(
                      fillColor: AppColors.obsidianCard,
                      hintText: _showGold
                          ? 'Target e.g. ${(rates.gold24kPer10g - 1500).round()}'
                          : 'Target e.g. ${(rates.silver999PerKg - 3000).round()}',
                      hintStyle:
                          AppText.body(13, color: AppColors.inkOnDarkMuted),
                      prefixText: '₹ ',
                      prefixStyle:
                          AppText.price(15, color: AppColors.goldBright),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide:
                            const BorderSide(color: AppColors.obsidianBorder),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                PressableScale(
                  onTap: () {
                    final parsed = double.tryParse(_alertCtrl.text.trim());
                    final target = parsed ??
                        (_showGold
                            ? rates.gold24kPer10g - 1500
                            : rates.silver999PerKg - 3000);
                    store.createPriceAlert(
                      _showGold ? MetalType.gold24k : MetalType.silver999,
                      target,
                    );
                    Navigator.of(context).pop();
                    showLuxuryToast(
                      context,
                      'Alert armed for ${Fmt.inr(target)}',
                      icon: Icons.notifications_active_rounded,
                    );
                  },
                  child: Container(
                    height: 52,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    decoration: BoxDecoration(
                      gradient: AppColors.goldGradient,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Notify Me',
                      style: AppText.body(
                        13,
                        color: AppColors.obsidian,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (store.alerts.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                '${store.alerts.length} active alert(s) watching live bullion prices.',
                style: AppText.body(11.5, color: AppColors.emeraldBright),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SegChip extends StatelessWidget {
  const _SegChip({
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
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          gradient: active ? AppColors.goldGradient : null,
          borderRadius: BorderRadius.circular(10),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppText.body(
            13,
            color: active ? AppColors.obsidian : AppColors.inkOnDarkMuted,
            weight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _MiniRateTile extends StatelessWidget {
  const _MiniRateTile({
    required this.label,
    required this.value,
    required this.unit,
  });
  final String label;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
      decoration: BoxDecoration(
        color: AppColors.obsidianCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.obsidianBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppText.body(10.5, color: AppColors.inkOnDarkMuted),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: AppText.price(13.5, color: AppColors.inkOnDark),
            ),
          ),
          Text(
            unit,
            style: AppText.body(9.5, color: AppColors.gold),
          ),
        ],
      ),
    );
  }
}
