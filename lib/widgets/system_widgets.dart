import 'dart:math';

import 'package:flutter/material.dart';

import '../models.dart';
import '../theme.dart';
import 'avatar.dart';
import 'effects.dart';

/// Parlayan "sistem penceresi" paneli.
class SystemPanel extends StatelessWidget {
  final Widget child;
  final String? title;
  final Color? color;
  final EdgeInsets padding;
  final Widget? trailing;
  final IconData? icon;

  const SystemPanel({
    super.key,
    required this.child,
    this.title,
    this.color,
    this.padding = const EdgeInsets.all(14),
    this.trailing,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? Sys.accent;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 7),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: c.withAlpha(150), width: 1),
        boxShadow: [BoxShadow(color: c.withAlpha(50), blurRadius: 18, spreadRadius: 1)],
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.alphaBlend(c.withAlpha(26), Sys.panel),
            Sys.panel.withAlpha(242),
            Sys.panel.withAlpha(242),
          ],
        ),
      ),
      child: Stack(
        children: [
          // köşe süsleri
          Positioned(left: 0, top: 0, child: _Corner(c)),
          Positioned(right: 0, bottom: 0, child: Transform.rotate(angle: pi, child: _Corner(c))),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (title != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.withAlpha(80)))),
                  child: Row(
                    children: [
                      Icon(icon ?? Icons.diamond_outlined, size: 13, color: c),
                      const SizedBox(width: 8),
                      Expanded(child: Text(title!.toUpperCase(), style: Sys.header(c, 12.5))),
                      if (trailing != null) trailing!,
                    ],
                  ),
                ),
              Padding(padding: padding, child: child),
            ],
          ),
        ],
      ),
    );
  }
}

class _Corner extends StatelessWidget {
  final Color c;
  const _Corner(this.c);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: c, width: 2), left: BorderSide(color: c, width: 2)),
      ),
    );
  }
}

/// Doluluk çubuğu (XP, HP, ilerleme) — parlayan uç ile.
class SysBar extends StatelessWidget {
  final double value;
  final Color? color;
  final double height;
  const SysBar({super.key, required this.value, this.color, this.height = 8});

  @override
  Widget build(BuildContext context) {
    final c = color ?? Sys.accent;
    final double v = value.isNaN ? 0.0 : value.clamp(0.0, 1.0).toDouble();
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: c.withAlpha(28),
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: c.withAlpha(70), width: 0.5),
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: AnimatedFractionallySizedBox(
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
          widthFactor: v,
          heightFactor: 1,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [c.withAlpha(150), c, Colors.white.withAlpha(230)], stops: const [0, 0.92, 1]),
              borderRadius: BorderRadius.circular(2),
              boxShadow: [BoxShadow(color: c.withAlpha(160), blurRadius: 10)],
            ),
          ),
        ),
      ),
    );
  }
}

class RankBadge extends StatelessWidget {
  final Rank rank;
  final double size;
  const RankBadge(this.rank, {super.key, this.size = 26});

  @override
  Widget build(BuildContext context) {
    final c = rank.color;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c.withAlpha(30),
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: c, width: 1.2),
        boxShadow: [BoxShadow(color: c.withAlpha(90), blurRadius: 8)],
      ),
      child: Text(
        rank.code,
        style: TextStyle(color: c, fontWeight: FontWeight.w900, fontSize: size * 0.55, shadows: Sys.glow(c, 6)),
      ),
    );
  }
}

class StatChip extends StatelessWidget {
  final Stat stat;
  final String? text;
  const StatChip(this.stat, {super.key, this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: stat.color.withAlpha(28),
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: stat.color.withAlpha(110), width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(stat.icon, size: 11, color: stat.color),
          const SizedBox(width: 4),
          Text(text ?? stat.code,
              style: TextStyle(color: stat.color, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1)),
        ],
      ),
    );
  }
}

class Tag extends StatelessWidget {
  final String text;
  final Color color;
  const Tag(this.text, this.color, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: color.withAlpha(120), width: 0.7),
      ),
      child: Text(text, style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1)),
    );
  }
}

class SysButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final Color? color;
  final IconData? icon;
  final bool compact;
  const SysButton(this.label, {super.key, this.onTap, this.color, this.icon, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final c = enabled ? (color ?? Sys.accent) : Sys.textDim;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap == null
            ? null
            : () {
                haptic();
                onTap!();
              },
        borderRadius: BorderRadius.circular(4),
        splashColor: c.withAlpha(60),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 18, vertical: compact ? 8 : 13),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [c.withAlpha(enabled ? 55 : 15), c.withAlpha(enabled ? 20 : 8)]),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: c.withAlpha(enabled ? 220 : 80)),
            boxShadow: enabled ? [BoxShadow(color: c.withAlpha(70), blurRadius: 14)] : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[Icon(icon, color: c, size: compact ? 15 : 18), const SizedBox(width: 8)],
              Flexible(
                child: Text(label.toUpperCase(), textAlign: TextAlign.center, style: Sys.header(c, compact ? 11 : 13)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Seçilebilir hap.
class SysPill extends StatelessWidget {
  final String text;
  final bool selected;
  final Color? color;
  final VoidCallback onTap;
  final IconData? icon;
  const SysPill(this.text, {super.key, required this.selected, required this.onTap, this.color, this.icon});

  @override
  Widget build(BuildContext context) {
    final c = color ?? Sys.accent;
    return GestureDetector(
      onTap: () {
        haptic();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? c.withAlpha(45) : Colors.transparent,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: selected ? c : c.withAlpha(60)),
          boxShadow: selected ? [BoxShadow(color: c.withAlpha(80), blurRadius: 10)] : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[Icon(icon, size: 15, color: c), const SizedBox(width: 5)],
            Text(text, style: TextStyle(color: selected ? c : c.withAlpha(190), fontWeight: FontWeight.w800, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

/// Sayı rozeti (menüde merak işareti)
class CountBadge extends StatelessWidget {
  final int count;
  final Color color;
  const CountBadge(this.count, {super.key, this.color = Sys.red});

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();
    return PulseGlow(
      color: color,
      radius: 10,
      child: Container(
        constraints: const BoxConstraints(minWidth: 20),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)),
        child: Text('$count',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900)),
      ),
    );
  }
}

/// Saydam arka planlı standart ekran iskeleti
class SysScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? fab;
  final bool transparent;
  const SysScaffold({super.key, required this.title, required this.body, this.actions, this.fab, this.transparent = false});

  @override
  Widget build(BuildContext context) {
    final scaffold = Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(backgroundColor: Colors.transparent, title: Text(title), actions: actions),
      floatingActionButton: fab,
      body: body,
    );
    if (transparent) return scaffold;
    // itilen sayfalar kendi arka planını çizer
    return Stack(
      children: [
        const Positioned.fill(child: SysBackground()),
        scaffold,
      ],
    );
  }
}

class SysBackground extends StatelessWidget {
  const SysBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(0, -1.15),
          radius: 1.35,
          colors: [Sys.glowBg, Sys.bg],
        ),
      ),
      child: const ParticleField(),
    );
  }
}

// ═════════════════════════ Bildirim diyalogları ═════════════════════════

