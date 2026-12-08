import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'game_state.dart';
import 'screens/home_shell.dart';
import 'screens/onboarding_screen.dart';
import 'theme.dart';
import 'widgets/effects.dart';
import 'widgets/scenes.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
  final state = GameState();
  state.load();
  runApp(ChangeNotifierProvider.value(value: state, child: const UyanisApp()));
}

class UyanisApp extends StatelessWidget {
  const UyanisApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Tema değişince tüm uygulama yeni renge geçer
    context.select<GameState, String>((g) => g.player?.theme ?? 'system');
    return MaterialApp(
      title: 'Uyanış',
      debugShowCheckedModeBanner: false,
      theme: Sys.theme(),
      locale: const Locale('tr', 'TR'),
      supportedLocales: const [Locale('tr', 'TR'), Locale('en', 'US')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const _Root(),
    );
  }
}

class _Root extends StatefulWidget {
  const _Root();

  @override
  State<_Root> createState() => _RootState();
}

class _RootState extends State<_Root> {
  bool _splash = true;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<GameState>();
    Widget child;
    if (!s.loaded || _splash) {
      child = _Splash(
        key: const ValueKey('splash'),
        onDone: () {
          if (mounted) setState(() => _splash = false);
        },
      );
    } else if (s.player == null) {
      child = const OnboardingScreen(key: ValueKey('onboarding'));
    } else {
      child = const HomeShell(key: ValueKey('home'));
    }
    return AnimatedSwitcher(duration: const Duration(milliseconds: 700), child: child);
  }
}

/// Sinematik açılış: kapı açılır, logo belirir.
class _Splash extends StatefulWidget {
  final VoidCallback onDone;
  const _Splash({super.key, required this.onDone});

  @override
  State<_Splash> createState() => _SplashState();
}

class _SplashState extends State<_Splash> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2300));

  @override
  void initState() {
    super.initState();
    _c.forward().whenComplete(() {
      haptic(true);
      widget.onDone();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const word = 'UYANIŞ';
    return Scaffold(
      backgroundColor: Sys.bg,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const SceneView(Scene.gate),
          AnimatedBuilder(
            animation: _c,
            builder: (_, __) {
              final v = _c.value;
              final shown = (word.length * ((v - 0.15) / 0.5)).clamp(0, word.length).toInt();
              final sub = ((v - 0.6) / 0.3).clamp(0.0, 1.0).toDouble();
              return Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    word.substring(0, shown),
                    style: Sys.display(Colors.white, 56).copyWith(letterSpacing: 14),
                  ),
                  const SizedBox(height: 8),
                  Opacity(
                    opacity: sub,
                    child: Text('[SİSTEM] OYUNCU ALGILANDI', style: Sys.header(null, 13)),
                  ),
                  const SizedBox(height: 90),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
