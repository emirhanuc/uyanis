import 'dart:math';

import 'package:flutter/material.dart';

import '../theme.dart';

enum Scene { sky, gate, dungeon, arena, citadel }

/// Animasyonlu, kodla çizilmiş sahne. [tint] sahnenin vurgu rengi.
class SceneView extends StatefulWidget {
  final Scene scene;
  final Color? tint;
  const SceneView(this.scene, {super.key, this.tint});

  @override
  State<SceneView> createState() => _SceneViewState();
}

class _SceneViewState extends State<SceneView> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 20))
    ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) {
          final t = _c.value * 2 * pi;
          final tint = widget.tint ?? Sys.accent;
          final CustomPainter p = switch (widget.scene) {
            Scene.sky => _SkyPainter(t, tint, DateTime.now().hour),
            Scene.gate => _GatePainter(t, tint),
            Scene.dungeon => _DungeonPainter(t, tint),
            Scene.arena => _ArenaPainter(t, tint),
            Scene.citadel => _CitadelPainter(t, tint),
          };
          return CustomPaint(painter: p, size: Size.infinite);
        },
      ),
    );
  }
}

/// Üstte sahne, altta karartma, üzerinde içerik
class SceneHeader extends StatelessWidget {
  final Scene scene;
  final double height;
  final Widget? child;
  final Color? tint;
  const SceneHeader({super.key, required this.scene, this.height = 180, this.child, this.tint});

  @override
  Widget build(BuildContext context) {
    final c = tint ?? Sys.accent;
    return Container(
      height: height,
      margin: const EdgeInsets.symmetric(vertical: 7),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: c.withAlpha(120)),
        boxShadow: [BoxShadow(color: c.withAlpha(45), blurRadius: 18)],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Stack(
          fit: StackFit.expand,
          children: [
            SceneView(scene, tint: tint),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x00000000), Color(0x00000000), Color(0xCC04060C)],
                  stops: [0, 0.45, 1],
                ),
              ),
            ),
            if (child != null) child!,
          ],
        ),
      ),
    );
  }
}

// ───────────────────────── yardımcılar ─────────────────────────

double _ridge(double x, int seed, double amp) {
  return sin(x * 2.1 + seed) * amp * 0.5 + sin(x * 5.3 + seed * 2.3) * amp * 0.25 + sin(x * 11.7 + seed * 0.7) * amp * 0.12;
}

void _mountains(Canvas c, Size s, double baseY, double amp, int seed, Color color, {Color? rim, double shift = 0}) {
  final path = Path()..moveTo(0, s.height);
  const steps = 48;
  for (var i = 0; i <= steps; i++) {
    final x = i / steps;
    final y = baseY - _ridge(x * 3 + shift, seed, amp) - amp * 0.4;
    path.lineTo(x * s.width, y);
  }
  path
    ..lineTo(s.width, s.height)
    ..close();
  c.drawPath(path, Paint()..color = color);
  if (rim != null) {
    final edge = Path();
    for (var i = 0; i <= steps; i++) {
      final x = i / steps;
      final y = baseY - _ridge(x * 3 + shift, seed, amp) - amp * 0.4;
      if (i == 0) {
        edge.moveTo(0, y);
      } else {
        edge.lineTo(x * s.width, y);
      }
    }
    c.drawPath(
      edge,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = rim
        ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 2),
    );
  }
}

void _stars(Canvas c, Size s, double t, double alpha, {int n = 60, double maxY = 0.6}) {
  final rnd = Random(7);
  final p = Paint();
  for (var i = 0; i < n; i++) {
    final x = rnd.nextDouble() * s.width;
    final y = rnd.nextDouble() * s.height * maxY;
    final tw = 0.5 + 0.5 * sin(t * 3 + i * 1.3);
    p.color = Colors.white.withAlpha((alpha * (80 + 150 * tw)).toInt().clamp(0, 255).toInt());
    c.drawCircle(Offset(x, y), 0.6 + rnd.nextDouble() * 1.1, p);
  }
}

void _embers(Canvas c, Size s, double t, Color color, {int n = 26}) {
  final rnd = Random(3);
  final p = Paint();
  for (var i = 0; i < n; i++) {
    final x0 = rnd.nextDouble();
    final sp = 0.3 + rnd.nextDouble() * 0.7;
    final y = (1 - ((t / (2 * pi)) * sp * 3 + rnd.nextDouble()) % 1.0) * s.height;
    final x = (x0 + sin(t * 2 + i) * 0.02) * s.width;
    final a = (y / s.height).clamp(0.0, 1.0).toDouble();
    p.color = color.withAlpha((a * 220).toInt());
    c.drawCircle(Offset(x, y), 1 + rnd.nextDouble() * 1.6, p);
  }
}

