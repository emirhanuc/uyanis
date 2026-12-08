import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../game_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/avatar.dart';
import '../widgets/effects.dart';
import '../widgets/motion.dart';
import '../widgets/scenes.dart';
import '../widgets/system_widgets.dart';
import 'settings_screen.dart';

class StatusScreen extends StatelessWidget {
  final bool pushed;
  const StatusScreen({super.key, this.pushed = false});

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameState>();
    final p = g.player!;
    final info = levelInfo(p.totalXp);
    final rank = g.rank;
    final activeTitle = p.activeTitle == null ? null : titleById(p.activeTitle!);
    final nextRank = nextRankLevel(info.level);
    final owned = titleDefs.where((t) => p.titles.contains(t.id)).length;

    return SysScaffold(
      transparent: !pushed,
      title: 'DURUM',
      actions: [
        IconButton(
          icon: const Icon(Icons.settings_outlined),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 30),
        children: appearAll([
          SceneHeader(
            scene: Scene.gate,
            height: 290,
            tint: rank.index >= 5 ? Sys.gold : null,
            child: Stack(
              children: [
                Align(
                  alignment: const Alignment(0, 0.1),
                  child: WarriorAvatar(rank: rank, size: 200),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 12,
                  child: Column(
                    children: [
                      Text(p.name.toUpperCase(), style: Sys.display(Sys.text, 26)),
                      Text(activeTitle != null ? '「${activeTitle.name}」' : rank.hunterName,
                          style: TextStyle(color: activeTitle != null ? Sys.gold : rank.color, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SystemPanel(
            title: 'Görünüm evrimi',
            icon: Icons.auto_awesome,
            child: Column(
              children: [
                RankEvolution(current: rank),
                const SizedBox(height: 8),
                Text(
                  nextRank > 0
                      ? 'Bir sonraki form Seviye $nextRank\'de açılır. Ne olacağını görmek için savaşmaya devam et.'
                      : 'Son forma ulaştın. Hükümdar.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Sys.textDim, fontSize: 12),
                ),
              ],
            ),
          ),
          SystemPanel(
            title: 'Durum penceresi',
            icon: Icons.person,
            child: Column(
              children: [
                Row(
                  children: [
                    Column(
                      children: [
                        Text('${info.level}', style: Sys.header(Sys.text, 46).copyWith(letterSpacing: 0)),
                        const Text('SEVİYE', style: TextStyle(color: Sys.textDim, fontSize: 10, letterSpacing: 2)),
                      ],
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.name, style: const TextStyle(color: Sys.text, fontSize: 21, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 2),
                          Text(
                            activeTitle != null ? '「${activeTitle.name}」' : rank.hunterName,
                            style: TextStyle(color: activeTitle != null ? Sys.gold : rank.color, fontSize: 13),
                          ),
                          const SizedBox(height: 4),
                          Text('Döngü ${p.cycle}  ·  Gün ${g.programDay}',
                              style: const TextStyle(color: Sys.textDim, fontSize: 12)),
                        ],
                      ),
                    ),
                    PulseGlow(color: rank.color, child: RankBadge(rank, size: 50)),
                  ],
                ),
                const SizedBox(height: 14),
                SysBar(value: info.into / info.need, height: 10),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text('XP ${info.into} / ${info.need}',
                        style: TextStyle(color: Sys.accent, fontSize: 12, fontWeight: FontWeight.w700)),
                    const Spacer(),
                    Text('Toplam ${p.totalXp} XP', style: const TextStyle(color: Sys.textDim, fontSize: 12)),
                  ],
                ),
                if (nextRank > 0) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(Icons.lock_clock, size: 14, color: rankForLevel(nextRank).color),
                      const SizedBox(width: 6),
                      Text('Sonraki rütbe: ${rankForLevel(nextRank).code}  ·  Seviye $nextRank',
                          style: TextStyle(color: rankForLevel(nextRank).color, fontSize: 12, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (p.boostQuests > 0 || p.shields > 0 || p.skills.isNotEmpty)
            SystemPanel(
              title: 'Aktif etkiler',
              icon: Icons.auto_awesome,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (p.boostQuests > 0) Tag('XP İKSİRİ ×${p.boostQuests}', Sys.purple),
                  if (p.shields > 0) Tag('SERİ KALKANI ×${p.shields}', Sys.green),
                  if (g.xpMultiplier > 1) Tag('XP ×${g.xpMultiplier.toStringAsFixed(2)}', Sys.gold),
                  Tag('${p.skills.length} YETENEK', Sys.blue),
                ],
              ),
            ),
          SystemPanel(
            title: 'Statlar',
            icon: Icons.bar_chart,
            color: p.freePoints > 0 ? Sys.gold : null,
            trailing: p.freePoints > 0
                ? Text('PUAN: ${p.freePoints}',
                    style: TextStyle(color: Sys.gold, fontWeight: FontWeight.w900, shadows: Sys.glow(Sys.gold, 6)))
                : null,
            child: Column(
              children: [
                for (final s in Stat.values)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      children: [
                        Icon(s.icon, color: s.color, size: 20),
                        const SizedBox(width: 10),
                        SizedBox(
                          width: 40,
                          child: Text(s.code, style: TextStyle(color: s.color, fontWeight: FontWeight.w900, letterSpacing: 1)),
                        ),
                        Expanded(child: Text(s.label, style: const TextStyle(color: Sys.textDim))),
                        TweenAnimationBuilder<double>(
                          tween: Tween(end: (p.stats[s] ?? 0).toDouble()),
                          duration: const Duration(milliseconds: 600),
                          builder: (_, v, __) => Text('${v.round()}',
                              style: const TextStyle(color: Sys.text, fontSize: 18, fontWeight: FontWeight.w800)),
                        ),
                        if (p.freePoints > 0) ...[
                          const SizedBox(width: 8),
                          PulseGlow(
                            color: Sys.gold,
                            child: InkWell(
                              onTap: () {
                                haptic();
                                g.allocatePoint(s);
                              },
                              child: Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  border: Border.all(color: Sys.gold),
                                  borderRadius: BorderRadius.circular(3),
                                ),
                                child: const Icon(Icons.add, size: 16, color: Sys.gold),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
          SystemPanel(title: 'Güç dağılımı', icon: Icons.hexagon_outlined, child: StatRadar(p.stats)),
          SystemPanel(
            title: 'Kayıtlar',
            icon: Icons.insights,
            child: GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 1.35,
              children: [
                _num('${p.questsDone}', 'Görev'),
                _num('${g.bestStreakLive}', 'En iyi seri'),
                _num('${g.liveStreak}', 'Şu anki seri'),
                _num((p.focusMinutes / 60).toStringAsFixed(1), 'Odak (saat)'),
                _num('${p.bossesDefeated}', 'Boss'),
                _num('${p.goalsDone}', 'Ana hedef'),
                _num('${p.chestsOpened}', 'Sandık'),
                _num('${p.challengesDone}', 'Meydan okuma'),
                _num('${p.journalCount}', 'Günlük'),
              ],
            ),
          ),
          SystemPanel(
            title: 'Unvanlar',
            icon: Icons.military_tech,
            trailing: Text('$owned/${titleDefs.length}',
                style: TextStyle(color: Sys.accent, fontSize: 12, fontWeight: FontWeight.w900)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Kazandığın bir unvana dokun, kuşan. Bazıları gizli...',
                    style: TextStyle(color: Sys.textDim, fontSize: 12)),
                const SizedBox(height: 10),
                Wrap(spacing: 8, runSpacing: 8, children: [for (final t in titleDefs) _titleChip(g, t)]),
              ],
            ),
          ),
        ]),
      ),
    );
  }

  Widget _num(String v, String label) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(v, style: Sys.header(Sys.text, 20).copyWith(letterSpacing: 0)),
          const SizedBox(height: 3),
          Text(label, textAlign: TextAlign.center, style: const TextStyle(color: Sys.textDim, fontSize: 11)),
        ],
      );

  Widget _titleChip(GameState g, TitleDef t) {
    final p = g.player!;
    final owned = p.titles.contains(t.id);
    final active = p.activeTitle == t.id;
    final c = active ? Sys.gold : (owned ? Sys.accent : Sys.textDim);
    final label = owned ? t.name : (t.hidden ? '??? · Gizli unvan' : '${t.name} · ${t.desc}');
    return InkWell(
      onTap: owned
          ? () {
              haptic();
              g.setActiveTitle(active ? null : t.id);
            }
          : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: c.withAlpha(owned ? 30 : 8),
          borderRadius: BorderRadius.circular(3),
          border: Border.all(color: c.withAlpha(owned ? 200 : 60)),
          boxShadow: active ? [BoxShadow(color: Sys.gold.withAlpha(90), blurRadius: 10)] : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(owned ? Icons.military_tech : (t.hidden ? Icons.help_outline : Icons.lock_outline), size: 14, color: c),
            const SizedBox(width: 5),
            Flexible(child: Text(label, style: TextStyle(color: c, fontSize: 12, fontWeight: FontWeight.w700))),
          ],
        ),
      ),
    );
  }
}
