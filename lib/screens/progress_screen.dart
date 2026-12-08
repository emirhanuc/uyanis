import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../game_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/charts.dart';
import '../widgets/avatar.dart';
import '../widgets/effects.dart';
import '../widgets/motion.dart';
import '../widgets/system_widgets.dart';
import 'life_screen.dart';
import 'profile_flow.dart';
import 'record_screen.dart';
import 'status_screen.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  int _mode = 1; // 0 gün 1, 1 bugün, 2 hedef

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameState>();
    final p = g.player!;
    final h = g.areaHistory();
    final now = g.currentScores(h);
    final base = g.baselineScores;
    final target = g.projectedScores;
    final delta = g.weeklyDelta(h);
    final start = parseKey(p.programStart);
    final end = addDays(start, GameState.programLength - 1);
    final day = g.programDay;
    final remaining = (GameState.programLength - day).clamp(0, GameState.programLength).toInt();
    final statsTarget = g.projectStats(g.activeQuests, p.stats, remaining);
    final shownStats = switch (_mode) { 0 => p.startStats, 1 => p.stats, _ => statsTarget };
    final tw = g.weekStats(today());
    final lw = g.weekStats(addDays(today(), -7));
    final insights = g.insights();

    final layers = switch (_mode) {
      0 => [RadarLayer(base, LayerStyle.solid, Sys.textDim, fill: true)],
      1 => [
          RadarLayer(base, LayerStyle.dashed, Sys.textDim),
          RadarLayer(target, LayerStyle.dotted, Sys.accent.withAlpha(150)),
          RadarLayer(now, LayerStyle.solid, Sys.accent, fill: true),
        ],
      _ => [
          RadarLayer(base, LayerStyle.dashed, Sys.textDim),
          RadarLayer(target, LayerStyle.solid, Sys.gold, fill: true),
        ],
    };

    return SysScaffold(
      transparent: true,
      title: 'GELİŞİM',
      actions: [
        IconButton(
          tooltip: 'Durum penceresi',
          icon: const Icon(Icons.person_outline),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StatusScreen(pushed: true))),
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 30),
        children: appearAll([
          if (g.profile == null)
            PulseGlow(
              color: Sys.accent,
              child: SystemPanel(
                title: 'Sistem seni tanımıyor',
                icon: Icons.psychology_alt,
                child: Column(
                  children: [
                    const Text(
                        'Gelişim haritanın doğru çalışması için birkaç soru cevapla. Sistem sana özel program ve 66. gün tahmini çıkaracak.',
                        style: TextStyle(color: Sys.text, height: 1.4)),
                    const SizedBox(height: 12),
                    SysButton('Tanışalım',
                        icon: Icons.chat_bubble_outline,
                        onTap: () =>
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileFlow(existing: true)))),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 6),
          Row(
            children: [
              WarriorAvatar(rank: g.rank, size: 78),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${p.name}\'ın', style: const TextStyle(color: Sys.textDim, fontSize: 14)),
                    Text('66 GÜNLÜK GELİŞİMİ', style: Sys.display(Sys.text, 26)),
                    Text('Seviye ${g.level} · ${g.rank.hunterName}',
                        style: TextStyle(color: g.rank.color, fontSize: 12, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Kesikli: 1. gün. Dolu: bugün. Noktalı: 66. gün hedefin.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Sys.textDim, fontSize: 13),
          ),
          AreaRadar(
            layers: layers,
            onTapArea: (a) => Navigator.push(context, MaterialPageRoute(builder: (_) => AreaScreen(a))),
          ),
          SegmentToggle(
            items: const ['Gün 1', 'Bugün', 'Gün 66'],
            index: _mode,
            onChanged: (i) {
              haptic();
              setState(() => _mode = i);
            },
          ),
          const SizedBox(height: 18),
          Text(
            _mode == 0 ? 'BAŞLANGIÇ İSTATİSTİKLERİ' : (_mode == 1 ? 'ŞU ANKİ İSTATİSTİKLER' : '66. GÜN TAHMİNİ'),
            style: const TextStyle(color: Sys.textDim, letterSpacing: 2, fontWeight: FontWeight.w800, fontSize: 12),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final s in Stat.values)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: StatCard(
                      label: s.code,
                      value: shownStats[s] ?? 0,
                      color: _mode == 0 ? Sys.text : s.color,
                      delta: _mode == 0 ? null : (shownStats[s] ?? 0) - (p.startStats[s] ?? 0),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 22),
          Text(day <= GameState.programLength ? 'Yolculuğun' : 'Program tamamlandı',
              style: const TextStyle(color: Sys.text, fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(
            day <= GameState.programLength ? 'Gün $day / ${GameState.programLength} · $remaining gün kaldı' : 'Yeni döngü için Kayıt ekranına git.',
            style: const TextStyle(color: Sys.textDim, fontSize: 13),
          ),
          const SizedBox(height: 10),
          DateJourney(start: start, end: end),
          const SizedBox(height: 10),
          SysBar(value: day / GameState.programLength, height: 7),
          const SizedBox(height: 16),
          SystemPanel(
            title: 'Alan puanları',
            icon: Icons.radar,
            child: Column(
              children: [
                for (final a in Area.values)
                  InkWell(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AreaScreen(a))),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Icon(a.icon, color: a.color, size: 18),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 78,
                            child: Text(a.label, style: const TextStyle(color: Sys.text, fontWeight: FontWeight.w700)),
                          ),
                          Expanded(
                            child: Stack(
                              alignment: Alignment.centerLeft,
                              children: [
                                SysBar(value: now[a]! / 100, color: a.color, height: 8),
                                Align(
                                  alignment: Alignment((target[a]! / 50) - 1, 0),
                                  child: Container(width: 2, height: 14, color: Sys.gold),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 30,
                            child: Text('${now[a]}',
                                textAlign: TextAlign.right,
                                style: const TextStyle(color: Sys.text, fontWeight: FontWeight.w900)),
                          ),
                          SizedBox(
                            width: 34,
                            child: Text(delta[a]! == 0 ? '' : (delta[a]! > 0 ? '▲${delta[a]}' : '▼${-delta[a]!}'),
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                    color: delta[a]! > 0 ? Sys.green : Sys.red, fontSize: 11, fontWeight: FontWeight.w900)),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 4),
                const Text('Altın çizgi: 66. gün hedefi', style: TextStyle(color: Sys.textDim, fontSize: 11)),
              ],
            ),
          ),
          SystemPanel(
            title: 'Haftalık rapor',
            icon: Icons.assessment_outlined,
            child: Column(
              children: [
                _cmp('XP', tw.xp, lw.xp),
                _cmp('Görev', tw.quests, lw.quests),
                _cmp('Temiz gün', tw.clean, lw.clean),
                _cmp('Odak (dk)', tw.focus, lw.focus),
                const SizedBox(height: 4),
                const Text('Bu hafta  ·  geçen hafta', style: TextStyle(color: Sys.textDim, fontSize: 11)),
              ],
            ),
          ),
          if (g.advices.isNotEmpty)
            PulseGlow(
              color: Sys.gold,
              child: SystemPanel(
                title: 'Sistem önerileri',
                icon: Icons.tips_and_updates_outlined,
                color: Sys.gold,
                child: Column(children: [for (final a in g.advices) _AdviceRow(a)]),
              ),
            ),
          SystemPanel(
            title: 'Sistem içgörüleri',
            icon: Icons.insights,
            child: Column(
              children: [
                for (final i in insights)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(i.$1, color: Sys.accent, size: 19),
                        const SizedBox(width: 10),
                        Expanded(child: Text(i.$2, style: const TextStyle(color: Sys.text, height: 1.4))),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: SysButton('Kayıt',
                    compact: true,
                    icon: Icons.calendar_view_month,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RecordScreen()))),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SysButton('Profilim',
                    compact: true,
                    icon: Icons.psychology_alt,
                    onTap: () =>
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileFlow(existing: true)))),
              ),
            ],
          ),
        ]),
      ),
    );
  }

  Widget _cmp(String label, int now, int last) {
    final diff = now - last;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(color: Sys.textDim))),
          Text('$now', style: const TextStyle(color: Sys.text, fontWeight: FontWeight.w900, fontSize: 16)),
          const SizedBox(width: 6),
          Text('· $last', style: const TextStyle(color: Sys.textDim, fontSize: 12)),
          const SizedBox(width: 10),
          SizedBox(
            width: 46,
            child: Text(
              diff == 0 ? '=' : (diff > 0 ? '▲$diff' : '▼${-diff}'),
              textAlign: TextAlign.right,
              style: TextStyle(
                  color: diff > 0 ? Sys.green : (diff < 0 ? Sys.red : Sys.textDim), fontWeight: FontWeight.w900, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdviceRow extends StatelessWidget {
  final Advice a;
  const _AdviceRow(this.a);

  @override
  Widget build(BuildContext context) {
    final g = context.read<GameState>();
    final icon = switch (a.kind) {
      'promote' => Icons.trending_up,
      'relax' => Icons.self_improvement,
      'shrink' => Icons.compress,
      'add' => Icons.add_task,
      _ => Icons.emoji_events,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: Sys.gold, size: 20),
              const SizedBox(width: 10),
              Expanded(child: Text(a.text, style: const TextStyle(color: Sys.text, height: 1.4))),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => g.dismissAdvice(a),
                child: Text(a.kind == 'praise' ? 'Tamam' : 'Geç', style: const TextStyle(color: Sys.textDim)),
              ),
              if (a.kind != 'praise')
                SysButton('Uygula', compact: true, color: Sys.gold, onTap: () {
                  g.applyAdvice(a);
                  sysToast(context, '[SİSTEM] Program güncellendi.');
                }),
            ],
          ),
        ],
      ),
    );
  }
}
