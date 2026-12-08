import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'game_state.dart';
import 'screens/home_shell.dart';
import 'screens/onboarding_screen.dart';
import 'theme.dart';
import 'widgets/system_widgets.dart';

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

class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    final s = context.watch<GameState>();
    if (!s.loaded) {
      return Scaffold(
        body: Stack(
          children: [
            const Positioned.fill(child: SysBackground()),
            Center(child: Text('SİSTEM UYANIYOR...', style: Sys.header())),
          ],
        ),
      );
    }
    if (s.player == null) return const OnboardingScreen();
    return const HomeShell();
  }
}
