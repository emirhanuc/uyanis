import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../content.dart';
import '../game_state.dart';
import '../theme.dart';
import '../widgets/effects.dart';
import '../widgets/system_widgets.dart';

class SkillsScreen extends StatelessWidget {
  const SkillsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameState>();
    final p = g.player!;
    // seviyeye göre katmanlar
    final tiers = <int, List<SkillDef>>{};
    for (final s in skillDefs) {
      tiers.putIfAbsent(s.level, () => []).add(s);
    }
    final levels = tiers.keys.toList()..sort();

    return SysScaffold(
      title: 'YETENEK AĞACI',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 30),
        children: [
          SystemPanel(
            color: Sys.blue,
            child: Row(
              children: [
                Icon(Icons.account_tree, color: Sys.blue, size: 34, shadows: Sys.glow(Sys.blue, 10)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${p.skillPoints} YETENEK PUANI', style: Sys.header(Sys.blue, 16)),
                      const SizedBox(height: 3),
                      const Text('Her seviyede +1 puan. Pasif güçler kalıcıdır.',
                          style: TextStyle(color: Sys.textDim, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          for (var i = 0; i < levels.length; i++) ...[
            _TierHeader(levels[i], unlocked: g.level >= levels[i]),
            for (final s in tiers[levels[i]]!) _SkillCard(s),
            if (i < levels.length - 1)
              Center(child: Container(width: 2, height: 14, color: Sys.blue.withAlpha(80))),
          ],
        ],
      ),
    );
  }
}

class _TierHeader extends StatelessWidget {
  final int level;
  final bool unlocked;
  const _TierHeader(this.level, {required this.unlocked});

  @override
  Widget build(BuildContext context) {
    final c = unlocked ? Sys.blue : Sys.textDim;
    return Padding(
      padding: const EdgeInsets.only(top: 6, left: 4),
      child: Row(
        children: [
          Icon(unlocked ? Icons.lock_open : Icons.lock_outline, size: 13, color: c),
          const SizedBox(width: 6),
          Text('SEVİYE $level', style: TextStyle(color: c, fontWeight: FontWeight.w900, letterSpacing: 2, fontSize: 11)),
          const SizedBox(width: 8),
          Expanded(child: Container(height: 1, color: c.withAlpha(60))),
        ],
      ),
    );
  }
}

class _SkillCard extends StatelessWidget {
  final SkillDef s;
  const _SkillCard(this.s);

  @override
  Widget build(BuildContext context) {
    final g = context.read<GameState>();
    final st = g.skillStatus(s);
    final hiddenName = st == SkillStatus.locked && g.level < s.level - 5;
    final c = switch (st) {
      SkillStatus.owned => Sys.gold,
      SkillStatus.available => Sys.blue,
      SkillStatus.noPoints => Sys.blue.withAlpha(160),
      SkillStatus.locked => Sys.textDim,
    };
    final req = s.requires == null ? null : skillById(s.requires!);
    final Widget action = switch (st) {
            SkillStatus.owned => const Icon(Icons.check_circle, color: Sys.gold),
            SkillStatus.available => SysButton('${s.cost} P', compact: true, color: Sys.blue, onTap: () {
                haptic(true);
                g.unlockSkill(s);
              }),
            SkillStatus.noPoints => Text('${s.cost} P', style: TextStyle(color: c, fontWeight: FontWeight.w900)),
            SkillStatus.locked => const Icon(Icons.lock_outline, color: Sys.textDim, size: 20),
          };
    final card = SystemPanel(
      color: c,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: c.withAlpha(30),
              border: Border.all(color: c, width: 1.5),
              boxShadow: st == SkillStatus.owned ? [BoxShadow(color: Sys.gold.withAlpha(120), blurRadius: 14)] : null,
            ),
            child: Icon(hiddenName ? Icons.question_mark : s.icon, color: c),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(hiddenName ? '???' : s.name,
                    style: TextStyle(color: st == SkillStatus.locked ? Sys.textDim : Sys.text, fontWeight: FontWeight.w800)),
                const SizedBox(height: 3),
                Text(hiddenName ? 'Seviye ${s.level}\'te ortaya çıkar.' : s.desc,
                    style: const TextStyle(color: Sys.textDim, fontSize: 12, height: 1.3)),
                if (req != null && !g.has(req.id) && !hiddenName)
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text('Gerekli: ${req.name}', style: const TextStyle(color: Sys.red, fontSize: 11)),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          action,
        ],
      ),
    );
    return st == SkillStatus.available ? PulseGlow(color: Sys.blue, child: card) : card;
  }
}