// ═════════════════════════ GÖKYÜZÜ (saate göre) ═════════════════════════

class _SkyPainter extends CustomPainter {
  final double t;
  final Color tint;
  final int hour;
  _SkyPainter(this.t, this.tint, this.hour);

  @override
  void paint(Canvas c, Size s) {
    final night = hour < 5 || hour >= 21;
    final dawn = hour >= 5 && hour < 9;
    final dusk = hour >= 17 && hour < 21;
    final List<Color> sky = night
        ? const [Color(0xFF02040C), Color(0xFF0A1430), Color(0xFF14204A)]
        : dawn
            ? const [Color(0xFF1B1238), Color(0xFF8A3B5A), Color(0xFFF29A5B)]
            : dusk
                ? const [Color(0xFF120A26), Color(0xFF6A2655), Color(0xFFF07A45)]
                : const [Color(0xFF0B2347), Color(0xFF1F5A9A), Color(0xFF5FA3DE)];
    c.drawRect(
      Offset.zero & s,
      Paint()
        ..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: sky)
            .createShader(Offset.zero & s),
    );
    if (night || dusk) _stars(c, s, t, night ? 1 : 0.4);

    // güneş / ay
    final orbX = s.width * (night ? 0.78 : (dawn ? 0.25 : (dusk ? 0.75 : 0.6)));
    final orbY = s.height * (night ? 0.25 : (dawn || dusk ? 0.55 : 0.22));
    final orbC = night ? const Color(0xFFE8EEFF) : (dawn || dusk ? const Color(0xFFFFC27A) : const Color(0xFFFFF2C4));
    final r = s.height * (night ? 0.1 : 0.13);
    c.drawCircle(
      Offset(orbX, orbY),
      r * 3.2,
      Paint()
        ..shader = RadialGradient(colors: [orbC.withAlpha(120), orbC.withAlpha(0)])
            .createShader(Rect.fromCircle(center: Offset(orbX, orbY), radius: r * 3.2)),
    );
    c.drawCircle(Offset(orbX, orbY), r, Paint()..color = orbC);
    if (night) {
      c.drawCircle(Offset(orbX + r * 0.4, orbY - r * 0.2), r * 0.85, Paint()..color = sky[1]);
    }

    // bulutlar
    final cloud = Paint()..color = Colors.white.withAlpha(night ? 14 : 40);
    for (var i = 0; i < 4; i++) {
      final x = ((t / (2 * pi) * (0.3 + i * 0.1) + i * 0.27) % 1.3 - 0.15) * s.width;
      final y = s.height * (0.15 + i * 0.09);
      c.drawOval(Rect.fromCenter(center: Offset(x, y), width: s.width * 0.28, height: s.height * 0.06), cloud);
      c.drawOval(Rect.fromCenter(center: Offset(x + s.width * 0.06, y - s.height * 0.03), width: s.width * 0.16, height: s.height * 0.06), cloud);
    }

    final drift = t * 0.05;
    _mountains(c, s, s.height * 0.72, s.height * 0.22, 1, Color.lerp(sky[1], Colors.black, 0.45)!, shift: drift * 0.3);
    _mountains(c, s, s.height * 0.86, s.height * 0.2, 4, Color.lerp(sky[0], Colors.black, 0.55)!, shift: drift * 0.6);
    _mountains(c, s, s.height * 1.0, s.height * 0.18, 9, const Color(0xFF03050B), rim: tint.withAlpha(170), shift: drift);
  }

  @override
  bool shouldRepaint(covariant _SkyPainter old) => true;
}

// ═════════════════════════ KAPI / PORTAL ═════════════════════════

class _GatePainter extends CustomPainter {
  final double t;
  final Color tint;
  _GatePainter(this.t, this.tint);

