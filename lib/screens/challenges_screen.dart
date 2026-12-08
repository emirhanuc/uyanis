import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../game_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/system_widgets.dart';
import 'today_screen.dart';

class ChallengesScreen extends StatelessWidget {
  const ChallengesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameState>();
    final t = today();
    final now = DateTime.now();
    final hoursLeft = 23 - now.hour;
    final daysLeft = 7 - t.weekday;
    return SysScaffold(
      title: 'MEYDAN OKUMALAR',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 30),
        children: [
          SystemPanel(
            title: 'Günlük',
            icon: Icons.bolt,
            trailing: Text('$hoursLeft sa ${59 - now.minute} dk',
                style: const TextStyle(color: Sys.textDim, fontSize: 11, fontWeight: FontWeight.w700)),
            child: Column(children: [for (final c in g.dailyFor(t)) ChallengeRow(c, weekly: false)]),
          ),
          SystemPanel(
            title: 'Haftalık',
            icon: Icons.date_range,
            color: Sys.purple,
            trailing: Text(daysLeft == 0 ? 'Son gün!' : '$daysLeft gün',
                style: TextStyle(color: daysLeft == 0 ? Sys.red : Sys.textDim, fontSize: 11, fontWeight: FontWeight.w700)),
            child: Column(children: [for (final c in g.weeklyFor(t)) ChallengeRow(c, weekly: true)]),
          ),
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              'Meydan okumalar her gün ve her pazartesi yenilenir. Ödül sandıklarının içeriği açılana kadar gizlidir.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Sys.textDim, fontSize: 12, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
