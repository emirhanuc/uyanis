import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../game_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/system_widgets.dart';

class RecordScreen extends StatelessWidget {
  const RecordScreen({super.key});

  Color _statusColor(String? st) => switch (st) {
        'cleared' => Sys.green,
        'failed' => Sys.red,
        'shielded' => Sys.purple,
        _ => Sys.textDim,
      };

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameState>();
    final p = g.player!;
    final start = parseKey(p.programStart);
    final t = today();
    const n = GameState.programLength;

    var cleared = 0;
    var failed = 0;
    for (var i = 0; i < n; i++) {
      final st = g.logs[dateKey(addDays(start, i))]?.status;
      if (st == 'cleared') cleared++;
      if (st == 'failed') failed++;
    }
    final judged = cleared + failed;
    final rate = judged == 0 ? 0 : (cleared * 100 / judged).round();

    final last7 = [for (var i = 6; i >= 0; i--) addDays(t, -i)];
    final xp7 = [for (final d in last7) g.logs[dateKey(d)]?.xp ?? 0];
    final labels7 = [for (final d in last7) weekdayShort[d.weekday - 1]];

    // son 30 günde stat başına görev sayısı
    final statCounts = {for (final s in Stat.values) s: 0};
    for (var i = 0; i < 30; i++) {
      final log = g.logs[dateKey(addDays(t, -i))];
      if (log == null) continue;
      for (final s in Stat.values) {
        statCounts[s] = statCounts[s]! + log.counter(s.name);
      }
    }
    final maxStat = statCounts.values.fold<int>(1, (a, b) => a > b ? a : b);

    final recent = [for (var i = 0; i < 14; i++) addDays(t, -i)]
        .where((d) => !d.isBefore(start) || g.logs.containsKey(dateKey(d)))
        .toList();

    return SysScaffold(
      title: 'KAYIT',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 30),
        children: [
          SystemPanel(
            title: '66 günlük uyanış · Döngü ${p.cycle}',
            icon: Icons.calendar_view_month,
            child: Column(
              children: [
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: n,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 11,
                    mainAxisSpacing: 4,
                    crossAxisSpacing: 4,
                  ),
                  itemBuilder: (_, i) {
                    final k = dateKey(addDays(start, i));
                    final st = g.logs[k]?.status;
                    final isToday = k == g.todayKey;
                    final c = isToday ? (g.todayCleared ? Sys.green : Sys.accent) : _statusColor(st);
                    final filled = (st != null && st != 'open') || (isToday && g.todayCleared);
                    return Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: filled ? c.withAlpha(110) : Colors.transparent,
                        borderRadius: BorderRadius.circular(2),
                        border: Border.all(color: c.withAlpha(isToday ? 255 : 90), width: isToday ? 1.6 : 0.8),
                        boxShadow: isToday || st == 'cleared' ? [BoxShadow(color: c.withAlpha(110), blurRadius: 6)] : null,
                      ),
                      child: Text('${i + 1}',
                          style: TextStyle(
                              color: filled || isToday ? Sys.text : Sys.textDim.withAlpha(140),
                              fontSize: 9,
                              fontWeight: FontWeight.w700)),
                    );
                  },
                ),
                const SizedBox(height: 10),
                const Wrap(
                  spacing: 12,
                  children: [
                    _Legend('Temiz', Sys.green),
                    _Legend('Başarısız', Sys.red),
                    _Legend('Kalkan', Sys.purple),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _stat('$cleared', 'Temiz gün', Sys.green),
                    _stat('$failed', 'Başarısız', Sys.red),
                    _stat('%$rate', 'Oran', Sys.accent),
                    _stat('${g.bestStreakLive}', 'En iyi seri', Sys.gold),
                  ],
                ),
                if (g.programDay > n) ...[
                  const SizedBox(height: 16),
                  SysButton('Yeni döngü başlat', icon: Icons.replay, onTap: g.restartProgram),
                ],
              ],
            ),
          ),
          SystemPanel(
            title: 'Son 7 gün XP',
            icon: Icons.show_chart,
            child: MiniBars(values: xp7, labels: labels7),
          ),
          SystemPanel(
            title: 'Son 30 gün · stat dağılımı',
            icon: Icons.donut_small_outlined,
            child: Column(
              children: [
                for (final s in Stat.values)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      children: [
                        SizedBox(
                            width: 40,
                            child: Text(s.code, style: TextStyle(color: s.color, fontWeight: FontWeight.w900, fontSize: 12))),
                        Expanded(child: SysBar(value: statCounts[s]! / maxStat, color: s.color, height: 7)),
                        const SizedBox(width: 10),
                        SizedBox(
                            width: 30,
                            child: Text('${statCounts[s]}',
                                textAlign: TextAlign.right, style: const TextStyle(color: Sys.text, fontSize: 12))),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          SystemPanel(
            title: 'Son günler',
            icon: Icons.history,
            child: Column(children: [for (final d in recent) _dayRow(g, d)]),
          ),
        ],
      ),
    );
  }

  Widget _stat(String v, String label, Color c) => Column(
        children: [
          Text(v, style: Sys.header(c, 20).copyWith(letterSpacing: 0)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(color: Sys.textDim, fontSize: 11)),
        ],
      );

  Widget _dayRow(GameState g, DateTime d) {
    final k = dateKey(d);
    final log = g.logs[k];
    final isToday = k == g.todayKey;
    final st = isToday ? (g.todayCleared ? 'cleared' : 'open') : (log?.status ?? 'open');
    final (IconData icon, Color c, String label) = switch (st) {
      'cleared' => (Icons.check_circle, Sys.green, 'TEMİZ'),
      'failed' => (Icons.cancel, Sys.red, 'BAŞARISIZ'),
      'shielded' => (Icons.security, Sys.purple, 'KALKAN'),
      _ => (Icons.radio_button_unchecked, Sys.textDim, isToday ? 'BUGÜN' : '—'),
    };
    final journal = log?.journal ?? '';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: c, size: 18),
              const SizedBox(width: 10),
              SizedBox(
                width: 92,
                child: Text('${prettyDate(d)} ${weekdayShort[d.weekday - 1]}',
                    style: const TextStyle(color: Sys.text, fontWeight: FontWeight.w600)),
              ),
              Expanded(
                child: Text('${log?.done.length ?? 0} görev · +${log?.xp ?? 0} XP',
                    style: const TextStyle(color: Sys.textDim, fontSize: 12)),
              ),
              Text(label, style: TextStyle(color: c, fontSize: 10, fontWeight: FontWeight.w900)),
            ],
          ),
          if (journal.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 28, top: 3),
              child: Text('“$journal”',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Sys.textDim, fontSize: 12, fontStyle: FontStyle.italic)),
            ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final String text;
  final Color color;
  const _Legend(this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color.withAlpha(120), borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 5),
        Text(text, style: const TextStyle(color: Sys.textDim, fontSize: 11)),
      ],
    );
  }
}
