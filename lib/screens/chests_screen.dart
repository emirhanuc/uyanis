import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../game_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/effects.dart';
import '../widgets/system_widgets.dart';

class ChestsScreen extends StatelessWidget {
  const ChestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameState>();
    final sorted = [...g.chests]..sort((a, b) => b.rarity.index.compareTo(a.rarity.index));
    return SysScaffold(
      title: 'SANDIKLAR',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 30),
        children: [
          SystemPanel(
            title: 'Nadirlik',
            icon: Icons.diamond_outlined,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (final r in Rarity.values)
                  Column(
                    children: [
                      ChestIcon(r, size: 40),
                      const SizedBox(height: 4),
                      Text(r.label, style: TextStyle(color: r.color, fontSize: 11, fontWeight: FontWeight.w800)),
                      Text('${g.chests.where((c) => c.rarity == r).length}',
                          style: const TextStyle(color: Sys.text, fontWeight: FontWeight.w900)),
                    ],
                  ),
              ],
            ),
          ),
          if (sorted.isEmpty)
            SystemPanel(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(Icons.inventory_2_outlined, size: 46, color: Sys.textDim.withAlpha(150)),
                  const SizedBox(height: 10),
                  const Text(
                    'Envanter boş.\n\nSandık kazanmanın yolları:\n'
                    '• Seviye atla (her 5\'te epik, her 10\'da efsanevi)\n'
                    '• Günün zorunlu görevlerini bitir\n'
                    '• Meydan okumaları tamamla\n'
                    '• Boss devir · Ana hedef bitir\n'
                    '• Günlük giriş ödülü',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Sys.textDim, height: 1.5),
                  ),
                ],
              ),
            ),
          if (sorted.isNotEmpty)
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.8,
              children: [for (final c in sorted) _ChestCard(c)],
            ),
          if (g.has('lucky'))
            const Padding(
              padding: EdgeInsets.all(12),
              child: Text('Şans Tılsımı aktif: her sandık %25 ihtimalle yükselir.',
                  textAlign: TextAlign.center, style: TextStyle(color: Sys.gold, fontSize: 12)),
            ),
        ],
      ),
    );
  }
}

class _ChestCard extends StatelessWidget {
  final Chest c;
  const _ChestCard(this.c);

  @override
  Widget build(BuildContext context) {
    final g = context.read<GameState>();
    final col = c.rarity.color;
    return PulseGlow(
      color: col,
      enabled: c.rarity.index >= Rarity.epic.index,
      child: InkWell(
        onTap: () {
          haptic();
          showChestOpening(context, c.rarity, () => g.openChest(c));
        },
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: col.withAlpha(180)),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [col.withAlpha(40), Sys.panel.withAlpha(230)],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ChestIcon(c.rarity, size: 62),
              const SizedBox(height: 6),
              Text(c.rarity.label.toUpperCase(),
                  style: TextStyle(color: col, fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 1)),
              const SizedBox(height: 2),
              Text(c.source,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Sys.textDim, fontSize: 10)),
            ],
          ),
        ),
      ),
    );
  }
}
