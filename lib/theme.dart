import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'widgets/motion.dart';

/// Açılabilir renk temaları.
class ThemeDef {
  final String id;
  final String name;
  final Color accent;
  final Color glowBg; // arka plan üst ışığı
  final String unlockHint;
  const ThemeDef(this.id, this.name, this.accent, this.glowBg, this.unlockHint);
}

const themeDefs = [
  ThemeDef('system', 'Sistem Mavisi', Color(0xFF3BC9FF), Color(0xFF0C2340), 'Başlangıç'),
  ThemeDef('shadow', 'Gölge Moru', Color(0xFFA77BFF), Color(0xFF1E1240), 'Seviye 10'),
  ThemeDef('crimson', 'Kızıl Ay', Color(0xFFFF4D6A), Color(0xFF3A0C18), 'İlk boss zaferi'),
  ThemeDef('emerald', 'Zümrüt Ruh', Color(0xFF3DF2A6), Color(0xFF0A3024), '21 günlük seri'),
  ThemeDef('sakura', 'Sakura', Color(0xFFFF8AC8), Color(0xFF3A1230), 'İlk ana hedefi bitir'),
  ThemeDef('frost', 'Buz Kalbi', Color(0xFFB8F1FF), Color(0xFF14303D), 'Epik sandıkta gizli'),
  ThemeDef('inferno', 'Cehennem Ateşi', Color(0xFFFF8A2B), Color(0xFF3D1A06), 'Efsanevi sandıkta gizli'),
  ThemeDef('gold', 'Altın Hükümdar', Color(0xFFFFD54D), Color(0xFF3A2E08), 'Seviye 50'),
  ThemeDef('void', 'Boşluk', Color(0xFFE6E6FF), Color(0xFF151526), 'Tüm Kayıp Kayıtları oku'),
];

ThemeDef themeById(String id) {
  for (final t in themeDefs) {
    if (t.id == id) return t;
  }
  return themeDefs.first;
}

/// "Sistem" estetiği. [accent] seçili temaya göre değişir.
class Sys {
  static ThemeDef current = themeDefs.first;
  static Color get accent => current.accent;
  static Color get glowBg => current.glowBg;

  static const bg = Color(0xFF04060C);
  static const panel = Color(0xFF0A1322);
  static const panelLight = Color(0xFF111D33);
  static const text = Color(0xFFE6F4FF);
  static const textDim = Color(0xFF7D93AD);
  static const red = Color(0xFFFF3B5C);
  static const gold = Color(0xFFFFD54D);
  static const green = Color(0xFF4CE0A0);
  static const purple = Color(0xFFB47CFF);
  static const blue = Color(0xFF4FA8FF);

  static List<Shadow> glow(Color c, [double r = 12]) => [
        Shadow(color: c.withAlpha(200), blurRadius: r),
        Shadow(color: c.withAlpha(110), blurRadius: r * 2),
      ];

  static TextStyle header([Color? c, double size = 15]) {
    final col = c ?? accent;
    return GoogleFonts.rajdhani(
      color: col,
      fontSize: size * 1.1,
      fontWeight: FontWeight.w700,
      letterSpacing: 2.6,
      shadows: glow(col, 8),
    );
  }

  /// Büyük, sinematik başlık yazısı
  static TextStyle display([Color? c, double size = 28]) {
    final col = c ?? text;
    return GoogleFonts.rajdhani(
      color: col,
      fontSize: size,
      fontWeight: FontWeight.w700,
      height: 1.05,
      letterSpacing: 1.5,
      shadows: glow(c ?? accent, 10),
    );
  }

  static ThemeData theme() {
    final a = accent;
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      textTheme: GoogleFonts.exo2TextTheme(base.textTheme),
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: SysPageTransitionsBuilder(),
        TargetPlatform.iOS: SysPageTransitionsBuilder(),
        TargetPlatform.macOS: SysPageTransitionsBuilder(),
        TargetPlatform.windows: SysPageTransitionsBuilder(),
        TargetPlatform.linux: SysPageTransitionsBuilder(),
        TargetPlatform.fuchsia: SysPageTransitionsBuilder(),
      }),
      scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme.dark(primary: a, secondary: a, surface: panel, error: red),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: header(a, 16),
        iconTheme: IconThemeData(color: a),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xF2060A14),
        indicatorColor: a.withAlpha(40),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => TextStyle(
            fontSize: 11,
            letterSpacing: 1,
            fontWeight: FontWeight.w700,
            color: s.contains(WidgetState.selected) ? a : textDim,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(color: s.contains(WidgetState.selected) ? a : textDim),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: panelLight,
        labelStyle: const TextStyle(color: textDim),
        hintStyle: const TextStyle(color: textDim),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: BorderSide(color: a.withAlpha(70)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: BorderSide(color: a, width: 1.5),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: panelLight,
        contentTextStyle: TextStyle(color: a, fontWeight: FontWeight.w600, letterSpacing: 0.5),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
          side: BorderSide(color: a.withAlpha(120)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: panelLight,
        labelStyle: const TextStyle(color: text, fontWeight: FontWeight.w600),
        side: BorderSide(color: a.withAlpha(60)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? a : textDim),
        trackColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? a.withAlpha(90) : panelLight),
      ),
    );
  }
}
