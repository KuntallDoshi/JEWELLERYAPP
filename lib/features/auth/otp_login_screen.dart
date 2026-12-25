import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/luxury_widgets.dart';
import '../../data/app_store.dart';

/// Luxury Mobile OTP authentication screen with drifting gold dust,
/// 6-digit animated pin boxes, countdown timer, shake error, and emerald verified burst.
class OtpLoginScreen extends StatefulWidget {
  const OtpLoginScreen({super.key, required this.onAuthenticated});

  final VoidCallback onAuthenticated;

  @override
  State<OtpLoginScreen> createState() => _OtpLoginScreenState();
}

class _OtpLoginScreenState extends State<OtpLoginScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _phoneCtrl = TextEditingController(text: '7600067036');
  final TextEditingController _otpCtrl = TextEditingController();
  final FocusNode _otpFocus = FocusNode();

  bool _otpSent = false;
  bool _isSending = false;
  bool _isVerifying = false;
  bool _isVerified = false;
  String? _error;
  int _resendSeconds = 30;
  Timer? _resendTimer;

  late final AnimationController _shakeCtrl;

  @override
  void initState() {
    super.initState();
    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _shakeCtrl.dispose();
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    _otpFocus.dispose();
    super.dispose();
  }

  void _triggerShake(String message) {
    HapticFeedback.heavyImpact();
    setState(() => _error = message);
    _shakeCtrl.forward(from: 0);
  }

  void _startCountdown() {
    _resendTimer?.cancel();
    setState(() => _resendSeconds = 30);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendSeconds <= 1) {
        timer.cancel();
        setState(() => _resendSeconds = 0);
      } else {
        setState(() => _resendSeconds--);
      }
    });
  }

  Future<void> _sendOtp() async {
    final digits = _phoneCtrl.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 10) {
      _triggerShake('Please enter a valid 10-digit mobile number.');
      return;
    }
    setState(() {
      _error = null;
      _isSending = true;
    });
    FocusScope.of(context).unfocus();
    await Future.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;
    HapticFeedback.mediumImpact();
    setState(() {
      _isSending = false;
      _otpSent = true;
      _otpCtrl.clear();
    });
    _startCountdown();
    Future.delayed(const Duration(milliseconds: 180), () {
      if (mounted) _otpFocus.requestFocus();
    });
  }

  Future<void> _verifyOtp() async {
    final code = _otpCtrl.text.trim();
    if (code.length != 6) {
      _triggerShake('Enter all 6 digits (demo OTP: ${AppBrand.demoOtp}).');
      return;
    }
    setState(() {
      _error = null;
      _isVerifying = true;
    });
    FocusScope.of(context).unfocus();
    await Future.delayed(const Duration(milliseconds: 520));
    if (!mounted) return;
    HapticFeedback.mediumImpact();
    setState(() {
      _isVerifying = false;
      _isVerified = true;
    });
    AppScope.of(context).loginWithOtp(_phoneCtrl.text.trim());
    await Future.delayed(const Duration(milliseconds: 850));
    if (mounted) widget.onAuthenticated();
  }

  void _fillDemoOtp() {
    HapticFeedback.selectionClick();
    _otpCtrl.text = AppBrand.demoOtp;
    setState(() => _error = null);
    _verifyOtp();
  }

  void _exploreAsGuest() {
    HapticFeedback.lightImpact();
    AppScope.of(context).loginAsGuest();
    widget.onAuthenticated();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
      backgroundColor: AppColors.obsidian,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Moody editorial jewellery backdrop
          Opacity(
            opacity: 0.34,
            child: const JewelleryImage(
              assetPath: 'assets/images/hero_polki.jpg',
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
            ),
          ),
          // Rich obsidian vertical vignette
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.0, 0.36, 0.72, 1.0],
                colors: [
                  Color(0x990E0D0B),
                  Color(0xCC0E0D0B),
                  Color(0xF50E0D0B),
                  AppColors.obsidian,
                ],
              ),
            ),
          ),
          const GoldDustField(particleCount: 22, opacity: 0.5),
          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(22, 18, 22, 24 + bottomInset),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top brand header + Skip button
                  Row(
                    children: [
                      const AureliaCrest(size: 34, color: AppColors.goldBright),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            AppBrand.name,
                            style: AppText.display(
                              19,
                              color: AppColors.inkOnDark,
                              letterSpacing: 4.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      PressableScale(
                        onTap: _exploreAsGuest,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.gold.withValues(alpha: 0.4),
                            ),
                            color: AppColors.obsidianRaised.withValues(alpha: 0.7),
                          ),
                          child: Text(
                            'Skip Demo',
                            style: AppText.body(
                              12,
                              color: AppColors.goldBright,
                              weight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 84),
                  FadeSlideIn(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.gold.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.gold.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Text(
                            'WELCOME GIFT · 100 JEWEL COINS',
                            style: AppText.overline(
                              size: 9.5,
                              color: AppColors.goldBright,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _isVerified
                              ? 'Welcome to\nAurelia Atelier'
                              : _otpSent
                                  ? 'Verify Your\nSignature Code'
                                  : 'Timeless Gold,\nAt Your Fingertips',
                          style: AppText.display(
                            34,
                            color: AppColors.inkOnDark,
                            height: 1.12,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _isVerified
                              ? 'Unlocking live bullion rates, digital vault & bridal collections...'
                              : _otpSent
                                  ? 'We sent a 6-digit code to ${Fmt.maskedPhone(_phoneCtrl.text)}'
                                  : 'Sign in with your mobile number to access live gold rates, Digital Gold vault & private bridal edits.',
                          style: AppText.body(
                            13.5,
                            color: AppColors.inkOnDarkMuted,
                            height: 1.48,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  // Glassmorphic auth card
                  AnimatedBuilder(
                    animation: _shakeCtrl,
                    builder: (_, child) {
                      final offset = math.sin(_shakeCtrl.value * math.pi * 5) *
                          (1 - _shakeCtrl.value) *
                          9;
                      return Transform.translate(
                        offset: Offset(offset, 0),
                        child: child,
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: AppColors.obsidianRaised.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: _error != null
                              ? AppColors.ruby
                              : AppColors.gold.withValues(alpha: 0.28),
                        ),
                        boxShadow: AppShadows.lifted,
                      ),
                      child: AnimatedSwitcher(
                        duration: AppMotion.standard,
                        switchInCurve: AppMotion.glide,
                        transitionBuilder: (child, anim) => FadeTransition(
                          opacity: anim,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0.06, 0),
                              end: Offset.zero,
                            ).animate(anim),
                            child: child,
                          ),
                        ),
                        child: _isVerified
                            ? _buildVerifiedState()
                            : _otpSent
                                ? _buildOtpStep()
                                : _buildPhoneStep(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  // Trust assurances
                  Wrap(
                    alignment: WrapAlignment.spaceEvenly,
                    spacing: 14,
                    runSpacing: 8,
                    children: const [
                      _TrustChip(icon: Icons.verified_user_outlined, label: 'BIS 916'),
                      _TrustChip(icon: Icons.lock_outline_rounded, label: 'Insured Vault'),
                      _TrustChip(icon: Icons.auto_awesome_outlined, label: 'HUID Pure'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
    );
  }

  Widget _buildPhoneStep() {
    return Column(
      key: const ValueKey('phone_step'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'MOBILE NUMBER',
          style: AppText.overline(size: 10, color: AppColors.goldBright),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: AppColors.obsidianCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.obsidianBorder),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          child: Row(
            children: [
              Text('🇮🇳', style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
              Text(
                '+91',
                style: AppText.price(15, color: AppColors.goldBright),
              ),
              Container(
                width: 1,
                height: 22,
                margin: const EdgeInsets.symmetric(horizontal: 12),
                color: AppColors.obsidianBorder,
              ),
              Expanded(
                child: TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  style: AppText.price(
                    16,
                    color: AppColors.inkOnDark,
                    weight: FontWeight.w600,
                  ),
                  cursorColor: AppColors.goldBright,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    counterText: '',
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    hintText: 'Enter 10-digit number',
                    hintStyle: AppText.body(14, color: AppColors.inkOnDarkMuted),
                  ),
                  onSubmitted: (_) => _sendOtp(),
                ),
              ),
            ],
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 10),
          Text(
            _error!,
            style: AppText.body(12, color: const Color(0xFFFF8A8E)),
          ),
        ],
        const SizedBox(height: 18),
        GoldGradientButton(
          label: 'Send OTP',
          icon: Icons.sms_outlined,
          isLoading: _isSending,
          onTap: _sendOtp,
        ),
        const SizedBox(height: 14),
        Center(
          child: Text(
            'Demo mode: Instant verification with OTP ${AppBrand.demoOtp}',
            style: AppText.body(11.5, color: AppColors.inkOnDarkMuted),
          ),
        ),
      ],
    );
  }

  Widget _buildOtpStep() {
    final code = _otpCtrl.text;
    return Column(
      key: const ValueKey('otp_step'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                'ENTER 6-DIGIT OTP',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.overline(size: 10, color: AppColors.goldBright),
              ),
            ),
            const SizedBox(width: 8),
            PressableScale(
              onTap: () => setState(() {
                _otpSent = false;
                _error = null;
              }),
              child: Text(
                'Change Number',
                style: AppText.body(
                  12,
                  color: AppColors.goldBright,
                  weight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        GestureDetector(
          onTap: () => _otpFocus.requestFocus(),
          child: Stack(
            children: [
              // Hidden native TextField captures keyboard + autofill cleanly
              Opacity(
                opacity: 0,
                child: SizedBox(
                  height: 54,
                  child: TextField(
                    controller: _otpCtrl,
                    focusNode: _otpFocus,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (v) {
                      setState(() => _error = null);
                      if (v.length == 6) _verifyOtp();
                    },
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(6, (idx) {
                  final filled = idx < code.length;
                  final active = idx == code.length;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: idx == 0 || idx == 5 ? 0 : 2.5),
                      child: AnimatedContainer(
                        duration: AppMotion.fast,
                        height: 52,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: filled
                              ? AppColors.gold.withValues(alpha: 0.14)
                              : AppColors.obsidianCard,
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(
                            color: active || filled
                                ? AppColors.goldBright
                                : AppColors.obsidianBorder,
                            width: active ? 1.8 : 1.1,
                          ),
                        ),
                        child: AnimatedScale(
                          scale: filled ? 1.0 : 0.7,
                          duration: AppMotion.fast,
                          curve: AppMotion.spring,
                          child: Text(
                            filled ? code[idx] : '•',
                            style: AppText.price(
                              20,
                              color: filled
                                  ? AppColors.goldBright
                                  : AppColors.inkOnDarkMuted.withValues(alpha: 0.4),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 10),
          Text(
            _error!,
            style: AppText.body(12, color: const Color(0xFFFF8A8E)),
          ),
        ],
        const SizedBox(height: 14),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          runSpacing: 8,
          children: [
            PressableScale(
              onTap: _fillDemoOtp,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.emerald.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.emeraldBright.withValues(alpha: 0.45),
                  ),
                ),
                child: Text(
                  'Auto-fill ${AppBrand.demoOtp}',
                  style: AppText.body(
                    11.5,
                    color: AppColors.emeraldBright,
                    weight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            _resendSeconds > 0
                ? Text(
                    'Resend in 00:${_resendSeconds.toString().padLeft(2, '0')}',
                    style: AppText.body(
                      12,
                      color: AppColors.inkOnDarkMuted,
                      tabular: true,
                    ),
                  )
                : PressableScale(
                    onTap: _sendOtp,
                    child: Text(
                      'Resend OTP',
                      style: AppText.body(
                        12,
                        color: AppColors.goldBright,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ),
          ],
        ),
        const SizedBox(height: 18),
        GoldGradientButton(
          label: 'Verify & Enter Atelier',
          icon: Icons.verified_rounded,
          isLoading: _isVerifying,
          onTap: _verifyOtp,
        ),
      ],
    );
  }

  Widget _buildVerifiedState() {
    return Padding(
      key: const ValueKey('verified_step'),
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Column(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.2, end: 1.0),
            duration: const Duration(milliseconds: 520),
            curve: Curves.easeOutBack,
            builder: (_, scale, child) =>
                Transform.scale(scale: scale, child: child),
            child: Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.emeraldGradient,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x5523B584),
                    blurRadius: 24,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(
                Icons.check_rounded,
                size: 38,
                color: AppColors.goldBright,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Identity Verified',
            style: AppText.display(22, color: AppColors.inkOnDark),
          ),
          const SizedBox(height: 6),
          Text(
            '+100 Jewel Coins Welcome Bonus Ready',
            style: AppText.body(
              13,
              color: AppColors.goldBright,
              weight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _TrustChip extends StatelessWidget {
  const _TrustChip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: AppColors.gold),
        const SizedBox(width: 5),
        Text(
          label,
          style: AppText.body(
            11.5,
            color: AppColors.inkOnDarkMuted,
            weight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
