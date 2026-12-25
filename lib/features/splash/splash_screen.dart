import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/luxury_widgets.dart';

/// Cinematic obsidian launch screen with rotating lotus-diamond crest & shimmer wordmark.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onComplete});

  final VoidCallback onComplete;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _intro;
  late final AnimationController _aura;
  Timer? _advanceTimer;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1650),
    )..forward();
    _aura = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    _advanceTimer = Timer(const Duration(milliseconds: 2450), _advance);
  }

  void _advance() {
    if (_finished || !mounted) return;
    _finished = true;
    widget.onComplete();
  }

  @override
  void dispose() {
    _advanceTimer?.cancel();
    _intro.dispose();
    _aura.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: GestureDetector(
        onTap: _advance,
        child: Scaffold(
        backgroundColor: AppColors.obsidian,
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Ambient champagne radial aura
            AnimatedBuilder(
              animation: _aura,
              builder: (_, _) {
                final glow = 0.16 + 0.08 * _aura.value;
                return DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0, -0.08),
                      radius: 0.78 + 0.1 * _aura.value,
                      colors: [
                        AppColors.gold.withValues(alpha: glow),
                        AppColors.obsidianRaised,
                        AppColors.obsidian,
                      ],
                    ),
                  ),
                );
              },
            ),
            const GoldDustField(particleCount: 30, opacity: 0.7),
            Center(
              child: AnimatedBuilder(
                animation: _intro,
                builder: (_, _) {
                  final scale = Curves.easeOutBack.transform(
                    (_intro.value * 1.25).clamp(0.0, 1.0),
                  );
                  final textFade = Curves.easeOut.transform(
                    ((_intro.value - 0.32) / 0.5).clamp(0.0, 1.0),
                  );
                  final lineWidth = Curves.easeOutCubic.transform(
                    ((_intro.value - 0.48) / 0.45).clamp(0.0, 1.0),
                  );
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Transform.scale(
                        scale: scale,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 112,
                              height: 112,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.goldBright
                                      .withValues(alpha: 0.22),
                                ),
                              ),
                            ),
                            AureliaCrest(
                              size: 80,
                              color: AppColors.goldBright,
                              strokeWidth: 1.7,
                              spinProgress: _intro.value,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),
                      Opacity(
                        opacity: textFade,
                        child: Transform.translate(
                          offset: Offset(0, 16 * (1 - textFade)),
                          child: ShaderMask(
                            shaderCallback: (bounds) =>
                                AppColors.goldGradient.createShader(bounds),
                            child: Text(
                              AppBrand.name,
                              style: AppText.display(
                                38,
                                color: Colors.white,
                                weight: FontWeight.w400,
                                letterSpacing: 11,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        width: 140 * lineWidth,
                        height: 1,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              AppColors.goldBright.withValues(alpha: 0.85),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Opacity(
                        opacity: textFade,
                        child: Text(
                          AppBrand.tagline,
                          style: AppText.overline(
                            size: 10,
                            color: AppColors.inkOnDarkMuted,
                            letterSpacing: 3.0,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            Positioned(
              bottom: 42,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  'BIS HALLMARKED  ·  999.9 FINE GOLD',
                  style: AppText.overline(
                    size: 9.5,
                    color: AppColors.gold.withValues(alpha: 0.55),
                    letterSpacing: 2.2,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }
}
