import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../theme.dart';

final _rnd = Random();

void haptic([bool heavy = false]) {
  if (heavy) {
    HapticFeedback.heavyImpact();
  } else {
    HapticFeedback.lightImpact();
  }
}

// ═════════════════════════ Yüzen parçacık arka planı ═════════════════════════

class _P {
  final double x, y, speed, size, phase;
  _P(this.x, this.y, this.speed, this.size, this.phase);
}

class ParticleField extends StatefulWidget {
  final int count;
  const ParticleField({super.key, this.count = 34});

  @override
  State<ParticleField> createState() => _ParticleFieldState();
}

class _ParticleFieldState extends State<ParticleField> with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _time = ValueNotifier<double>(0);
  late final List<_P> _ps;

  @override
  void initState() {
    super.initState();
    _ps = List.generate(
      widget.count,
      (_) => _P(
        _rnd.nextDouble(),
        _rnd.nextDouble(),
        0.008 + _rnd.nextDouble() * 0.025,
        0.8 + _rnd.nextDouble() * 2.0,
        _rnd.nextDouble() * pi * 2,
      ),
    );
    _ticker = createTicker((e) => _time.value = e.inMicroseconds / 1e6)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(size: Size.infinite, painter: _FieldPainter(_ps, _time)),
      ),
    );
  }
}

class _FieldPainter extends CustomPainter {
  final List<_P> ps;
  final ValueNotifier<double> time;
  _FieldPainter(this.ps, this.time) : super(repaint: time);

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    final c = Sys.accent;
    final paint = Paint();
    for (final p in ps) {
      final y = (p.y - t * p.speed) % 1.0;
      final x = p.x + sin(t * 0.4 + p.phase) * 0.025;
      final flicker = 0.5 + 0.5 * sin(t * 1.7 + p.phase * 3);
      final fade = y < 0.15 ? y / 0.15 : 1.0;
      final a = (fade * (0.25 + 0.6 * flicker) * 255).clamp(0, 255).toInt();
      final o = Offset(x * size.width, y * size.height);
      paint.color = c.withAlpha(a ~/ 5);
      canvas.drawCircle(o, p.size * 3.5, paint);
      paint.color = c.withAlpha(a);
      canvas.drawCircle(o, p.size, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _FieldPainter old) => false;
}

// ═════════════════════════ Dokunma patlaması (+XP) ═════════════════════════

void showBurst(BuildContext context, Offset center, Color color, {String? text, bool big = false}) {
  final overlay = Overlay.of(context, rootOverlay: true);
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _Burst(
      center: center,
      color: color,
      text: text,
      big: big,
      onDone: () => entry.remove(),
    ),
  );
  overlay.insert(entry);
}

class _Burst extends StatefulWidget {
  final Offset center;
  final Color color;
  final String? text;
  final bool big;
  final VoidCallback onDone;
  const _Burst({required this.center, required this.color, this.text, required this.big, required this.onDone});

  @override
  State<_Burst> createState() => _BurstState();
}