Future<void> showSystemDialog(BuildContext context, SysEvent e) {
  if (e.kind == EventKind.levelUp) return _showLevelUp(context, e);
  final color = switch (e.kind) {
    EventKind.levelUp || EventKind.title || EventKind.bossDown || EventKind.program || EventKind.chest => Sys.gold,
    EventKind.penalty || EventKind.bossFail || EventKind.bossPhase => Sys.red,
    EventKind.unlock => Sys.purple,
    EventKind.shield => Sys.green,
    EventKind.info => Sys.accent,
  };
  final icon = switch (e.kind) {
    EventKind.levelUp => Icons.keyboard_double_arrow_up,
    EventKind.title => Icons.military_tech,
    EventKind.bossDown => Icons.emoji_events,
    EventKind.program => Icons.auto_awesome,
    EventKind.chest => Icons.inventory_2,
    EventKind.penalty => Icons.warning_amber_rounded,
    EventKind.bossFail => Icons.heart_broken_outlined,
    EventKind.bossPhase => Icons.whatshot,
    EventKind.unlock => Icons.lock_open,
    EventKind.shield => Icons.security,
    EventKind.info => Icons.info_outline,
  };
  final dramatic = color == Sys.gold || e.kind == EventKind.unlock;
  final shake = e.kind == EventKind.penalty || e.kind == EventKind.bossPhase;
  haptic(dramatic || shake);
  return showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'sistem',
    barrierColor: Colors.black.withAlpha(200),
    transitionDuration: const Duration(milliseconds: 380),
    pageBuilder: (ctx, a1, a2) {
      Widget panel = SystemPanel(
        title: 'Bildirim',
        color: color,
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 70,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (dramatic) LightRays(color: color, size: 140),
                  Icon(icon, color: color, size: 46, shadows: Sys.glow(color, 14)),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(e.title, textAlign: TextAlign.center, style: Sys.header(color, 20)),
            const SizedBox(height: 14),
            Text(e.message, textAlign: TextAlign.center, style: const TextStyle(color: Sys.text, fontSize: 15, height: 1.45)),
            const SizedBox(height: 20),
            SysButton('Tamam', color: color, onTap: () => Navigator.of(ctx).pop()),
          ],
        ),
      );
      if (shake) panel = Shake(child: panel);
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(26),
          child: Material(
            color: Colors.transparent,
            child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: panel),
          ),
        ),
      );
    },
    transitionBuilder: (ctx, anim, _, child) {
      final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack);
      return FadeTransition(
        opacity: anim,
        child: ScaleTransition(scale: Tween(begin: 0.8, end: 1.0).animate(curved), child: child),
      );
    },
  );
}

Future<void> _showLevelUp(BuildContext context, SysEvent e) {
  haptic(true);
  return showGeneralDialog(
    context: context,
    barrierDismissible: false,
    barrierLabel: 'seviye',
    barrierColor: Colors.black.withAlpha(225),
    transitionDuration: const Duration(milliseconds: 450),
    pageBuilder: (ctx, a1, a2) => _LevelUpView(e),
    transitionBuilder: (ctx, anim, _, child) => FadeTransition(opacity: anim, child: child),
  );
}

class _LevelUpView extends StatefulWidget {
  final SysEvent e;
  const _LevelUpView(this.e);

  @override
  State<_LevelUpView> createState() => _LevelUpViewState();
}