  @override
  void paint(Canvas c, Size s) {
    c.drawRect(
      Offset.zero & s,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, -0.1),
          radius: 1.0,
          colors: [Color.lerp(tint, Colors.black, 0.75)!, const Color(0xFF020308)],
        ).createShader(Offset.zero & s),
    );
    _stars(c, s, t, 0.6, n: 40, maxY: 1);
    final center = Offset(s.width / 2, s.height * 0.48);
    final rx = min(s.width * 0.3, s.height * 0.42);
    final ry = rx * 1.25;

    // iç parıltı
    c.drawOval(
      Rect.fromCenter(center: center, width: rx * 2.2, height: ry * 2.2),
      Paint()
        ..shader = RadialGradient(colors: [Colors.white.withAlpha(200), tint.withAlpha(160), tint.withAlpha(0)], stops: const [0, 0.35, 1])
            .createShader(Rect.fromCenter(center: center, width: rx * 2.2, height: ry * 2.2)),
    );

    // dönen halkalar
    for (var i = 0; i < 5; i++) {
      final k = 1 - i * 0.13;
      final rect = Rect.fromCenter(center: center, width: rx * 2 * k, height: ry * 2 * k);
      final start = t * (i.isEven ? 1 : -1) * (1 + i * 0.3);
      c.drawArc(
        rect,
        start,
        pi * (0.9 + 0.2 * i),
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5 - i * 0.3
          ..strokeCap = StrokeCap.round
          ..color = (i.isEven ? tint : Colors.white).withAlpha(220 - i * 30)
          ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 3),
      );
    }

    // içe çekilen parçacıklar
    final rnd = Random(11);
    final pp = Paint();
    for (var i = 0; i < 40; i++) {
      final a0 = rnd.nextDouble() * 2 * pi;
      final ph = (t / (2 * pi) * 2 + rnd.nextDouble()) % 1.0;
      final dist = (1 - ph) * rx * 1.9;
      final a = a0 + ph * 2.5;
      final p = center + Offset(cos(a) * dist, sin(a) * dist * 1.2);
      pp.color = tint.withAlpha((ph * 230).toInt());
      c.drawCircle(p, 1.2 + ph * 1.5, pp);
    }

    // zemin yansıması
    c.drawOval(
      Rect.fromCenter(center: Offset(center.dx, s.height * 0.97), width: rx * 2.6, height: s.height * 0.08),
      Paint()
        ..shader = RadialGradient(colors: [tint.withAlpha(120), tint.withAlpha(0)])
            .createShader(Rect.fromCenter(center: Offset(center.dx, s.height * 0.97), width: rx * 2.6, height: s.height * 0.08)),
    );
  }

  @override
  bool shouldRepaint(covariant _GatePainter old) => true;
}

// ═════════════════════════ ZİNDAN ═════════════════════════

class _DungeonPainter extends CustomPainter {
  final double t;
  final Color tint;
  _DungeonPainter(this.t, this.tint);