class _BurstState extends State<_Burst> with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final List<double> _angles;
  late final List<double> _dist;

  @override
  void initState() {
    super.initState();
    final n = widget.big ? 26 : 16;
    _angles = List.generate(n, (i) => i * 2 * pi / n + _rnd.nextDouble() * 0.4);
    _dist = List.generate(n, (_) => 0.6 + _rnd.nextDouble() * 0.6);
    _c = AnimationController(vsync: this, duration: Duration(milliseconds: widget.big ? 1300 : 1000))
      ..forward().whenComplete(widget.onDone);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) {
          final v = _c.value;
          final textOpacity = v < 0.6 ? 1.0 : (1 - (v - 0.6) / 0.4);
          return Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _BurstPainter(widget.center, widget.color, v, _angles, _dist, widget.big ? 130 : 75),
                ),
              ),
              if (widget.text != null)
                Positioned(
                  left: widget.center.dx - 100,
                  top: widget.center.dy - 34 - 60 * Curves.easeOut.transform(v),
                  width: 200,
                  child: Opacity(
                    opacity: textOpacity.clamp(0.0, 1.0).toDouble(),
                    child: Text(
                      widget.text!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: widget.big ? 26 : 19,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                        decoration: TextDecoration.none,
                        shadows: Sys.glow(widget.color, 10),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _BurstPainter extends CustomPainter {
  final Offset c;
  final Color color;
  final double v;
  final List<double> angles;
  final List<double> dist;
  final double radius;
  _BurstPainter(this.c, this.color, this.v, this.angles, this.dist, this.radius);

  @override
  void paint(Canvas canvas, Size size) {
    final e = Curves.easeOutCubic.transform(v);
    final alpha = ((1 - v) * 255).clamp(0, 255).toInt();
    // genişleyen halka
    canvas.drawCircle(
      c,
      radius * 0.9 * e,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3 * (1 - v) + 0.5
        ..color = color.withAlpha(alpha),
    );
    // merkez parlaması
    if (v < 0.3) {
      canvas.drawCircle(c, 22 * (1 - v / 0.3), Paint()..color = Colors.white.withAlpha(((1 - v / 0.3) * 200).toInt()));
    }
    // kıvılcımlar
    final p = Paint()..strokeCap = StrokeCap.round;
    for (var i = 0; i < angles.length; i++) {
      final d = radius * dist[i] * e;
      final dir = Offset(cos(angles[i]), sin(angles[i]));
      final head = c + dir * d;
      final tail = c + dir * max(0.0, d - 14 * (1 - v));
      p
        ..color = color.withAlpha(alpha)
        ..strokeWidth = 3 * (1 - v) + 0.5;
      canvas.drawLine(tail, head, p);
    }
  }

  @override
  bool shouldRepaint(covariant _BurstPainter old) => true;
}

// ═════════════════════════ Nabız gibi parlayan sarmalayıcı ═════════════════════════

class PulseGlow extends StatefulWidget {
  final Widget child;
  final Color color;
  final double radius;
  final bool enabled;
  const PulseGlow({super.key, required this.child, required this.color, this.radius = 4, this.enabled = true});

  @override
  State<PulseGlow> createState() => _PulseGlowState();
}

class _PulseGlowState extends State<PulseGlow> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (_, child) => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.radius),
          boxShadow: [
            BoxShadow(
              color: widget.color.withAlpha((40 + 110 * _c.value).toInt()),
              blurRadius: 8 + 16 * _c.value,
              spreadRadius: 1 + 2 * _c.value,
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}

// ═════════════════════════ Daktilo yazısı ═════════════════════════

class TypewriterText extends StatefulWidget {
  final String text;
  final TextStyle style;
  final TextAlign align;
  final int msPerChar;
  const TypewriterText(this.text,
      {super.key, required this.style, this.align = TextAlign.start, this.msPerChar = 28});

  @override
  State<TypewriterText> createState() => _TypewriterTextState();
}

class _TypewriterTextState extends State<TypewriterText> with SingleTickerProviderStateMixin {
  late AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: _dur())..forward();
  }

  Duration _dur() => Duration(milliseconds: max(1, widget.text.length * widget.msPerChar));

  @override
  void didUpdateWidget(covariant TypewriterText old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text) {
      _c.duration = _dur();
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) {
        final n = (widget.text.length * _c.value).round();
        final cursor = _c.value < 1 ? '▌' : '';
        return Text('${widget.text.substring(0, n)}$cursor', style: widget.style, textAlign: widget.align);
      },
    );
  }
}

// ═════════════════════════ Sarsıntı ═════════════════════════

class Shake extends StatefulWidget {
  final Widget child;
  final double strength;
  const Shake({super.key, required this.child, this.strength = 10});

  @override
  State<Shake> createState() => _ShakeState();
}

class _ShakeState extends State<Shake> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 550))..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (_, child) {
        final dx = sin(_c.value * pi * 8) * widget.strength * (1 - _c.value);
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
    );
  }
}

// ═════════════════════════ Dönen ışık huzmeleri ═════════════════════════

class LightRays extends StatefulWidget {
  final Color color;
  final double size;
  const LightRays({super.key, required this.color, this.size = 300});

  @override
  State<LightRays> createState() => _LightRaysState();
}

class _LightRaysState extends State<LightRays> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 14))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, __) => CustomPaint(painter: _RaysPainter(widget.color, _c.value * 2 * pi)),
        ),
      ),
    );
  }
}