class _LevelUpViewState extends State<_LevelUpView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final size = MediaQuery.of(context).size;
      showBurst(context, Offset(size.width / 2, size.height * 0.36), Sys.gold, big: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final lvl = widget.e.level ?? 0;
    return Material(
      color: Colors.transparent,
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(26),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 230,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const LightRays(color: Sys.gold, size: 330),
                      Opacity(opacity: 0.35, child: WarriorAvatar(rank: rankForLevel(lvl), size: 170)),
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 2.2, end: 1.0),
                        duration: const Duration(milliseconds: 700),
                        curve: Curves.elasticOut,
                        builder: (_, s, child) => Transform.scale(scale: s, child: child),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('SEVİYE', style: Sys.header(Sys.gold, 16)),
                            Text('$lvl',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 96,
                                  height: 1,
                                  fontWeight: FontWeight.w900,
                                  shadows: Sys.glow(Sys.gold, 22),
                                )),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                TypewriterText('[SİSTEM] SEVİYE ATLADIN!',
                    style: Sys.header(Sys.gold, 18), align: TextAlign.center, msPerChar: 40),
                const SizedBox(height: 18),
                SystemPanel(
                  color: Sys.gold,
                  child: Text(widget.e.message,
                      textAlign: TextAlign.center, style: const TextStyle(color: Sys.text, fontSize: 14.5, height: 1.5)),
                ),
                const SizedBox(height: 14),
                SysButton('Güce devam', color: Sys.gold, icon: Icons.bolt, onTap: () => Navigator.of(context).pop()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ═════════════════════════ Sandık açma ═════════════════════════

/// [open] sandığı gerçekten açar ve ödülü döndürür.
Future<void> showChestOpening(BuildContext context, Rarity rarity, ChestReward Function() open) {
  return showGeneralDialog(
    context: context,
    barrierDismissible: false,
    barrierLabel: 'sandik',
    barrierColor: Colors.black.withAlpha(230),
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (ctx, a1, a2) => _ChestOpenView(rarity, open),
    transitionBuilder: (ctx, anim, _, child) => FadeTransition(opacity: anim, child: child),
  );
}

class _ChestOpenView extends StatefulWidget {
  final Rarity rarity;
  final ChestReward Function() open;
  const _ChestOpenView(this.rarity, this.open);

  @override
  State<_ChestOpenView> createState() => _ChestOpenViewState();
}

class _ChestOpenViewState extends State<_ChestOpenView> with TickerProviderStateMixin {
  int _taps = 0;
  ChestReward? _reward;
  late final AnimationController _bob =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat(reverse: true);
  late final AnimationController _shake = AnimationController(vsync: this, duration: const Duration(milliseconds: 380));
  late final AnimationController _lid = AnimationController(vsync: this, duration: const Duration(milliseconds: 650));
  late final AnimationController _flash = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
  final _chestKey = GlobalKey();

  @override
  void dispose() {
    _bob.dispose();
    _shake.dispose();
    _lid.dispose();
    _flash.dispose();
    super.dispose();
  }

  Color get _color => (_reward?.rarity ?? widget.rarity).color;

  Future<void> _tap() async {
    if (_reward != null) return;
    haptic(_taps >= 2);
    setState(() => _taps++);
    _shake.forward(from: 0);
    if (_taps < 3) return;
    final reward = widget.open();
    await Future.delayed(const Duration(milliseconds: 250));
    if (!mounted) return;
    setState(() => _reward = reward);
    _lid.forward();
    _flash.forward(from: 0);
    final box = _chestKey.currentContext?.findRenderObject() as RenderBox?;
    if (box != null) {
      final center = box.localToGlobal(box.size.center(Offset.zero));
      showBurst(context, center, reward.rarity.color, big: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = _reward;
    final c = _color;
    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text((r?.rarity ?? widget.rarity).label.toUpperCase(), style: Sys.header(c, 18)),
                    const SizedBox(height: 4),
                    Text(r == null ? 'SANDIK' : 'ÖDÜL', style: const TextStyle(color: Sys.textDim, letterSpacing: 4)),
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: _tap,
                      child: SizedBox(
                        key: _chestKey,
                        width: 260,
                        height: 240,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            if (r != null || _taps > 0) LightRays(color: c, size: 260),
                            AnimatedBuilder(
                              animation: Listenable.merge([_bob, _shake, _lid]),
                              builder: (_, __) {
                                final dy = r == null ? -6 * _bob.value : 0.0;
                                final dx = sin(_shake.value * pi * 6) * 9 * (1 - _shake.value);
                                return Transform.translate(
                                  offset: Offset(dx, dy),
                                  child: SizedBox(
                                    width: 170,
                                    height: 170,
                                    child: CustomPaint(
                                      painter: ChestPainter(c, lid: _lid.value, glow: min(1.0, 0.25 + _taps * 0.25)),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 400),
                      transitionBuilder: (child, a) => ScaleTransition(scale: a, child: child),
                      child: r == null
                          ? Text(
                              _taps == 0 ? 'Açmak için dokun' : '${3 - _taps} kez daha...',
                              key: ValueKey(_taps),
                              style: TextStyle(color: c, fontWeight: FontWeight.w800, letterSpacing: 2),
                            )
                          : SystemPanel(
                              key: const ValueKey('reward'),
                              color: c,
                              padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(r.icon, color: c, size: 40, shadows: Sys.glow(c, 14)),
                                  const SizedBox(height: 10),
                                  Text(r.title, textAlign: TextAlign.center, style: Sys.header(c, 20)),
                                  const SizedBox(height: 8),
                                  Text(r.detail,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(color: Sys.text, height: 1.4)),
                                  const SizedBox(height: 16),
                                  SysButton('Al', color: c, onTap: () => Navigator.of(context).pop()),
                                ],
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // beyaz flaş
          IgnorePointer(
            child: AnimatedBuilder(
              animation: _flash,
              builder: (_, __) {
                final v = _flash.value;
                final a = v == 0 ? 0 : ((1 - v) * 220).toInt();
                return Container(color: Colors.white.withAlpha(a));
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ═════════════════════════ Stat radarı ═════════════════════════

class StatRadar extends StatelessWidget {
  final Map<Stat, int> stats;
  const StatRadar(this.stats, {super.key});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.25,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (_, t, __) => CustomPaint(painter: _RadarPainter(stats, t, Sys.accent)),
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  final Map<Stat, int> stats;
  final double t;
  final Color accent;
  _RadarPainter(this.stats, this.t, this.accent);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 + 6);
    final radius = min(size.width, size.height) / 2 - 30;
    final n = Stat.values.length;
    final maxVal = max(30, stats.values.fold<int>(0, (a, b) => a > b ? a : b)).toDouble();

    Offset pt(int i, double r) {
      final a = -pi / 2 + 2 * pi * i / n;
      return center + Offset(cos(a) * r, sin(a) * r);
    }

    final grid = Paint()
      ..color = accent.withAlpha(45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var ring = 1; ring <= 4; ring++) {
      final path = Path();
      for (var i = 0; i < n; i++) {
        final p = pt(i, radius * ring / 4);
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      path.close();
      canvas.drawPath(path, grid);
    }
    for (var i = 0; i < n; i++) {
      canvas.drawLine(center, pt(i, radius), grid);
    }

    final shape = Path();
    for (var i = 0; i < n; i++) {
      final v = (stats[Stat.values[i]] ?? 0) / maxVal;
      final p = pt(i, radius * t * v.clamp(0.05, 1.0).toDouble());
      if (i == 0) {
        shape.moveTo(p.dx, p.dy);
      } else {
        shape.lineTo(p.dx, p.dy);
      }
    }
    shape.close();
    canvas.drawPath(shape, Paint()..color = accent.withAlpha(60));
    canvas.drawPath(
      shape,
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 3),
    );

    for (var i = 0; i < n; i++) {
      final s = Stat.values[i];
      final p = pt(i, radius + 18);
      final tp = TextPainter(
        text: TextSpan(
          text: '${s.code}\n${stats[s] ?? 0}',
          style: TextStyle(color: s.color, fontSize: 11, fontWeight: FontWeight.w800, height: 1.2),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, p - Offset(tp.width / 2, tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _RadarPainter old) => true;
}

/// Basit çubuk grafik (son 7 gün XP)
class MiniBars extends StatelessWidget {
  final List<int> values;
  final List<String> labels;
  const MiniBars({super.key, required this.values, required this.labels});

  @override
  Widget build(BuildContext context) {
    final maxV = values.fold<int>(1, (a, b) => a > b ? a : b);
    return SizedBox(
      height: 130,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < values.length; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text('${values[i]}', style: const TextStyle(color: Sys.textDim, fontSize: 9)),
                    const SizedBox(height: 3),
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: values[i] / maxV),
                      duration: Duration(milliseconds: 500 + i * 80),
                      curve: Curves.easeOutCubic,
                      builder: (_, v, __) => Container(
                        height: max(3.0, 80 * v),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(2),
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [Sys.accent.withAlpha(90), Sys.accent],
                          ),
                          boxShadow: [BoxShadow(color: Sys.accent.withAlpha(90), blurRadius: 8)],
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(labels[i], style: const TextStyle(color: Sys.textDim, fontSize: 10)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

Future<bool> confirmDialog(BuildContext context, String title, String body, {Color color = Sys.red}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Sys.panel,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4),
        side: BorderSide(color: color.withAlpha(160)),
      ),
      title: Text(title, style: Sys.header(color, 15)),
      content: Text(body, style: const TextStyle(color: Sys.text)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Vazgeç', style: TextStyle(color: Sys.textDim))),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text('Evet', style: TextStyle(color: color, fontWeight: FontWeight.w800)),
        ),
      ],
    ),
  );
  return r ?? false;
}

void sysToast(BuildContext context, String msg) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(msg), duration: const Duration(milliseconds: 1800)));
}
