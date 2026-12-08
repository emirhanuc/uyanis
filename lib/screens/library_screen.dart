import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../content.dart';
import '../game_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/effects.dart';
import '../widgets/emblems.dart';
import '../widgets/system_widgets.dart';

/// Hazır görev kütüphanesi — tek dokunuşla ekle.
class LibraryScreen extends StatefulWidget {
  final Area? area;
  const LibraryScreen({super.key, this.area});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  String _cat = libCategories.first.name;

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameState>();
    final area = widget.area;
    final cat = categoryByName(_cat);
    final items = area != null
        ? questLibrary.where((l) => l.area == area).toList()
        : questLibrary.where((l) => l.cat == _cat).toList();
    return SysScaffold(
      title: area != null ? '${area.label.toUpperCase()} GÖREVLERİ' : 'GÖREV KÜTÜPHANESİ',
      body: Column(
        children: [
          if (area == null)
          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              children: [
                for (final c in libCategories)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: SysPill(c.name,
                        icon: c.icon, color: c.color, selected: _cat == c.name, onTap: () => setState(() => _cat = c.name)),
                  ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 30),
              children: [
                SystemPanel(
                  title: area?.label ?? cat.name,
                  color: area?.color ?? cat.color,
                  icon: area?.icon ?? cat.icon,
                  trailing: Text('${items.length} görev',
                      style: const TextStyle(color: Sys.textDim, fontSize: 11, fontWeight: FontWeight.w700)),
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    children: [
                      for (final l in items) _LibRow(l, added: g.hasQuestTitled(l.title)),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.all(10),
                  child: Text(
                    'Ekledikten sonra görev listesinden günlerini, zorluğunu ve zorunluluğunu değiştirebilirsin.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Sys.textDim, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LibRow extends StatelessWidget {
  final LibQuest l;
  final bool added;
  const _LibRow(this.l, {required this.added});

  @override
  Widget build(BuildContext context) {
    final g = context.read<GameState>();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      child: Row(
        children: [
          QuestEmblem(category: l.cat, area: l.area, size: 36),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.target > 1 ? '${l.title} · ${l.target} ${l.unit}' : l.title,
                    style: const TextStyle(color: Sys.text, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Row(children: [
                  RankBadge(l.rank, size: 18),
                  const SizedBox(width: 6),
                  StatChip(l.stat, text: '${l.stat.code} +${l.rank.statGain}'),
                  const SizedBox(width: 6),
                  Text('+${l.rank.xp} XP', style: TextStyle(color: l.rank.color, fontSize: 11, fontWeight: FontWeight.w800)),
                ]),
              ],
            ),
          ),
          if (added)
            const Icon(Icons.check_circle, color: Sys.green)
          else
            Builder(
              builder: (bctx) => IconButton(
                icon: Icon(Icons.add_circle_outline, color: Sys.accent),
                onPressed: () {
                  g.addFromLibrary(l);
                  final box = bctx.findRenderObject() as RenderBox?;
                  if (box != null) {
                    showBurst(bctx, box.localToGlobal(box.size.center(Offset.zero)), l.rank.color, text: 'Eklendi');
                  }
                },
              ),
            ),
        ],
      ),
    );
  }
}