class _RaysPainter extends CustomPainter {
  final Color color;
  final double rot;
  _RaysPainter(this.color, this.rot);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(colors: [color.withAlpha(110), color.withAlpha(0)])
            .createShader(Rect.fromCircle(center: c, radius: r)),
    );
    const n = 14;
    final p = Paint()
      ..shader = RadialGradient(colors: [color.withAlpha(120), color.withAlpha(0)])
          .createShader(Rect.fromCircle(center: c, radius: r));
    for (var i = 0; i < n; i++) {
      final a = rot + i * 2 * pi / n;
      final path = Path()
        ..moveTo(c.dx, c.dy)
        ..lineTo(c.dx + cos(a - 0.08) * r, c.dy + sin(a - 0.08) * r)
        ..lineTo(c.dx + cos(a + 0.08) * r, c.dy + sin(a + 0.08) * r)
        ..close();
      canvas.drawPath(path, p);
    }
  }

  @override
  bool shouldRepaint(covariant _RaysPainter old) => old.rot != rot || old.color != color;
}

// ═════════════════════════ Sandık çizimi ═════════════════════════

class ChestPainter extends CustomPainter {
  final Color color;
  final double lid; // 0 kapalı, 1 açık
  final double glow; // 0..1
  ChestPainter(this.color, {this.lid = 0, this.glow = 0.3});

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final body = RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.1, h * 0.45, w * 0.8, h * 0.45), Radius.circular(w * 0.05));
    // aura
    canvas.drawCircle(
      Offset(w / 2, h * 0.6),
      w * (0.55 + 0.15 * glow),
      Paint()
        ..shader = RadialGradient(colors: [color.withAlpha((60 + 120 * glow).toInt()), color.withAlpha(0)])
            .createShader(Rect.fromCircle(center: Offset(w / 2, h * 0.6), radius: w * 0.7)),
    );
    // içten ışık (kapak açılınca)
    if (lid > 0) {
      final beam = Path()
        ..moveTo(w * 0.2, h * 0.47)
        ..lineTo(w * 0.8, h * 0.47)
        ..lineTo(w * 1.0, -h * 0.2)
        ..lineTo(0, -h * 0.2)
        ..close();
      canvas.drawPath(
        beam,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [Colors.white.withAlpha((200 * lid).toInt()), color.withAlpha(0)],
          ).createShader(Rect.fromLTWH(0, -h * 0.2, w, h * 0.7)),
      );
    }
    final fill = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color.lerp(color, Colors.black, 0.35)!, Color.lerp(color, Colors.black, 0.75)!],
      ).createShader(body.outerRect);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.025
      ..color = color;
    canvas.drawRRect(body, fill);
    canvas.drawRRect(body, stroke);
    // metal bantlar
    final band = Paint()..color = color.withAlpha(200);
    canvas.drawRect(Rect.fromLTWH(w * 0.22, h * 0.45, w * 0.06, h * 0.45), band);
    canvas.drawRect(Rect.fromLTWH(w * 0.72, h * 0.45, w * 0.06, h * 0.45), band);

    // kapak
    canvas.save();
    canvas.translate(w * 0.5, h * 0.45);
    canvas.rotate(-lid * 0.9);
    canvas.translate(-w * 0.5, -h * 0.45);
    final lidRect = RRect.fromRectAndCorners(
      Rect.fromLTWH(w * 0.08, h * 0.22, w * 0.84, h * 0.24),
      topLeft: Radius.circular(w * 0.2),
      topRight: Radius.circular(w * 0.2),
      bottomLeft: Radius.circular(w * 0.02),
      bottomRight: Radius.circular(w * 0.02),
    );
    canvas.drawRRect(
      lidRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color.lerp(color, Colors.white, 0.15)!, Color.lerp(color, Colors.black, 0.45)!],
        ).createShader(lidRect.outerRect),
    );
    canvas.drawRRect(lidRect, stroke);
    canvas.drawRect(Rect.fromLTWH(w * 0.22, h * 0.22, w * 0.06, h * 0.24), band);
    canvas.drawRect(Rect.fromLTWH(w * 0.72, h * 0.22, w * 0.06, h * 0.24), band);
    canvas.restore();

    // kilit
    if (lid < 0.1) {
      final lock = Offset(w * 0.5, h * 0.47);
      canvas.drawCircle(lock, w * 0.07, Paint()..color = Colors.white);
      canvas.drawCircle(lock, w * 0.07, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = color);
      canvas.drawCircle(lock, w * 0.022, Paint()..color = Color.lerp(color, Colors.black, 0.6)!);
    }
  }

  @override
  bool shouldRepaint(covariant ChestPainter old) => old.lid != lid || old.glow != glow || old.color != color;
}

/// Küçük, sabit sandık ikonu
class ChestIcon extends StatelessWidget {
  final Rarity rarity;
  final double size;
  const ChestIcon(this.rarity, {super.key, this.size = 48});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: ChestPainter(rarity.color)),
    );
  }
}
