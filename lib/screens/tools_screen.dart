import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../content.dart';
import '../game_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/effects.dart';
import '../widgets/system_widgets.dart';
import 'life_screen.dart';

class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameState>();
    final tools = [
      (Icons.air, 'Nefes', 'Kutu nefes · 4 tur', Area.rest.color, () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => const BreathScreen()));
      }),
      (Icons.fitness_center, 'Antrenman', 'Kaydet, XP kazan', Area.body.color, () => showWorkoutSheet(context)),
      (Icons.fact_check_outlined, 'Günlük kontrol', g.todayLog.checkedIn ? 'Bugün yapıldı ✓' : 'Uyku · enerji · ruh hali',
          Sys.green, () => showCheckInSheet(context)),
      (Icons.water_drop_outlined, 'Su', '${g.todayLog.water}/8 bardak', Sys.blue, () {
        haptic();
        g.addWater(1);
        sysToast(context, '[SİSTEM] +1 bardak su · ${g.todayLog.water}/8');
      }),
      (Icons.school_outlined, 'Üniversite', 'Sınav & ödev', Area.mind.color, () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => const AreaScreen(Area.mind)));
      }),
      (Icons.people_outline, 'Bağlar', 'Önemli insanlar', Area.bond.color, () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => const AreaScreen(Area.bond)));
      }),
      (Icons.block, 'Bıraktıklarım', 'Temiz gün sayacı', Sys.purple, () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => const AreaScreen(Area.purpose)));
      }),
    ];
    return SysScaffold(
      title: 'ARAÇLAR',
      body: GridView.count(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 30),
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.25,
        children: [
          for (final t in tools)
            InkWell(
              borderRadius: BorderRadius.circular(6),
              onTap: t.$5,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: t.$4.withAlpha(140)),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [t.$4.withAlpha(40), Sys.panel.withAlpha(235)],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(t.$1, color: t.$4, size: 28, shadows: Sys.glow(t.$4, 8)),
                    const Spacer(),
                    Text(t.$2.toUpperCase(),
                        style: TextStyle(color: t.$4, fontWeight: FontWeight.w900, letterSpacing: 1.2, fontSize: 13)),
                    const SizedBox(height: 2),
                    Text(t.$3, style: const TextStyle(color: Sys.textDim, fontSize: 11.5)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ═════════════════════════ ANTRENMAN KAYDI ═════════════════════════

void showWorkoutSheet(BuildContext context) {
  final g = context.read<GameState>();
  var type = workoutTypes.first;
  var minutes = 30;
  sysSheet(context, 'Antrenman kaydet', (ctx, upd) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final t in workoutTypes)
            SysPill(t, color: Area.body.color, selected: type == t, onTap: () => upd(() => type = t)),
        ]),
        const SizedBox(height: 16),
        Center(child: Text('$minutes dk', style: Sys.header(Area.body.color, 26).copyWith(letterSpacing: 1))),
        Slider(
          value: minutes.toDouble(),
          min: 5,
          max: 180,
          divisions: 35,
          activeColor: Area.body.color,
          onChanged: (v) => upd(() => minutes = v.round()),
        ),
        Text('+${(minutes * g.xpMultiplier).round()} XP · ${max(1, minutes ~/ 20)} stat',
            textAlign: TextAlign.center, style: const TextStyle(color: Sys.textDim)),
        const SizedBox(height: 14),
        SysButton('Kaydet', icon: Icons.check, color: Area.body.color, onTap: () {
          final xp = g.logWorkout(type, minutes);
          Navigator.pop(ctx);
          sysToast(context, '[SİSTEM] $type · $minutes dk kaydedildi. +$xp XP');
        }),
      ],
    );
  });
}

// ═════════════════════════ GÜNLÜK KONTROL ═════════════════════════

const moodIcons = [
  Icons.sentiment_very_dissatisfied,
  Icons.sentiment_dissatisfied,
  Icons.sentiment_neutral,
  Icons.sentiment_satisfied,
  Icons.sentiment_very_satisfied,
];
const energyIcons = [
  Icons.battery_0_bar,
  Icons.battery_2_bar,
  Icons.battery_4_bar,
  Icons.battery_5_bar,
  Icons.battery_full,
];

