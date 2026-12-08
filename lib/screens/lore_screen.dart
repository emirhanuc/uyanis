import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../content.dart';
import '../game_state.dart';
import '../theme.dart';
import '../widgets/effects.dart';
import '../widgets/scenes.dart';
import '../widgets/system_widgets.dart';

class LoreScreen extends StatelessWidget {
  const LoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameState>();
    final p = g.player!;
    return SysScaffold(
      title: 'KAYIP KAYITLAR',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 30),
        children: [
          const SceneHeader(scene: Scene.gate, tint: Sys.purple, height: 130),
          const Padding(
            padding: EdgeInsets.fromLTRB(4, 4, 4, 8),
            child: Text(
              'Sistemin kim olduğunu hiç merak ettin mi? Seviye atladıkça arşivin kilitleri açılır.',
              style: TextStyle(color: Sys.textDim, fontSize: 13, height: 1.4),
            ),
          ),
          for (final c in loreChapters)
            Builder(builder: (_) {
              final open = g.level >= c.level;
              final read = p.loreRead.contains(c.id);
              final col = open ? (read ? Sys.textDim : Sys.purple) : Sys.textDim.withAlpha(120);
              final tile = SystemPanel(
                color: col,
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: InkWell(
                  onTap: open
                      ? () {
                          haptic();
                          Navigator.push(context, MaterialPageRoute(builder: (_) => LoreReader(c)));
                        }
                      : null,
                  child: Row(
                    children: [
                      Icon(open ? (read ? Icons.menu_book : Icons.auto_stories) : Icons.lock_outline, color: col),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(open ? c.title : '${c.title.split('·').first.trim()} · ???',
                                style: TextStyle(
                                    color: open ? Sys.text : Sys.textDim, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 2),
                            Text(
                              open
                                  ? (read ? 'Okundu' : 'YENİ · Okunmamış kayıt')
                                  : 'Seviye ${c.level}\'te açılır  ·  ${c.level - g.level} seviye kaldı',
                              style: TextStyle(
                                  color: open && !read ? Sys.purple : Sys.textDim,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                      if (open) Icon(Icons.chevron_right, color: col),
                    ],
                  ),
                ),
              );
              return open && !read ? PulseGlow(color: Sys.purple, child: tile) : tile;
            }),
        ],
      ),
    );
  }
}

class LoreReader extends StatefulWidget {
  final LoreChapter c;
  const LoreReader(this.c, {super.key});

  @override
  State<LoreReader> createState() => _LoreReaderState();
}

class _LoreReaderState extends State<LoreReader> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<GameState>().markLoreRead(widget.c.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final idx = loreChapters.indexOf(widget.c);
    final next = idx + 1 < loreChapters.length ? loreChapters[idx + 1] : null;
    return SysScaffold(
      title: 'ARŞİV',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        children: [
          const SceneHeader(scene: Scene.gate, tint: Sys.purple, height: 150),
          SystemPanel(
            color: Sys.purple,
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.c.title.toUpperCase(), style: Sys.header(Sys.purple, 15)),
                const SizedBox(height: 18),
                TypewriterText(
                  widget.c.body,
                  msPerChar: 18,
                  style: const TextStyle(color: Sys.text, fontSize: 16, height: 1.6),
                ),
              ],
            ),
          ),
          if (next != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                'Sonraki kayıt: Seviye ${next.level}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Sys.textDim, letterSpacing: 1),
              ),
            ),
        ],
      ),
    );
  }
}
