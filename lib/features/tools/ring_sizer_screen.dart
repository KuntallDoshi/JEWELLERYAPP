import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/luxury_widgets.dart';

/// Interactive visual Ring & Bangle Sizer (vastly upgrades reference video's static image guide!).
class RingSizerScreen extends StatefulWidget {
  const RingSizerScreen({super.key});

  @override
  State<RingSizerScreen> createState() => _RingSizerScreenState();
}

class _RingSizerScreenState extends State<RingSizerScreen> {
  bool _isRing = true;
  double _diameterMm = 17.3;

  static const _ringChart = [
    (ind: '8', us: '4.5', mm: 15.3),
    (ind: '10', us: '5.5', mm: 15.9),
    (ind: '12', us: '6', mm: 16.5),
    (ind: '14', us: '7', mm: 17.3),
    (ind: '16', us: '7.5', mm: 17.9),
    (ind: '18', us: '8.5', mm: 18.5),
    (ind: '20', us: '9.5', mm: 19.1),
  ];

  static const _bangleChart = [
    (ind: '2.2', us: 'Small', mm: 54.0),
    (ind: '2.4', us: 'Medium', mm: 57.2),
    (ind: '2.6', us: 'Large', mm: 60.3),
    (ind: '2.8', us: 'XL', mm: 63.5),
  ];

  (String, String) _matchSize(double mm) {
    if (_isRing) {
      var best = _ringChart.first;
      for (final row in _ringChart) {
        if ((row.mm - mm).abs() < (best.mm - mm).abs()) best = row;
      }
      return ('IND ${best.ind}', 'US ${best.us}');
    } else {
      var best = _bangleChart.first;
      for (final row in _bangleChart) {
        if ((row.mm - mm).abs() < (best.mm - mm).abs()) best = row;
      }
      return ('Size ${best.ind}', best.us);
    }
  }

  @override
  Widget build(BuildContext context) {
    final circumference = _diameterMm * math.pi;
    final matched = _matchSize(_diameterMm);

    // Visual preview scale
    final pxDiameter = _isRing
        ? (_diameterMm * 6.8).clamp(72.0, 178.0)
        : (_diameterMm * 2.8).clamp(115.0, 200.0);

    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(title: Text('Size Guide & Sizer', style: AppText.display(22))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
        children: [
          Row(
            children: [
              Expanded(
                child: _SizerTab(
                  label: 'Ring Sizer',
                  active: _isRing,
                  onTap: () => setState(() {
                    _isRing = true;
                    _diameterMm = 17.3;
                  }),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SizerTab(
                  label: 'Bangle Sizer',
                  active: !_isRing,
                  onTap: () => setState(() {
                    _isRing = false;
                    _diameterMm = 57.2;
                  }),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          // Live Obsidian Measurement Pad
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: AppColors.obsidianGradient,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: AppColors.gold.withValues(alpha: 0.35)),
              boxShadow: AppShadows.lifted,
            ),
            child: Column(
              children: [
                Text(
                  _isRing
                      ? 'PLACE AN EXISTING RING ON THE CIRCLE'
                      : 'ALIGN BANGLE INNER EDGE WITH CIRCLE',
                  textAlign: TextAlign.center,
                  style: AppText.overline(size: 9.5, color: AppColors.goldBright),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 220,
                  child: Center(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 120),
                      width: pxDiameter,
                      height: pxDiameter,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.goldBright, width: 3.0),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.gold.withValues(alpha: 0.25),
                            blurRadius: 24,
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            matched.$1,
                            style: AppText.display(20, color: AppColors.goldBright),
                          ),
                          Text(
                            '${_diameterMm.toStringAsFixed(1)} mm',
                            style: AppText.price(12.5, color: AppColors.inkOnDark),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: AppColors.goldBright,
                    inactiveTrackColor: AppColors.obsidianBorder,
                    thumbColor: AppColors.goldBright,
                  ),
                  child: Slider(
                    value: _diameterMm,
                    min: _isRing ? 14.5 : 52.0,
                    max: _isRing ? 20.5 : 66.0,
                    onChanged: (v) => setState(() => _diameterMm = v),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(child: _ReadoutPill(label: 'Indian Size', value: matched.$1)),
                    Expanded(child: _ReadoutPill(label: _isRing ? 'US Size' : 'Fit', value: matched.$2)),
                    Expanded(child: _ReadoutPill(label: 'Circumference', value: '${circumference.toStringAsFixed(1)} mm')),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const SectionHeader(eyebrow: 'Method 1', title: 'String / Paper Guide'),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.sandBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '1. Wrap a thin strip of paper snugly around the base of your finger.\n'
                  '2. Mark where the ends overlap with a fine pen.\n'
                  '3. Lay flat on a ruler and measure the length in millimeters (circumference).\n'
                  '4. Match it with the table below for your exact Aurelia size.',
                  style: AppText.body(13, color: AppColors.inkMuted, height: 1.55),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.sandBorder),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: Text(_isRing ? 'IND' : 'SIZE', style: AppText.overline(size: 9.5, color: AppColors.goldDeep))),
                    Expanded(child: Text(_isRing ? 'US' : 'FIT', style: AppText.overline(size: 9.5, color: AppColors.goldDeep))),
                    Expanded(child: Text('DIAMETER', style: AppText.overline(size: 9.5, color: AppColors.goldDeep))),
                  ],
                ),
                const Divider(height: 16),
                for (final row in _isRing ? _ringChart : _bangleChart)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Expanded(child: Text(row.ind, style: AppText.body(13, weight: FontWeight.w700))),
                        Expanded(child: Text(row.us, style: AppText.body(13, color: AppColors.inkMuted))),
                        Expanded(child: Text('${row.mm.toStringAsFixed(1)} mm', style: AppText.price(13))),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SizerTab extends StatelessWidget {
  const _SizerTab({required this.label, required this.active, required this.onTap});
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.fast,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          gradient: active ? AppColors.obsidianGradient : null,
          color: active ? null : AppColors.card,
          borderRadius: BorderRadius.circular(14),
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

class _ReadoutPill extends StatelessWidget {
  const _ReadoutPill({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(label, style: AppText.body(10.5, color: AppColors.inkOnDarkMuted)),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, style: AppText.price(14, color: AppColors.goldBright)),
          ),
        ],
      ),
    );
  }
}
