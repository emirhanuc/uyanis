import 'package:flutter/material.dart';

/// Tüm sayfa geçişleri: hafif büyüyerek beliren "sistem penceresi"
class SysPageTransitionsBuilder extends PageTransitionsBuilder {
  const SysPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final a = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
    final out = CurvedAnimation(parent: secondaryAnimation, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: Tween(begin: 1.0, end: 0.6).animate(out),
      child: FadeTransition(
        opacity: a,
        child: ScaleTransition(
          scale: Tween(begin: 0.94, end: 1.0).animate(a),
          child: SlideTransition(
            position: Tween(begin: const Offset(0, 0.03), end: Offset.zero).animate(a),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Listede sırayla beliren öğeler (sadece ilk gösterimde)
class Appear extends StatefulWidget {
  final int index;
  final Widget child;
  const Appear({super.key, required this.index, required this.child});

  @override
  State<Appear> createState() => _AppearState();
}

class _AppearState extends State<Appear> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 520));

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: 40 + 70 * widget.index.clamp(0, 10).toInt()), () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: a,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, 0.08), end: Offset.zero).animate(a),
        child: widget.child,
      ),
    );
  }
}

/// Sekme değişince içerik yumuşakça belirir
class FadeIndexedStack extends StatefulWidget {
  final int index;
  final List<Widget> children;
  const FadeIndexedStack({super.key, required this.index, required this.children});

  @override
  State<FadeIndexedStack> createState() => _FadeIndexedStackState();
}

class _FadeIndexedStackState extends State<FadeIndexedStack> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 320), value: 1);

  @override
  void didUpdateWidget(covariant FadeIndexedStack old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: a,
      child: ScaleTransition(
        scale: Tween(begin: 0.985, end: 1.0).animate(a),
        child: IndexedStack(
          index: widget.index,
          children: [
            for (var i = 0; i < widget.children.length; i++)
              TickerMode(enabled: i == widget.index, child: widget.children[i]),
          ],
        ),
      ),
    );
  }
}

/// Hasar alınca sarsılan sarmalayıcı: [trigger] değiştikçe sarsılır.
class HitShake extends StatefulWidget {
  final Object trigger;
  final Widget child;
  final double strength;
  const HitShake({super.key, required this.trigger, required this.child, this.strength = 10});

  @override
  State<HitShake> createState() => _HitShakeState();
}

class _HitShakeState extends State<HitShake> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 480));

  @override
  void didUpdateWidget(covariant HitShake old) {
    super.didUpdateWidget(old);
    if (old.trigger != widget.trigger) _c.forward(from: 0);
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
      child: widget.child,
      builder: (_, child) {
        final v = _c.value;
        final dx = v == 0 || v == 1 ? 0.0 : (v * 37).remainder(2) < 1 ? widget.strength * (1 - v) : -widget.strength * (1 - v);
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
    );
  }
}

/// Liste elemanlarını sırayla beliren hale getirir
List<Widget> appearAll(List<Widget> items) => [
      for (var i = 0; i < items.length; i++) Appear(index: i, child: items[i]),
    ];
