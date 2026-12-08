import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../models.dart';
import '../theme.dart';

enum LayerStyle { dashed, solid, dotted }

class RadarLayer {
  final Map<Area, num> values; // 0..100
  final LayerStyle style;
  final Color color;
  final bool fill;
  const RadarLayer(this.values, this.style, this.color, {this.fill = false});
}

Path _dashed(Path src, double dash, double gap) {
  final out = Path();
  for (final ui.PathMetric m in src.computeMetrics()) {
    var d = 0.0;
    while (d < m.length) {
      final len = min(dash, m.length - d);
      out.addPath(m.extractPath(d, d + len), Offset.zero);
      d += dash + gap;
    }
  }
  return out;
}

/// Altıgen yaşam alanı radarı: kesikli = 1. gün, dolu = bugün, noktalı = hedef
class AreaRadar extends StatelessWidget {
  final List<RadarLayer> layers;
  final Area? highlight;
  final ValueChanged<Area>? onTapArea;
  const AreaRadar({super.key, required this.layers, this.highlight, this.onTapArea});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.05,
      child: TweenAnimationBuilder<double>(
        key: ValueKey(layers.map((l) => l.values.values.join(',')).join('|')),
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (_, t, __) => LayoutBuilder(
          builder: (ctx, c) {
            final size = Size(c.maxWidth, c.maxHeight);
            return Stack(
              children: [
                Positioned.fill(child: CustomPaint(painter: _AreaRadarPainter(layers, t))),
                for (var i = 0; i < Area.values.length; i++)
                  _label(size, i, Area.values[i]),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _label(Size size, int i, Area a) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = min(size.width, size.height) / 2 - 34;
    final ang = -pi / 2 + 2 * pi * i / Area.values.length;
    final p = center + Offset(cos(ang), sin(ang)) * (r + 22);
    final hi = highlight == a;
    return Positioned(
      left: p.dx - 45,
      top: p.dy - 20,
      width: 90,
      height: 40,
      child: GestureDetector(
        onTap: onTapArea == null ? null : () => onTapArea!(a),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(a.icon, size: 15, color: hi ? a.color : Sys.text),
            const SizedBox(height: 2),
            Text(a.label,
                style: TextStyle(
                  color: hi ? a.color : Sys.text,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                )),
          ],
        ),
      ),
    );
  }
}

class _AreaRadarPainter extends CustomPainter {
  final List<RadarLayer> layers;
  final double t;
  _AreaRadarPainter(this.layers, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 - 34;
    final n = Area.values.length;
    Offset pt(int i, double r) {
      final a = -pi / 2 + 2 * pi * i / n;
      return center + Offset(cos(a) * r, sin(a) * r);
    }

    final grid = Paint()
      ..color = Sys.text.withAlpha(28)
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

    for (final l in layers) {
      final path = Path();
      final pts = <Offset>[];
      for (var i = 0; i < n; i++) {
        final v = ((l.values[Area.values[i]] ?? 0).toDouble() / 100).clamp(0.04, 1.0).toDouble();
        final p = pt(i, radius * v * t);
        pts.add(p);
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      path.close();
      if (l.fill) {
        canvas.drawPath(path, Paint()..color = l.color.withAlpha(55));
      }
      final stroke = Paint()
        ..color = l.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = l.style == LayerStyle.solid ? 2.6 : 1.8
        ..strokeCap = StrokeCap.round;
      switch (l.style) {
        case LayerStyle.solid:
          canvas.drawPath(path, stroke..maskFilter = const MaskFilter.blur(BlurStyle.solid, 2));
          for (final p in pts) {
            canvas.drawCircle(p, 4.5, Paint()..color = l.color);
          }
        case LayerStyle.dashed:
          canvas.drawPath(_dashed(path, 7, 5), stroke..color = l.color.withAlpha(200));
        case LayerStyle.dotted:
          canvas.drawPath(_dashed(path, 2, 5), stroke..color = l.color.withAlpha(220));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _AreaRadarPainter old) => true;
}

/// Çizgi grafik (0..100 veya serbest aralık)
class LineChart extends StatelessWidget {
  final List<double> values;
  final Color color;
  final double height;
  final double? minY;
  final double? maxY;
  const LineChart({super.key, required this.values, required this.color, this.height = 120, this.minY, this.maxY});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 800),
        builder: (_, t, __) => CustomPaint(
          size: Size.infinite,
          painter: _LinePainter(values, color, t, minY, maxY),
        ),
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  final List<double> values;
  final Color color;
  final double t;
  final double? minY;
  final double? maxY;
  _LinePainter(this.values, this.color, this.t, this.minY, this.maxY);

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final lo = minY ?? values.reduce(min) - 5;
    final hi = maxY ?? values.reduce(max) + 5;
    final span = (hi - lo).abs() < 0.001 ? 1.0 : hi - lo;
    final grid = Paint()
      ..color = Sys.text.withAlpha(20)
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = size.height * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final n = values.length;
    Offset pt(int i) {
      final x = n == 1 ? size.width / 2 : size.width * i / (n - 1);
      final y = size.height - (values[i] - lo) / span * size.height * t;
      return Offset(x, y.clamp(0.0, size.height).toDouble());
    }

    final line = Path();
    final area = Path()..moveTo(pt(0).dx, size.height);
    for (var i = 0; i < n; i++) {
      final p = pt(i);
      if (i == 0) {
        line.moveTo(p.dx, p.dy);
      } else {
        line.lineTo(p.dx, p.dy);
      }
      area.lineTo(p.dx, p.dy);
    }
    area
      ..lineTo(pt(n - 1).dx, size.height)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withAlpha(90), color.withAlpha(0)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      line,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeJoin = StrokeJoin.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 2),
    );
    canvas.drawCircle(pt(n - 1), 5, Paint()..color = color);
    canvas.drawCircle(pt(n - 1), 10, Paint()..color = color.withAlpha(60));
  }

  @override
  bool shouldRepaint(covariant _LinePainter old) => true;
}

/// Büyük stat kartı (screenshot tarzı)
class StatCard extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  final int? delta;
  const StatCard({super.key, required this.label, required this.value, required this.color, this.delta});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      decoration: BoxDecoration(
        color: Sys.panelLight.withAlpha(200),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withAlpha(60)),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(color: Sys.textDim, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1)),
          const SizedBox(height: 4),
          TweenAnimationBuilder<double>(
            tween: Tween(end: value.toDouble()),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (_, v, __) => FittedBox(
              child: Text('${v.round()}',
                  style: TextStyle(color: color, fontSize: 26, fontWeight: FontWeight.w900, shadows: Sys.glow(color, 6))),
            ),
          ),
          if (delta != null && delta != 0)
            Text(delta! > 0 ? '+$delta' : '$delta',
                style: TextStyle(color: delta! > 0 ? Sys.green : Sys.red, fontSize: 10.5, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

/// "Bugün başlarsan  8 Ara ▶▶▶ 11 Şub" satırı
class DateJourney extends StatelessWidget {
  final DateTime start;
  final DateTime end;
  const DateJourney({super.key, required this.start, required this.end});

  String _f(DateTime d) => '${d.day} ${monthShort[d.month - 1]} ${d.year}';

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Sys.panelLight,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Sys.textDim.withAlpha(120)),
            ),
            child: Text(_f(start), style: const TextStyle(color: Sys.text, fontWeight: FontWeight.w800)),
          ),
        ),
        const _Arrows(),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Sys.accent.withAlpha(30),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Sys.accent),
              boxShadow: [BoxShadow(color: Sys.accent.withAlpha(70), blurRadius: 12)],
            ),
            child: Text(_f(end), style: TextStyle(color: Sys.accent, fontWeight: FontWeight.w900)),
          ),
        ),
      ],
    );
  }
}

class _Arrows extends StatefulWidget {
  const _Arrows();

  @override
  State<_Arrows> createState() => _ArrowsState();
}

class _ArrowsState extends State<_Arrows> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))
    ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 3; i++)
              Opacity(
                opacity: (0.3 + 0.7 * (1 - ((_c.value * 3 - i) % 3) / 3)).clamp(0.2, 1.0).toDouble(),
                child: Icon(Icons.play_arrow_rounded, color: Sys.text, size: i == 1 ? 26 : 20),
              ),
          ],
        ),
      ),
    );
  }
}

/// Seçici (Gün 1 / Bugün / Gün 66)
class SegmentToggle extends StatelessWidget {
  final List<String> items;
  final int index;
  final ValueChanged<int> onChanged;
  const SegmentToggle({super.key, required this.items, required this.index, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: Sys.panelLight, borderRadius: BorderRadius.circular(30)),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == index ? Sys.accent : Colors.transparent,
                    borderRadius: BorderRadius.circular(26),
                    boxShadow: i == index ? [BoxShadow(color: Sys.accent.withAlpha(90), blurRadius: 12)] : null,
                  ),
                  child: Text(items[i],
                      style: TextStyle(
                        color: i == index ? Sys.bg : Sys.text,
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                      )),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
