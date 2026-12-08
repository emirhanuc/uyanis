import 'dart:math';

import 'package:flutter/material.dart';

import '../models.dart';
import '../theme.dart';

/// Rütbeyle evrilen savaşçı figürü.
/// E: kapüşonlu silüet · D: omuzluk · C: kılıç · B: pelerin + parlayan gözler
/// A: enerji kanatları + alev aurası · S: taç + altın kılıç
class WarriorAvatar extends StatefulWidget {
  final Rank rank;
  final double size;
  final bool animate;
  final bool locked;
  const WarriorAvatar({super.key, required this.rank, this.size = 160, this.animate = true, this.locked = false});

  @override
  State<WarriorAvatar> createState() => _WarriorAvatarState();
}

class _WarriorAvatarState extends State<WarriorAvatar> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 6));

  @override
  void initState() {
    super.initState();
    if (widget.animate) _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size * 1.15,
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, __) => CustomPaint(
            painter: _WarriorPainter(widget.rank, _c.value * 2 * pi, Sys.accent, widget.locked),
          ),
        ),
      ),
    );
  }
}

class _WarriorPainter extends CustomPainter {
  final Rank rank;
  final double t;
  final Color accent;
  final bool locked;
  _WarriorPainter(this.rank, this.t, this.accent, this.locked);

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width;
    final h = s.height;
    final cx = w / 2;
    final lvl = rank.index; // 0..5
    final rc = locked ? const Color(0xFF3A4558) : (lvl >= 5 ? Sys.gold : (lvl >= 3 ? rank.color : accent));
    final breathe = sin(t * 2) * 0.012;
    final bob = sin(t) * h * 0.01;

