import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../content.dart';
import '../game_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/effects.dart';
import '../widgets/motion.dart';
import '../widgets/scenes.dart';
import '../widgets/system_widgets.dart';

class BattleScreen extends StatefulWidget {
  const BattleScreen({super.key});

  @override
  State<BattleScreen> createState() => _BattleScreenState();
}

class _BattleScreenState extends State<BattleScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameState>();
    if (g.focus != null && _tab == 0 && g.activeBoss == null) _tab = 1;
    return SysScaffold(
      transparent: true,
      title: 'SAVAŞ',
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 0),
            child: Row(
              children: [
                Expanded(
                  child: SysPill('BOSS', icon: Icons.whatshot, color: Sys.red, selected: _tab == 0, onTap: () => setState(() => _tab = 0)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SysPill('ZİNDAN', icon: Icons.timer_outlined, selected: _tab == 1, onTap: () => setState(() => _tab = 1)),
                ),
              ],
            ),
          ),
          Expanded(child: FadeIndexedStack(index: _tab, children: const [BossView(), DungeonView()])),
        ],
      ),
    );
  }
}

// ═════════════════════════ BOSS ═════════════════════════

class BossView extends StatelessWidget {
  const BossView({super.key});

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameState>();
    final boss = g.activeBoss;
    final past = g.bosses.where((b) => b.status != 'active').toList().reversed.toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 30),
      children: [
        if (boss != null) _ActiveBoss(boss) else _summonPanel(context),
        if (past.isNotEmpty)
          SystemPanel(
            title: 'Savaş arşivi',
            icon: Icons.history,
            child: Column(
              children: [
                for (final b in past)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Icon(bossKinds[b.kind % bossKinds.length].icon,
                            color: b.status == 'defeated' ? Sys.gold : Sys.red, size: 20),
                        const SizedBox(width: 10),
                        Expanded(child: Text(b.name, style: const TextStyle(color: Sys.text, fontWeight: FontWeight.w700))),
                        Tag(b.status == 'defeated' ? 'YENİLDİ' : 'KAÇTI', b.status == 'defeated' ? Sys.gold : Sys.red),
                      ],
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _summonPanel(BuildContext context) {
    return SystemPanel(
      title: 'Boss kapısı',
      color: Sys.red,
      icon: Icons.door_sliding_outlined,
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
      child: Column(
        children: [
          SceneHeader(
            scene: Scene.arena,
            tint: Sys.red,
            height: 170,
            child: Align(
              alignment: const Alignment(0, 0.75),
              child: Text('ARENA BOŞ', style: Sys.display(Sys.red, 22)),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Ertelediğin büyük bir hedef mi var? Final haftası, proje teslimi, bir sınav...\n\n'
            'Onu boss olarak çağır. Süre dolmadan yeterince XP kazanırsan devrilir: EPİK ya da EFSANEVİ sandık düşer.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Sys.text, height: 1.45),
          ),
          const SizedBox(height: 18),
          SysButton('Boss çağır',
              icon: Icons.whatshot,
              color: Sys.red,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SummonBossScreen()))),
        ],
      ),
    );
  }
}

class _ActiveBoss extends StatelessWidget {
  final Boss b;
  const _ActiveBoss(this.b);

  @override
  Widget build(BuildContext context) {
    final g = context.read<GameState>();
    final kind = bossKinds[b.kind % bossKinds.length];
    final left = daysBetween(today(), parseKey(b.deadline));
    final c = b.phase >= 1 ? Sys.red : kind.color;
    final perDay = left <= 0 ? b.hp : (b.hp / (left + 1)).ceil();
    return SystemPanel(
      title: b.phase == 2 ? 'Son nefes' : (b.phase == 1 ? 'Öfke modu' : 'Aktif boss'),
      color: c,
      icon: Icons.whatshot,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HitShake(
            trigger: b.hp,
            child: SceneHeader(
            scene: Scene.arena,
            tint: c,
            height: 200,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(right: 12, top: 10, child: _DamageFloat(hp: b.hp)),
                Positioned(
                  left: 12,
                  top: 10,
                  child: PulseGlow(
                  color: c,
                  radius: 80,
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Sys.bg.withAlpha(200),
                      border: Border.all(color: c, width: 2),
                    ),
                    child: Icon(kind.icon, size: 30, color: c, shadows: Sys.glow(c, 18)),
                  ),
                  ),
                ),
              ],
            ),
          ),
          ),
          Text(b.name.toUpperCase(), textAlign: TextAlign.center, style: Sys.header(c, 22)),
          const SizedBox(height: 2),
          Text(kind.name, textAlign: TextAlign.center, style: const TextStyle(color: Sys.textDim, letterSpacing: 2, fontSize: 12)),
          if (b.note.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(b.note, textAlign: TextAlign.center, style: const TextStyle(color: Sys.textDim)),
          ],
          const SizedBox(height: 18),
          Row(
            children: [
              Text('HP', style: TextStyle(color: c, fontWeight: FontWeight.w900, letterSpacing: 2)),
              const Spacer(),
              TweenAnimationBuilder<double>(
                tween: Tween(end: b.hp.toDouble()),
                duration: const Duration(milliseconds: 800),
                builder: (_, v, __) => Text('${v.round()} / ${b.maxHp}',
                    style: const TextStyle(color: Sys.text, fontWeight: FontWeight.w800)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SysBar(value: b.hp / b.maxHp, color: c, height: 16),
          const SizedBox(height: 16),
          Row(
            children: [
              _info(Icons.hourglass_bottom, left <= 0 ? 'Son gün!' : '$left gün kaldı'),
              const Spacer(),
              _info(Icons.gps_fixed, 'Günde ~$perDay XP'),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _info(Icons.flash_on, 'Bugün: ${g.todayLog.xp} hasar'),
              const Spacer(),
              _info(Icons.card_giftcard, '${b.rewardXp} XP + ${b.maxHp >= 1500 ? 'Efsanevi' : 'Epik'}'),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            g.has('slayer')
                ? 'Boss Katili aktif: 1.5x hasar.${g.has('berserk') && b.phase >= 1 ? ' Öfke modu: 2x!' : ''}'
                : 'Kazandığın her XP bossa hasar verir. Görev yap, zindana gir, vur.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Sys.textDim, fontSize: 12, height: 1.4),
          ),
          const SizedBox(height: 10),
          Align(
            child: TextButton(
              onPressed: () async {
                final ok = await confirmDialog(context, 'Geri çekil?', 'Boss kaçmış sayılır.');
                if (ok) g.abandonBoss();
              },
              child: const Text('Geri çekil', style: TextStyle(color: Sys.textDim)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _info(IconData icon, String text) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Sys.textDim, size: 15),
          const SizedBox(width: 5),
          Text(text, style: const TextStyle(color: Sys.text, fontSize: 12.5)),
        ],
      );
}

class SummonBossScreen extends StatefulWidget {
  const SummonBossScreen({super.key});

  @override
  State<SummonBossScreen> createState() => _SummonBossScreenState();
}

class _SummonBossScreenState extends State<SummonBossScreen> {
  final _name = TextEditingController();
  final _note = TextEditingController();
  int _hp = 700;
  int _days = 14;
  int _kind = 0;

  static const sizes = [(300, 'Küçük'), (700, 'Orta'), (1500, 'Büyük'), (3000, 'Felaket')];
  static const durations = [7, 14, 30];

  @override
  void dispose() {
    _name.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final kind = bossKinds[_kind];
    return SysScaffold(
      title: 'BOSS ÇAĞIR',
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          SystemPanel(
            title: 'Boss',
            color: Sys.red,
            child: Column(
              children: [
                TextField(
                  controller: _name,
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(color: Sys.text, fontWeight: FontWeight.w700),
                  decoration: const InputDecoration(labelText: 'Ertelediğin hedef (ör. Final Haftası)'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _note,
                  style: const TextStyle(color: Sys.text),
                  decoration: const InputDecoration(labelText: 'Not (isteğe bağlı)'),
                ),
              ],
            ),
          ),
          SystemPanel(
            title: 'Form',
            color: kind.color,
            child: Column(
              children: [
                Icon(kind.icon, size: 56, color: kind.color, shadows: Sys.glow(kind.color, 16)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    for (var i = 0; i < bossKinds.length; i++)
                      SysPill(bossKinds[i].name,
                          icon: bossKinds[i].icon,
                          color: bossKinds[i].color,
                          selected: _kind == i,
                          onTap: () => setState(() => _kind = i)),
                  ],
                ),
              ],
            ),
          ),
          SystemPanel(
            title: 'Güç (HP)',
            color: Sys.red,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in sizes)
                  SysPill('${s.$2} · ${s.$1}', color: Sys.red, selected: _hp == s.$1, onTap: () => setState(() => _hp = s.$1)),
              ],
            ),
          ),
          SystemPanel(
            title: 'Süre',
            color: Sys.red,
            child: Wrap(
              spacing: 8,
              children: [
                for (final d in durations)
                  SysPill('$d gün', color: Sys.red, selected: _days == d, onTap: () => setState(() => _days = d)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'Günde ortalama ${(_hp / _days).ceil()} XP gerek.  Ödül: ${_hp ~/ 3} XP + ${_hp >= 1500 ? 'Efsanevi' : 'Epik'} sandık.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Sys.textDim, fontSize: 12),
            ),
          ),
          SysButton(
            'Savaşı başlat',
            color: Sys.red,
            icon: Icons.whatshot,
            onTap: _name.text.trim().isEmpty
                ? null
                : () {
                    context.read<GameState>().summonBoss(
                          name: _name.text.trim(),
                          note: _note.text.trim(),
                          hp: _hp,
                          days: _days,
                          kind: _kind,
                        );
                    Navigator.pop(context);
                  },
          ),
        ],
      ),
    );
  }
}

// ═════════════════════════ ZİNDAN ═════════════════════════

class DungeonView extends StatefulWidget {
  const DungeonView({super.key});

  @override
  State<DungeonView> createState() => _DungeonViewState();
}

class _DungeonViewState extends State<DungeonView> {
  int _minutes = 25;
  Stat _stat = Stat.intel;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final g = context.read<GameState>();
      if (g.focus != null) {
        g.tickFocus();
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameState>();
    final f = g.focus;
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 30),
      children: [f == null ? _gate(g) : _inside(g, f)],
    );
  }

  Widget _gate(GameState g) {
    final mult = (g.has('focus_m') ? 1.5 : 1.0) * g.xpMultiplier;
    return Column(
      children: [
        SceneHeader(
          scene: Scene.dungeon,
          height: 170,
          tint: const Color(0xFFFF9A40),
          child: Align(
            alignment: const Alignment(-0.9, 0.85),
            child: Text('ZİNDAN', style: Sys.display(Sys.text, 30)),
          ),
        ),
        SystemPanel(
          title: 'Zindan kapısı',
          icon: Icons.door_front_door_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Odak seansı başlat. Telefonu bırak, işine gömül.\n'
                'Süre dolunca her dakika XP, her 25 dk +1 stat.\n'
                'Erken çıkarsan ödül yok.',
                style: TextStyle(color: Sys.text, height: 1.5),
              ),
              const SizedBox(height: 10),
              Row(children: [
                Tag('BUGÜN ${g.todayLog.counter('focus')} DK', Sys.accent),
                const SizedBox(width: 6),
                Tag('TOPLAM ${(g.player!.focusMinutes / 60).toStringAsFixed(1)} SA', Sys.textDim),
              ]),
            ],
          ),
        ),
        SystemPanel(
          title: 'Süre',
          trailing: Text('+${(_minutes * mult).round()} XP',
              style: const TextStyle(color: Sys.gold, fontWeight: FontWeight.w900, fontSize: 12)),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final m in const [15, 25, 45, 60, 90])
                SysPill('$m dk', selected: _minutes == m, onTap: () => setState(() => _minutes = m)),
            ],
          ),
        ),
        SystemPanel(
          title: 'Hangi stat?',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in Stat.values)
                SysPill('${s.code} · ${s.label}', icon: s.icon, color: s.color, selected: _stat == s, onTap: () => setState(() => _stat = s)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SysButton('Zindana gir', icon: Icons.login, onTap: () => g.startFocus(_minutes, _stat)),
      ],
    );
  }

  Widget _inside(GameState g, FocusSession f) {
    final remaining = f.endsAt.difference(DateTime.now());
    final secs = remaining.inSeconds < 0 ? 0 : remaining.inSeconds;
    final total = f.minutes * 60;
    final progress = total == 0 ? 1.0 : 1 - secs / total;
    final mm = (secs ~/ 60).toString().padLeft(2, '0');
    final ss = (secs % 60).toString().padLeft(2, '0');
    final c = f.stat.color;

    return SystemPanel(
      title: 'Zindan aktif',
      color: c,
      icon: Icons.timer,
      padding: const EdgeInsets.fromLTRB(18, 24, 18, 20),
      child: Column(
        children: [
          SizedBox(
            width: 250,
            height: 250,
            child: Stack(
              alignment: Alignment.center,
              children: [
                LightRays(color: c, size: 250),
                SizedBox(
                  width: 220,
                  height: 220,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 7,
                    color: c,
                    backgroundColor: c.withAlpha(30),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('$mm:$ss', style: Sys.header(Sys.text, 50).copyWith(letterSpacing: 2)),
                    const SizedBox(height: 4),
                    Text('${f.stat.code} · ${f.minutes} dk',
                        style: TextStyle(color: c, fontWeight: FontWeight.w800, letterSpacing: 2)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const TypewriterText('[SİSTEM] Zindandasın. Dikkatin dağılırsa düşman kazanır.',
              align: TextAlign.center, style: TextStyle(color: Sys.textDim, fontSize: 13)),
          const SizedBox(height: 18),
          SysButton('Kaç', color: Sys.red, icon: Icons.directions_run, onTap: () async {
            final ok = await confirmDialog(context, 'Zindandan kaç?', 'Bu seans için ödül alamazsın.');
            if (ok) g.abandonFocus();
          }),
        ],
      ),
    );
  }
}


/// Boss hasar alınca uçan "-X" yazısı
class _DamageFloat extends StatefulWidget {
  final int hp;
  const _DamageFloat({required this.hp});

  @override
  State<_DamageFloat> createState() => _DamageFloatState();
}

class _DamageFloatState extends State<_DamageFloat> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));
  int _dmg = 0;

  @override
  void didUpdateWidget(covariant _DamageFloat old) {
    super.didUpdateWidget(old);
    if (widget.hp < old.hp) {
      _dmg = old.hp - widget.hp;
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
        if (_c.value == 0 || _c.value == 1 || _dmg == 0) return const SizedBox.shrink();
        return Transform.translate(
          offset: Offset(0, -30 * _c.value),
          child: Opacity(
            opacity: (1 - _c.value).clamp(0.0, 1.0).toDouble(),
            child: Text('-$_dmg', style: Sys.display(Sys.gold, 30)),
          ),
        );
      },
    );
  }
}