  @override
  void paint(Canvas c, Size s) {
    final w = s.width, h = s.height;
    c.drawRect(Offset.zero & s, Paint()..color = const Color(0xFF05070C));
    // koridor sonu ışığı
    final end = Offset(w / 2, h * 0.5);
    c.drawCircle(
      end,
      h * 0.6,
      Paint()
        ..shader = RadialGradient(colors: [tint.withAlpha(130), tint.withAlpha(0)])
            .createShader(Rect.fromCircle(center: end, radius: h * 0.6)),
    );
    // zemin perspektif çizgileri
    final line = Paint()
      ..color = tint.withAlpha(40)
      ..strokeWidth = 1;
    for (var i = -6; i <= 6; i++) {
      c.drawLine(Offset(w / 2 + i * w * 0.012, h * 0.62), Offset(w / 2 + i * w * 0.18, h), line);
    }
    for (var i = 1; i <= 5; i++) {
      final y = h * 0.62 + (h * 0.38) * (i * i) / 25;
      c.drawLine(Offset(0, y), Offset(w, y), line);
    }
    // kemerler (derinlik)
    for (var k = 0; k < 4; k++) {
      final sc = 1 - k * 0.22;
      final aw = w * 0.62 * sc;
      final ah = h * 0.95 * sc;
      final left = w / 2 - aw / 2;
      final top = h * 0.62 - ah * 0.75;
      final arch = Path()
        ..moveTo(left, h * 0.62 + (h * 0.38) * sc)
        ..lineTo(left, top + aw * 0.5)
        ..arcToPoint(Offset(left + aw, top + aw * 0.5), radius: Radius.circular(aw / 2))
        ..lineTo(left + aw, h * 0.62 + (h * 0.38) * sc);
      c.drawPath(
        arch,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10 * sc
          ..color = Color.lerp(const Color(0xFF1A2030), Colors.black, k * 0.2)!,
      );
      c.drawPath(
        arch,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = tint.withAlpha(90 - k * 18),
      );
    }
    // meşaleler
    for (final dir in const [-1.0, 1.0]) {
      final base = Offset(w / 2 + dir * w * 0.31, h * 0.45);
      c.drawRect(Rect.fromCenter(center: base + Offset(0, h * 0.06), width: 4, height: h * 0.12),
          Paint()..color = const Color(0xFF3A2A1A));
      final fl = 0.8 + 0.2 * sin(t * 13 + dir) + 0.1 * sin(t * 29);
      c.drawCircle(
        base,
        h * 0.25,
        Paint()
          ..shader = RadialGradient(colors: [const Color(0xFFFFA040).withAlpha(110), const Color(0x00FF7A00)])
              .createShader(Rect.fromCircle(center: base, radius: h * 0.25)),
      );
      final flame = Path()
        ..moveTo(base.dx - 6, base.dy)
        ..quadraticBezierTo(base.dx - 7, base.dy - 14 * fl, base.dx + sin(t * 9) * 3, base.dy - 26 * fl)
        ..quadraticBezierTo(base.dx + 7, base.dy - 14 * fl, base.dx + 6, base.dy)
        ..close();
      c.drawPath(
        flame,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [Color(0xFFFFE08A), Color(0xFFFF7A1A), Color(0x00FF3A00)],
          ).createShader(Rect.fromLTWH(base.dx - 8, base.dy - 28, 16, 28)),
      );
    }
    _embers(c, s, t, const Color(0xFFFF9A40), n: 14);
  }

  @override
  bool shouldRepaint(covariant _DungeonPainter old) => true;
}

// ═════════════════════════ BOSS ARENASI ═════════════════════════

class _ArenaPainter extends CustomPainter {
  final double t;
  final Color tint;
  _ArenaPainter(this.t, this.tint);

  @override
  void paint(Canvas c, Size s) {
    final w = s.width, h = s.height;
    c.drawRect(
      Offset.zero & s,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [const Color(0xFF0A0206), Color.lerp(tint, Colors.black, 0.7)!],
        ).createShader(Offset.zero & s),
    );
    // kızıl ay
    final moon = Offset(w * 0.5, h * 0.34);
    final mr = h * 0.26;
    c.drawCircle(
      moon,
      mr * 2.2,
      Paint()
        ..shader = RadialGradient(colors: [tint.withAlpha(140), tint.withAlpha(0)])
            .createShader(Rect.fromCircle(center: moon, radius: mr * 2.2)),
    );
    c.drawCircle(moon, mr, Paint()..color = Color.lerp(tint, Colors.white, 0.15)!);
    c.drawCircle(moon + Offset(mr * 0.3, -mr * 0.2), mr * 0.18, Paint()..color = Color.lerp(tint, Colors.black, 0.2)!);
    c.drawCircle(moon + Offset(-mr * 0.35, mr * 0.3), mr * 0.12, Paint()..color = Color.lerp(tint, Colors.black, 0.25)!);