    // ── zemin gölgesi ──
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, h * 0.95), width: w * 0.62, height: h * 0.06),
      Paint()..color = Colors.black.withAlpha(120),
    );
    if (!locked) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, h * 0.95), width: w * 0.8, height: h * 0.08),
        Paint()
          ..shader = RadialGradient(colors: [rc.withAlpha(110), rc.withAlpha(0)])
              .createShader(Rect.fromCenter(center: Offset(cx, h * 0.95), width: w * 0.8, height: h * 0.08)),
      );
    }

    // ── aura ──
    if (!locked) {
      final auraR = w * (0.42 + 0.05 * lvl / 5 + 0.015 * sin(t * 3));
      canvas.drawCircle(
        Offset(cx, h * 0.5),
        auraR,
        Paint()
          ..shader = RadialGradient(colors: [rc.withAlpha(40 + lvl * 18), rc.withAlpha(0)])
              .createShader(Rect.fromCircle(center: Offset(cx, h * 0.5), radius: auraR)),
      );
    }

    canvas.save();
    canvas.translate(0, bob);

    // ── A+: alev aurası ──
    if (lvl >= 4 && !locked) {
      final flame = Paint()..style = PaintingStyle.fill;
      for (var i = 0; i < 14; i++) {
        final a = -pi / 2 + (i - 6.5) * 0.24;
        final len = h * (0.18 + 0.07 * sin(t * 4 + i * 1.7));
        final base = Offset(cx + cos(a) * w * 0.2, h * 0.5 + sin(a) * h * 0.2);
        final tip = Offset(cx + cos(a) * (w * 0.2 + len), h * 0.5 + sin(a) * (h * 0.2 + len));
        final side = Offset(-sin(a), cos(a)) * (w * 0.03);
        final path = Path()
          ..moveTo(base.dx + side.dx, base.dy + side.dy)
          ..quadraticBezierTo(
              (base.dx + tip.dx) / 2 + side.dx * 2, (base.dy + tip.dy) / 2 + side.dy * 2, tip.dx, tip.dy)
          ..quadraticBezierTo(
              (base.dx + tip.dx) / 2 - side.dx * 2, (base.dy + tip.dy) / 2 - side.dy * 2, base.dx - side.dx, base.dy - side.dy)
          ..close();
        flame.shader = LinearGradient(
          colors: [rc.withAlpha(150), rc.withAlpha(0)],
        ).createShader(Rect.fromPoints(base, tip));
        canvas.drawPath(path, flame);
      }
    }

    // ── A+: enerji kanatları ──
    if (lvl >= 4 && !locked) {
      final wing = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      for (final dir in const [-1.0, 1.0]) {
        for (var i = 0; i < 5; i++) {
          final spread = 0.15 + i * 0.07 + 0.015 * sin(t * 2 + i);
          final path = Path()
            ..moveTo(cx + dir * w * 0.1, h * 0.36)
            ..quadraticBezierTo(
              cx + dir * w * (0.3 + i * 0.03),
              h * (0.12 + i * 0.02),
              cx + dir * w * (0.36 + spread),
              h * (0.3 + i * 0.07),
            );
          wing
            ..strokeWidth = w * 0.012
            ..color = rc.withAlpha(200 - i * 30)
            ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 2);
          canvas.drawPath(path, wing);
        }
      }
    }

    // ── B+: pelerin ──
    final bodyDark = locked ? const Color(0xFF1A2230) : const Color(0xFF0B1222);
    final bodyLight = locked ? const Color(0xFF252F40) : const Color(0xFF1E2C47);
    if (lvl >= 3 && !locked) {
      final wave = sin(t * 2) * w * 0.03;
      final cape = Path()
        ..moveTo(cx - w * 0.16, h * 0.34)
        ..quadraticBezierTo(cx - w * 0.32 - wave, h * 0.62, cx - w * 0.3 + wave, h * 0.9)
        ..quadraticBezierTo(cx, h * 0.86 + wave * 0.5, cx + w * 0.3 - wave, h * 0.9)
        ..quadraticBezierTo(cx + w * 0.32 + wave, h * 0.62, cx + w * 0.16, h * 0.34)
        ..close();
      canvas.drawPath(
        cape,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [const Color(0xFF140A1F), Color.lerp(rc, Colors.black, 0.6)!],
          ).createShader(Rect.fromLTWH(0, h * 0.3, w, h * 0.6)),
      );
      canvas.drawPath(
        cape,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = rc.withAlpha(150),
      );
    }

    canvas.save();
    canvas.translate(cx, h * 0.6);
    canvas.scale(1, 1 + breathe);
    canvas.translate(-cx, -h * 0.6);

    final bodyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [bodyLight, bodyDark],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.01
      ..color = rc.withAlpha(locked ? 80 : 190)
      ..maskFilter = locked ? null : const MaskFilter.blur(BlurStyle.solid, 1.5);

    // bacaklar
    final legs = Path()
      ..moveTo(cx - w * 0.11, h * 0.66)
      ..lineTo(cx - w * 0.13, h * 0.93)
      ..lineTo(cx - w * 0.03, h * 0.93)
      ..lineTo(cx, h * 0.72)
      ..lineTo(cx + w * 0.03, h * 0.93)
      ..lineTo(cx + w * 0.13, h * 0.93)
      ..lineTo(cx + w * 0.11, h * 0.66)
      ..close();
    canvas.drawPath(legs, bodyPaint);
    canvas.drawPath(legs, rim);

    // gövde (palto)
    final torso = Path()
      ..moveTo(cx - w * 0.13, h * 0.34)
      ..quadraticBezierTo(cx - w * 0.2, h * 0.5, cx - w * 0.17, h * 0.72)
      ..lineTo(cx + w * 0.17, h * 0.72)
      ..quadraticBezierTo(cx + w * 0.2, h * 0.5, cx + w * 0.13, h * 0.34)
      ..close();
    canvas.drawPath(torso, bodyPaint);
    canvas.drawPath(torso, rim);
    // kemer
    canvas.drawRect(
      Rect.fromLTWH(cx - w * 0.17, h * 0.6, w * 0.34, h * 0.025),
      Paint()..color = rc.withAlpha(locked ? 60 : 160),
    );
    // göğüs çizgisi
    canvas.drawLine(
      Offset(cx, h * 0.38),
      Offset(cx, h * 0.6),
      Paint()
        ..color = rc.withAlpha(locked ? 40 : 110)
        ..strokeWidth = 1.2,
    );

    // kollar
    for (final dir in const [-1.0, 1.0]) {
      final arm = Path()
        ..moveTo(cx + dir * w * 0.13, h * 0.35)
        ..quadraticBezierTo(cx + dir * w * 0.24, h * 0.45, cx + dir * w * 0.2, h * 0.6)
        ..lineTo(cx + dir * w * 0.15, h * 0.6)
        ..quadraticBezierTo(cx + dir * w * 0.17, h * 0.47, cx + dir * w * 0.1, h * 0.4)
        ..close();
      canvas.drawPath(arm, bodyPaint);
      canvas.drawPath(arm, rim);
    }

    // ── D+: omuzluklar ──
    if (lvl >= 1) {
      for (final dir in const [-1.0, 1.0]) {
        final p = Path()
          ..moveTo(cx + dir * w * 0.08, h * 0.33)
          ..quadraticBezierTo(cx + dir * w * 0.22, h * 0.29, cx + dir * w * 0.25, h * 0.4)
          ..quadraticBezierTo(cx + dir * w * 0.17, h * 0.37, cx + dir * w * 0.1, h * 0.38)
          ..close();
        canvas.drawPath(
          p,
          Paint()
            ..shader = LinearGradient(colors: [Color.lerp(rc, Colors.white, 0.2)!, Color.lerp(rc, Colors.black, 0.55)!])
                .createShader(Rect.fromLTWH(cx - w * 0.25, h * 0.29, w * 0.5, h * 0.11)),
        );
      }
    }

    // kapüşon
    final hood = Path()
      ..moveTo(cx, h * 0.12)
      ..quadraticBezierTo(cx + w * 0.15, h * 0.14, cx + w * 0.14, h * 0.3)
      ..quadraticBezierTo(cx + w * 0.12, h * 0.36, cx, h * 0.37)
      ..quadraticBezierTo(cx - w * 0.12, h * 0.36, cx - w * 0.14, h * 0.3)
      ..quadraticBezierTo(cx - w * 0.15, h * 0.14, cx, h * 0.12)
      ..close();
    canvas.drawPath(hood, bodyPaint);
    canvas.drawPath(hood, rim);
    // yüz boşluğu
    final face = Path()
      ..addOval(Rect.fromCenter(center: Offset(cx, h * 0.27), width: w * 0.16, height: h * 0.13));
    canvas.drawPath(face, Paint()..color = const Color(0xFF02040A));

    // gözler
    final eyeC = locked ? const Color(0xFF3A4558) : (lvl >= 3 ? rc : Colors.white);
    final blink = (sin(t * 3) > 0.97) ? 0.2 : 1.0;
    for (final dir in const [-1.0, 1.0]) {
      final eye = Rect.fromCenter(center: Offset(cx + dir * w * 0.035, h * 0.27), width: w * 0.04, height: h * 0.012 * blink);
      if (lvl >= 3 && !locked) {
        canvas.drawOval(eye.inflate(w * 0.02), Paint()..color = eyeC.withAlpha(90));
      }
      canvas.drawOval(eye, Paint()..color = eyeC);
    }

    canvas.restore(); // nefes

    // ── C+: kılıç ──
    if (lvl >= 2) {
      final swordC = lvl >= 5 ? Sys.gold : (locked ? const Color(0xFF3A4558) : rc);
      final sx = cx + w * 0.22;
      final glowP = Paint()
        ..color = swordC.withAlpha(locked ? 0 : 110)
        ..strokeWidth = w * 0.04
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
      canvas.drawLine(Offset(sx, h * 0.12), Offset(sx, h * 0.56), glowP);
      final blade = Path()
        ..moveTo(sx, h * 0.08)
        ..lineTo(sx + w * 0.018, h * 0.14)
        ..lineTo(sx + w * 0.014, h * 0.56)
        ..lineTo(sx - w * 0.014, h * 0.56)
        ..lineTo(sx - w * 0.018, h * 0.14)
        ..close();
      canvas.drawPath(
        blade,
        Paint()
          ..shader = LinearGradient(
            colors: [Colors.white, swordC, Color.lerp(swordC, Colors.black, 0.3)!],
          ).createShader(Rect.fromLTWH(sx - w * 0.02, h * 0.08, w * 0.04, h * 0.5)),
      );
      // balçak
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(sx, h * 0.57), width: w * 0.1, height: h * 0.018), const Radius.circular(2)),
        Paint()..color = locked ? const Color(0xFF2A3445) : Sys.gold,
      );
      canvas.drawRect(Rect.fromLTWH(sx - w * 0.01, h * 0.575, w * 0.02, h * 0.05), Paint()..color = const Color(0xFF2A1A10));
    }

    // ── S: taç ──
    if (lvl >= 5 && !locked) {
      final crown = Path()..moveTo(cx - w * 0.09, h * 0.12);
      for (var i = 0; i < 5; i++) {
        final x = cx - w * 0.09 + i * w * 0.045;
        crown
          ..lineTo(x + w * 0.0225, h * (i.isEven ? 0.03 : 0.06))
          ..lineTo(x + w * 0.045, h * 0.1);
      }
      crown
        ..lineTo(cx + w * 0.09, h * 0.13)
        ..lineTo(cx - w * 0.09, h * 0.13)
        ..close();
      canvas.drawPath(crown, Paint()..color = Sys.gold..maskFilter = const MaskFilter.blur(BlurStyle.solid, 3));
    }

    canvas.restore(); // bob

    // ── yörünge rünleri ──
    if (!locked) {
      final n = 3 + lvl;
      for (var i = 0; i < n; i++) {
        final a = t + i * 2 * pi / n;
        final p = Offset(cx + cos(a) * w * 0.38, h * 0.52 + sin(a) * h * 0.1);
        final front = sin(a) > 0;
        final sz = w * (front ? 0.022 : 0.014);
        final rune = Path()
          ..moveTo(p.dx, p.dy - sz)
          ..lineTo(p.dx + sz * 0.7, p.dy)
          ..lineTo(p.dx, p.dy + sz)
          ..lineTo(p.dx - sz * 0.7, p.dy)
          ..close();
        canvas.drawPath(rune, Paint()..color = rc.withAlpha(front ? 230 : 110));
      }
    }

    if (locked) {
      final tp = TextPainter(
        text: TextSpan(text: '?', style: TextStyle(color: Colors.white.withAlpha(140), fontSize: w * 0.3, fontWeight: FontWeight.w900)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(cx - tp.width / 2, h * 0.45 - tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _WarriorPainter old) =>
      old.t != t || old.rank != rank || old.accent != accent || old.locked != locked;
}

/// Rütbe evrim şeridi: E → S, kilitliler "?"
class RankEvolution extends StatelessWidget {
  final Rank current;
  const RankEvolution({super.key, required this.current});

  @override
  Widget build(BuildContext context) {
    const levels = [1, 10, 20, 35, 50, 70];
    return Row(
      children: [
        for (final r in Rank.values)
          Expanded(
            child: Column(
              children: [
                WarriorAvatar(rank: r, size: 46, animate: false, locked: r.index > current.index),
                const SizedBox(height: 2),
                Text(r.code,
                    style: TextStyle(
                        color: r.index <= current.index ? r.color : Sys.textDim,
                        fontWeight: FontWeight.w900,
                        fontSize: 12)),
                Text('Sv.${levels[r.index]}', style: const TextStyle(color: Sys.textDim, fontSize: 9)),
              ],
            ),
          ),
      ],
    );
  }
}
