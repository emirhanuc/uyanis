import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../game_state.dart';
import '../theme.dart';
import '../widgets/effects.dart';
import '../widgets/system_widgets.dart';

class ThemesScreen extends StatelessWidget {
  const ThemesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameState>();
    final p = g.player!;
    return SysScaffold(
      title: 'TEMALAR',
      body: GridView.count(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 30),
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.95,
        children: [
          for (final t in themeDefs)
            Builder(builder: (_) {
              final owned = p.themes.contains(t.id);
              final active = p.theme == t.id;
              final tile = InkWell(
                onTap: owned
                    ? () {
                        haptic(true);
                        g.setTheme(t.id);
                      }
                    : null,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: owned ? t.accent : Sys.textDim.withAlpha(80), width: active ? 2 : 1),
                    gradient: RadialGradient(
                      center: const Alignment(0, -1),
                      radius: 1.4,
                      colors: owned ? [t.glowBg, Sys.bg] : [Sys.panel, Sys.bg],
                    ),
                    boxShadow: active ? [BoxShadow(color: t.accent.withAlpha(120), blurRadius: 18)] : null,
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: owned ? t.accent : Sys.panelLight,
                          boxShadow: owned ? [BoxShadow(color: t.accent.withAlpha(160), blurRadius: 18)] : null,
                        ),
                        child: owned
                            ? (active ? const Icon(Icons.check, color: Colors.black) : null)
                            : const Icon(Icons.lock_outline, color: Sys.textDim),
                      ),
                      const SizedBox(height: 12),
                      Text(owned ? t.name : '???',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: owned ? t.accent : Sys.textDim,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1,
                              shadows: owned ? Sys.glow(t.accent, 6) : null)),
                      const SizedBox(height: 4),
                      Text(active ? 'AKTİF' : (owned ? 'Dokun ve kuşan' : t.unlockHint),
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Sys.textDim, fontSize: 11)),
                    ],
                  ),
                ),
              );
              return tile;
            }),
        ],
      ),
    );
  }
}
