import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'core/theme/app_theme.dart';
import 'data/app_store.dart';
import 'features/auth/otp_login_screen.dart';
import 'features/shell/main_shell.dart';
import 'features/splash/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const AureliaJewelsApp());
}

class AureliaJewelsApp extends StatefulWidget {
  const AureliaJewelsApp({super.key});

  @override
  State<AureliaJewelsApp> createState() => _AureliaJewelsAppState();
}

enum _AppStage { splash, auth, home }

class _AureliaJewelsAppState extends State<AureliaJewelsApp> {
  final AppStore _store = AppStore();
  _AppStage _stage = _AppStage.splash;

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      store: _store,
      child: MaterialApp(
        title: AppBrand.fullName,
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: AnimatedSwitcher(
          duration: AppMotion.slow,
          switchInCurve: AppMotion.glide,
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: child,
          ),
          child: switch (_stage) {
            _AppStage.splash => SplashScreen(
                key: const ValueKey('splash'),
                onComplete: () => setState(() => _stage = _AppStage.auth),
              ),
            _AppStage.auth => OtpLoginScreen(
                key: const ValueKey('auth'),
                onAuthenticated: () => setState(() => _stage = _AppStage.home),
              ),
            _AppStage.home => MainShell(
                key: const ValueKey('home'),
                onLogout: () => setState(() => _stage = _AppStage.auth),
              ),
          },
        ),
      ),
    );
  }
}
