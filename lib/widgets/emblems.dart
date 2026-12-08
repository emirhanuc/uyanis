import 'dart:math';

import 'package:flutter/material.dart';

import '../content.dart';
import '../models.dart';

Path _hexPath(Offset c, double r) {
  final p = Path();
  for (var i = 0; i < 6; i++) {
    final a = -pi / 2 + i * pi / 3;
    final pt = c + Offset(cos(a) * r, sin(a) * r);
    if (i == 0) {
      p.moveTo(pt.dx, pt.dy);
    } else {
      p.lineTo(pt.dx, pt.dy);
    }
  }
  return p..close();
}

/// Altıgen yaşam alanı amblemi
class AreaEmblem extends StatelessWidget {
  final Area area;
  final double size;
  final bool glow;
  const AreaEmblem(this.area, {super.key, this.size = 44, this.glow = true});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _HexPainter(area.color, glow),
        child: Center(child: Icon(area.icon, color: Colors.white, size: size * 0.45)),
      ),
    );
  }
}

class _HexPainter extends CustomPainter {
  final Color c;
  final bool glow;
  _HexPainter(this.c, this.glow);

  @override
  void paint(Canvas canvas, Size s) {
    final center = s.center(Offset.zero);
    final r = s.width / 2;
    if (glow) {
      canvas.drawPath(_hexPath(center, r * 0.95), Paint()..color = c.withAlpha(120)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
    }
    canvas.drawPath(
      _hexPath(center, r * 0.92),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.lerp(c, Colors.white, 0.25)!, c, Color.lerp(c, Colors.black, 0.55)!],
        ).createShader(Offset.zero & s),
    );
    canvas.drawPath(
      _hexPath(center, r * 0.74),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Colors.white.withAlpha(90),
    );
    // parlama
    final shine = Path()
      ..moveTo(center.dx - r * 0.6, center.dy - r * 0.35)
      ..lineTo(center.dx, center.dy - r * 0.8)
      ..lineTo(center.dx + r * 0.25, center.dy - r * 0.65)
      ..lineTo(center.dx - r * 0.4, center.dy - r * 0.1)
      ..close();
    canvas.drawPath(shine, Paint()..color = Colors.white.withAlpha(45));
  }

  @override
  bool shouldRepaint(covariant _HexPainter old) => old.c != c || old.glow != glow;
}

/// Görev amblemi: kategori renginde elmas rozet
class QuestEmblem extends StatelessWidget {
  final String category;
  final double size;
  final bool done;
  final Area? area;
  const QuestEmblem({super.key, required this.category, this.size = 36, this.done = false, this.area});

  @override
  Widget build(BuildContext context) {
    final cat = categoryByName(category);
    final c = cat.name == 'Özel' && area != null ? area!.color : cat.color;
    final icon = cat.name == 'Özel' && area != null ? area!.icon : cat.icon;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.3),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: done
              ? [const Color(0xFF2B3A33), const Color(0xFF16221C)]
              : [Color.lerp(c, Colors.white, 0.15)!, Color.lerp(c, Colors.black, 0.5)!],
        ),
        border: Border.all(color: Colors.white.withAlpha(done ? 20 : 60)),
        boxShadow: done ? null : [BoxShadow(color: c.withAlpha(90), blurRadius: 10)],
      ),
      child: Icon(icon, color: done ? const Color(0xFF6FA88A) : Colors.white, size: size * 0.5),
    );
  }
}