void showCheckInSheet(BuildContext context) {
  final g = context.read<GameState>();
  final log = g.todayLog;
  var sleep = log.sleep ?? g.profile?.sleepHours ?? 7.0;
  var energy = log.energy ?? 3;
  var mood = log.mood ?? 3;
  var water = log.water;
  sysSheet(context, 'Günlük kontrol', (ctx, upd) {
    Widget scale(String label, List<IconData> icons, int value, ValueChanged<int> on, Color c) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(label, style: const TextStyle(color: Sys.textDim)),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var i = 1; i <= 5; i++)
                  GestureDetector(
                    onTap: () {
                      haptic();
                      on(i);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: value == i ? c.withAlpha(50) : Colors.transparent,
                        border: Border.all(color: value == i ? c : c.withAlpha(40)),
                      ),
                      child: Icon(icons[i - 1], color: value == i ? c : Sys.textDim, size: 28),
                    ),
                  ),
              ],
            ),
          ],
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Dün gece uyku: ${sleep.toStringAsFixed(1)} saat', style: const TextStyle(color: Sys.textDim)),
        Slider(
          value: sleep,
          min: 0,
          max: 12,
          divisions: 24,
          activeColor: Area.rest.color,
          onChanged: (v) => upd(() => sleep = v),
        ),
        scale('Enerji', energyIcons, energy, (v) => upd(() => energy = v), Sys.green),
        const SizedBox(height: 14),
        scale('Ruh hali', moodIcons, mood, (v) => upd(() => mood = v), Sys.gold),
        const SizedBox(height: 14),
        Row(
          children: [
            const Expanded(child: Text('Su (bardak)', style: TextStyle(color: Sys.textDim))),
            IconButton(
              onPressed: () => upd(() => water = max(0, water - 1)),
              icon: const Icon(Icons.remove_circle_outline, color: Sys.textDim),
            ),
            Text('$water', style: Sys.header(Sys.blue, 20)),
            IconButton(onPressed: () => upd(() => water++), icon: const Icon(Icons.add_circle, color: Sys.blue)),
          ],
        ),
        const SizedBox(height: 14),
        SysButton('Kaydet', icon: Icons.check, color: Sys.green, onTap: () {
          final first = g.saveCheckIn(sleep: sleep, energy: energy, mood: mood, water: water);
          Navigator.pop(ctx);
          String msg;
          if (mood <= 2 || energy <= 2) {
            msg = '[SİSTEM] Kaydedildi. Zor bir gün olabilir; bugün en önemli tek göreve odaklan, gerisi bonus.';
          } else if (sleep < 6) {
            msg = '[SİSTEM] Kaydedildi. Az uyumuşsun: bu gece erken yat. Yarınki sen teşekkür edecek.';
          } else {
            msg = '[SİSTEM] Kaydedildi. Güçlü bir gün olacak.';
          }
          sysToast(context, first ? '$msg  +10 XP' : msg);
        }),
      ],
    );
  });
}

// ═════════════════════════ NEFES ═════════════════════════

class BreathScreen extends StatefulWidget {
  const BreathScreen({super.key});

  @override
  State<BreathScreen> createState() => _BreathScreenState();
}

class _BreathScreenState extends State<BreathScreen> with SingleTickerProviderStateMixin {
  static const _phases = [('NEFES AL', 4), ('TUT', 4), ('VER', 4), ('TUT', 4)];
  static const _rounds = 4;
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 4));
  Timer? _timer;
  bool _running = false;
  int _phase = 0;
  int _round = 0;
  int _sec = 4;
  bool _done = false;

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  void _start() {
    haptic();
    setState(() {
      _running = true;
      _phase = 0;
      _round = 0;
      _sec = _phases[0].$2;
      _done = false;
    });
    _animatePhase();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _animatePhase() {
    if (_phase == 0) {
      _c.forward(from: 0);
    } else if (_phase == 2) {
      _c.reverse(from: 1);
    }
  }

  void _tick() {
    if (!mounted) return;
    setState(() {
      _sec--;
      if (_sec > 0) return;
      _phase++;
      if (_phase >= _phases.length) {
        _phase = 0;
        _round++;
      }
      if (_round >= _rounds) {
        _timer?.cancel();
        _running = false;
        _done = true;
        return;
      }
      _sec = _phases[_phase].$2;
      haptic();
      _animatePhase();
    });
    if (_done) {
      final first = context.read<GameState>().completeBreathing();
      haptic(true);
      sysToast(context, first ? '[SİSTEM] Zihin berraklaştı. +10 XP · FOC +1' : '[SİSTEM] Zihin berraklaştı.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = Area.rest.color;
    return SysScaffold(
      title: 'NEFES',
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_done ? 'TAMAMLANDI' : (_running ? _phases[_phase].$1 : 'KUTU NEFES'), style: Sys.header(c, 22)),
            const SizedBox(height: 8),
            Text(_running ? 'Tur ${_round + 1} / $_rounds' : '4 sn al · 4 tut · 4 ver · 4 tut',
                style: const TextStyle(color: Sys.textDim)),
            const SizedBox(height: 30),
            AnimatedBuilder(
              animation: _c,
              builder: (_, __) {
                final s = 120 + 120 * Curves.easeInOut.transform(_c.value);
                return SizedBox(
                  width: 260,
                  height: 260,
                  child: Center(
                    child: Container(
                      width: s,
                      height: s,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(colors: [c.withAlpha(160), c.withAlpha(30)]),
                        border: Border.all(color: c, width: 2),
                        boxShadow: [BoxShadow(color: c.withAlpha(120), blurRadius: 30 + 30 * _c.value)],
                      ),
                      alignment: Alignment.center,
                      child: Text(_running ? '$_sec' : '',
                          style: const TextStyle(color: Colors.white, fontSize: 44, fontWeight: FontWeight.w900)),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 30),
            if (!_running)
              SysButton(_done ? 'Tekrar' : 'Başla', icon: Icons.play_arrow, color: c, onTap: _start),
          ],
        ),
      ),
    );
  }
}
