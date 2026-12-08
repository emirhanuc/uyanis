import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../content.dart';
import '../game_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/effects.dart';
import '../widgets/scenes.dart';
import '../widgets/system_widgets.dart';
import 'challenges_screen.dart';
import 'goals_screen.dart';
import 'status_screen.dart';
import 'tools_screen.dart';
import 'chests_screen.dart';
import 'library_screen.dart';
import 'lore_screen.dart';
import 'quests_screen.dart';
import 'record_screen.dart';
import 'settings_screen.dart';
import 'skills_screen.dart';
import 'themes_screen.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameState>();
    final p = g.player!;
    final lvl = g.level;

    // Bir sonraki kilitler: merak uyandıran "yakında" listesi
    final teasers = <(IconData, String, int)>[];
    for (final c in loreChapters) {
      if (c.level > lvl) {
        teasers.add((Icons.auto_stories, '${c.title.split('·').first.trim()} · ???', c.level));
        break;
      }
    }
    for (final s in skillDefs) {
      if (s.level > lvl) {
        teasers.add((Icons.account_tree_outlined, 'Yetenek: ${s.name}', s.level));
        break;
      }
    }
    final nr = nextRankLevel(lvl);
    if (nr > 0) teasers.add((Icons.military_tech, 'Rütbe ${rankForLevel(nr).code}', nr));
    for (final t in themeDefs) {
      if (!p.themes.contains(t.id) && t.unlockHint.startsWith('Seviye')) {
        teasers.add((Icons.palette_outlined, 'Tema: ${t.name}', int.tryParse(t.unlockHint.split(' ').last) ?? 0));
        break;
      }
    }
    teasers.sort((a, b) => a.$3.compareTo(b.$3));

    final tiles = [
      _Tile('Durum', Icons.person, Sys.accent, p.freePoints, 'Statlar · unvanlar', const StatusScreen(pushed: true)),
      _Tile('Araçlar', Icons.handyman_outlined, Sys.green, g.todayLog.checkedIn ? 0 : 1, 'Nefes · antrenman · kontrol',
          const ToolsScreen()),
      _Tile('Ana hedefler', Icons.flag, Sys.gold, 0, '${g.goals.where((x) => x.status == 'active').length} aktif',
          const GoalsScreen(pushed: true)),
      _Tile('Sandıklar', Icons.inventory_2, Sys.gold, g.chests.length, '${g.chests.length} kapalı', const ChestsScreen()),
      _Tile('Yetenek ağacı', Icons.account_tree_outlined, Sys.blue, g.availableSkills,
          '${p.skillPoints} puan', const SkillsScreen()),
      _Tile('Kayıp kayıtlar', Icons.auto_stories, Sys.purple, g.unreadLore,
          '${g.unlockedLore.length}/${loreChapters.length} açık', const LoreScreen()),
      _Tile('Meydan okuma', Icons.bolt, Sys.red, g.readyChallenges, 'Günlük + haftalık', const ChallengesScreen()),
      _Tile('Kütüphane', Icons.local_library_outlined, Sys.green, 0, '${questLibrary.length} hazır görev',
          const LibraryScreen()),
      _Tile('Görev listesi', Icons.tune, Sys.accent, 0, '${g.activeQuests.length} görev', const QuestsScreen()),
      _Tile('Temalar', Icons.palette_outlined, const Color(0xFFFF8AC8), 0,
          '${p.themes.length}/${themeDefs.length} açık', const ThemesScreen()),
      _Tile('Kayıt', Icons.calendar_view_month, Sys.accent, 0, '66 gün + istatistik', const RecordScreen()),
      _Tile('Ayarlar', Icons.settings_outlined, Sys.textDim, 0, 'Yedek · zor mod', const SettingsScreen()),
    ];

    return SysScaffold(
      transparent: true,
      title: 'SİSTEM MENÜSÜ',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 30),
        children: [
          SceneHeader(
            scene: Scene.gate,
            height: 130,
            child: Align(
              alignment: const Alignment(-0.9, 0.85),
              child: Text('SİSTEM', style: Sys.display(Sys.text, 30)),
            ),
          ),
          if (teasers.isNotEmpty)
            SystemPanel(
              title: 'Yaklaşan kilitler',
              icon: Icons.lock_clock,
              child: Column(
                children: [
                  for (final t in teasers.take(4))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        children: [
                          Icon(t.$1, size: 18, color: Sys.accent),
                          const SizedBox(width: 10),
                          Expanded(child: Text(t.$2, style: const TextStyle(color: Sys.text, fontWeight: FontWeight.w600))),
                          Text('Sv. ${t.$3}', style: TextStyle(color: Sys.accent, fontWeight: FontWeight.w900, fontSize: 12)),
                          const SizedBox(width: 6),
                          Text('(${t.$3 - lvl} kaldı)', style: const TextStyle(color: Sys.textDim, fontSize: 11)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 4),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.88,
            children: [for (final t in tiles) _TileView(t)],
          ),
        ],
      ),
    );
  }
}

class _Tile {
  final String name;
  final IconData icon;
  final Color color;
  final int badge;
  final String sub;
  final Widget page;
  _Tile(this.name, this.icon, this.color, this.badge, this.sub, this.page);
}

class _TileView extends StatelessWidget {
  final _Tile t;
  const _TileView(this.t);

  @override
  Widget build(BuildContext context) {
    final card = Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(4),
        onTap: () {
          haptic();
          Navigator.push(context, MaterialPageRoute(builder: (_) => t.page));
        },
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: t.color.withAlpha(t.badge > 0 ? 220 : 110)),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [t.color.withAlpha(40), Sys.panel.withAlpha(235)],
            ),
          ),
          child: Stack(
            children: [
              Positioned(right: 0, top: 0, child: CountBadge(t.badge)),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(t.icon, color: t.color, size: 32, shadows: Sys.glow(t.color, 10)),
                    const SizedBox(height: 8),
                    Text(t.name.toUpperCase(),
                        textAlign: TextAlign.center,
                        style: TextStyle(color: t.color, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1)),
                    const SizedBox(height: 3),
                    Text(t.sub,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        style: const TextStyle(color: Sys.textDim, fontSize: 10)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return t.badge > 0 ? PulseGlow(color: t.color, child: card) : card;
  }
}