    // boss silüeti (nefes alan, boynuzlu)
    final b = 1 + 0.02 * sin(t * 2);
    final bx = w * 0.5, by = h * 0.98;
    final bw = h * 0.55 * b, bh = h * 0.62 * b;
    final boss = Path()
      ..moveTo(bx - bw * 0.7, by)
      ..quadraticBezierTo(bx - bw * 0.75, by - bh * 0.5, bx - bw * 0.35, by - bh * 0.7)
      ..lineTo(bx - bw * 0.42, by - bh * 1.05) // sol boynuz
      ..lineTo(bx - bw * 0.2, by - bh * 0.78)
      ..quadraticBezierTo(bx, by - bh * 0.9, bx + bw * 0.2, by - bh * 0.78)
      ..lineTo(bx + bw * 0.42, by - bh * 1.05) // sağ boynuz
      ..lineTo(bx + bw * 0.35, by - bh * 0.7)
      ..quadraticBezierTo(bx + bw * 0.75, by - bh * 0.5, bx + bw * 0.7, by)
      ..close();
    c.drawPath(boss, Paint()..color = const Color(0xFF050104));
    c.drawPath(
      boss,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = tint.withAlpha(200)
        ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 3),
    );
    // gözler
    final eyeA = (180 + 70 * sin(t * 3)).toInt().clamp(0, 255).toInt();
    for (final d in const [-1.0, 1.0]) {
      final e = Offset(bx + d * bw * 0.12, by - bh * 0.66);
      c.drawCircle(e, bw * 0.06, Paint()..color = tint.withAlpha(eyeA ~/ 2));
      c.drawOval(Rect.fromCenter(center: e, width: bw * 0.07, height: bw * 0.03), Paint()..color = Colors.white.withAlpha(eyeA));
    }
    // arena duvarları
    for (final d in const [-1.0, 1.0]) {
      final wall = Path()..moveTo(w / 2 + d * w * 0.5, h);
      for (var i = 0; i <= 6; i++) {
        final x = w / 2 + d * (w * 0.5 - i * w * 0.05);
        final y = h * (0.55 + i * 0.07) + (i.isEven ? -h * 0.05 : 0);
        wall.lineTo(x, y);
      }
      wall
        ..lineTo(w / 2 + d * w * 0.2, h)
        ..close();
      c.drawPath(wall, Paint()..color = const Color(0xFF0C0508));
    }
    _embers(c, s, t, Color.lerp(tint, Colors.orange, 0.4)!, n: 30);
  }

  @override
  bool shouldRepaint(covariant _ArenaPainter old) => true;
}

// ═════════════════════════ KALE ═════════════════════════

class _CitadelPainter extends CustomPainter {
  final double t;
  final Color tint;
  _CitadelPainter(this.t, this.tint);

  @override
  void paint(Canvas c, Size s) {
    final w = s.width, h = s.height;
    c.drawRect(
      Offset.zero & s,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [const Color(0xFF040712), Color.lerp(tint, const Color(0xFF040712), 0.6)!],
        ).createShader(Offset.zero & s),
    );
    _stars(c, s, t, 0.8, n: 45, maxY: 0.5);
    _mountains(c, s, h * 0.8, h * 0.16, 5, const Color(0xFF0A1020), shift: t * 0.02);

    final dark = Paint()..color = const Color(0xFF03050B);
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = tint.withAlpha(170)
      ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 2);
    // kuleler
    final towers = [(0.3, 0.42, 0.07), (0.5, 0.22, 0.1), (0.7, 0.38, 0.07), (0.4, 0.5, 0.06), (0.6, 0.48, 0.06)];
    final castle = Path();
    for (final tw in towers) {
      final x = w * tw.$1, top = h * tw.$2, tw2 = w * tw.$3;
      castle.addRect(Rect.fromLTRB(x - tw2 / 2, top, x + tw2 / 2, h));
      castle.addPolygon([Offset(x - tw2 * 0.7, top), Offset(x, top - tw2 * 1.3), Offset(x + tw2 * 0.7, top)], true);
    }
    castle.addRect(Rect.fromLTRB(w * 0.22, h * 0.62, w * 0.78, h));
    c.drawPath(castle, dark);
    c.drawPath(castle, rim);
    // pencereler
    final win = Paint()..color = Color.lerp(tint, Colors.white, 0.3)!.withAlpha((170 + 60 * sin(t * 4)).toInt().clamp(0, 255).toInt());
    for (final tw in towers) {
      final x = w * tw.$1, top = h * tw.$2;
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, top + h * 0.08), width: 4, height: 8), const Radius.circular(2)), win);
    }
    // bayrak
    final fx = w * 0.5, fy = h * 0.22 - w * 0.13;
    c.drawLine(Offset(fx, fy), Offset(fx, fy - h * 0.14), Paint()..color = const Color(0xFF8899AA)..strokeWidth = 1.5);
    final flag = Path()..moveTo(fx, fy - h * 0.14);
    for (var i = 0; i <= 10; i++) {
      final x = fx + i * w * 0.007;
      flag.lineTo(x, fy - h * 0.14 + sin(t * 6 + i * 0.6) * 2);
    }
    for (var i = 10; i >= 0; i--) {
      final x = fx + i * w * 0.007;
      flag.lineTo(x, fy - h * 0.08 + sin(t * 6 + i * 0.6) * 2);
    }
    flag.close();
    c.drawPath(flag, Paint()..color = tint);
    _embers(c, s, t, tint, n: 12);
  }

  @override
  bool shouldRepaint(covariant _CitadelPainter old) => true;
}
