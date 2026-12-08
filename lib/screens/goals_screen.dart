import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../content.dart';
import '../game_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/effects.dart';
import '../widgets/system_widgets.dart';

class GoalsScreen extends StatelessWidget {
  final bool pushed;
  const GoalsScreen({super.key, this.pushed = false});

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameState>();
    final active = g.goals.where((x) => x.status == 'active').toList();
    final done = g.goals.where((x) => x.status == 'done').toList();
    return SysScaffold(
      transparent: !pushed,
      title: 'ANA HEDEFLER',
      fab: FloatingActionButton.extended(
        heroTag: 'goal',
        backgroundColor: Sys.panelLight,
        foregroundColor: Sys.accent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4), side: BorderSide(color: Sys.accent)),
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GoalEditorScreen())),
        icon: const Icon(Icons.flag),
        label: const Text('YENİ HEDEF', style: TextStyle(letterSpacing: 2, fontWeight: FontWeight.w800)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 100),
        children: [
          if (active.isEmpty)
            SystemPanel(
              title: 'Görev: Bir hedef seç',
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
              child: Column(
                children: [
                  Icon(Icons.flag_outlined, size: 48, color: Sys.accent, shadows: Sys.glow(Sys.accent, 12)),
                  const SizedBox(height: 12),
                  const Text(
                    'Günlük görevler seni güçlendirir. Ana hedefler sana bir yön verir.\n\n'
                    'Büyük bir hedefi adımlara böl. Her adım XP ve stat getirir. Sonuna ulaşırsan EPİK SANDIK seni bekliyor.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Sys.text, height: 1.45),
                  ),
                  const SizedBox(height: 16),
                  SysButton('İlk hedefini koy',
                      icon: Icons.flag,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GoalEditorScreen()))),
                ],
              ),
            ),
          for (final goal in active) GoalCard(goal),
          if (done.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 16, 4, 4),
              child: Text('FETHEDİLENLER', style: Sys.header(Sys.gold, 12)),
            ),
            for (final goal in done)
              SystemPanel(
                color: Sys.gold,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    const Icon(Icons.emoji_events, color: Sys.gold),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Text(goal.title,
                            style: const TextStyle(color: Sys.text, fontWeight: FontWeight.w700))),
                    Text(goal.doneAt == null ? '' : prettyDate(parseKey(goal.doneAt!)),
                        style: const TextStyle(color: Sys.textDim, fontSize: 12)),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class GoalCard extends StatefulWidget {
  final Goal goal;
  const GoalCard(this.goal, {super.key});

  @override
  State<GoalCard> createState() => _GoalCardState();
}

class _GoalCardState extends State<GoalCard> {
  bool _open = true;

  @override
  Widget build(BuildContext context) {
    final g = context.read<GameState>();
    final goal = widget.goal;
    final c = goal.stat.color;
    final daysLeft = goal.deadline == null ? null : daysBetween(today(), parseKey(goal.deadline!));
    return SystemPanel(
      color: c,
      title: goal.stat.label,
      icon: goal.stat.icon,
      trailing: Text('${goal.doneCount}/${goal.milestones.length}',
          style: TextStyle(color: c, fontWeight: FontWeight.w900, fontSize: 12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () => setState(() => _open = !_open),
            onLongPress: () async {
              final ok = await confirmDialog(context, 'Hedef silinsin mi?', goal.title);
              if (ok) g.deleteGoal(goal);
            },
            child: Row(
              children: [
                SizedBox(
                  width: 54,
                  height: 54,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: goal.progress),
                        duration: const Duration(milliseconds: 700),
                        builder: (_, v, __) => CircularProgressIndicator(
                          value: v,
                          strokeWidth: 5,
                          color: c,
                          backgroundColor: c.withAlpha(30),
                        ),
                      ),
                      Text('${(goal.progress * 100).round()}%',
                          style: const TextStyle(color: Sys.text, fontSize: 12, fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(goal.title,
                          style: const TextStyle(color: Sys.text, fontSize: 17, fontWeight: FontWeight.w800)),
                      if (goal.why.isNotEmpty)
                        Text('Neden: ${goal.why}', style: const TextStyle(color: Sys.textDim, fontSize: 12)),
                      const SizedBox(height: 4),
                      Wrap(spacing: 6, children: [
                        Tag('ÖDÜL: ${goal.rewardXp} XP + EPİK', Sys.gold),
                        if (daysLeft != null)
                          Tag(daysLeft < 0 ? 'SÜRE GEÇTİ' : '$daysLeft GÜN', daysLeft < 7 ? Sys.red : Sys.textDim),
                      ]),
                    ],
                  ),
                ),
                Icon(_open ? Icons.expand_less : Icons.expand_more, color: Sys.textDim),
              ],
            ),
          ),
          if (_open) ...[
            const SizedBox(height: 10),
            for (final m in goal.milestones) _MilestoneRow(goal, m),
          ],
        ],
      ),
    );
  }
}

class _MilestoneRow extends StatelessWidget {
  final Goal goal;
  final Milestone m;
  const _MilestoneRow(this.goal, this.m);

  @override
  Widget build(BuildContext context) {
    final g = context.read<GameState>();
    final c = goal.stat.color;
    return InkWell(
      onTapUp: (d) {
        final wasDone = m.done;
        final msg = g.toggleMilestone(goal, m);
        haptic(!wasDone);
        if (!wasDone && msg != null) showBurst(context, d.globalPosition, c, text: msg.split('  ').last);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: m.done ? c.withAlpha(70) : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(color: c, width: 1.5),
                boxShadow: m.done ? [BoxShadow(color: c.withAlpha(120), blurRadius: 10)] : null,
              ),
              child: m.done ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(m.title,
                  style: TextStyle(
                    color: m.done ? Sys.textDim : Sys.text,
                    decoration: m.done ? TextDecoration.lineThrough : null,
                    fontWeight: FontWeight.w600,
                  )),
            ),
          ],
        ),
      ),
    );
  }
}

// ═════════════════════════ Hedef oluşturma ═════════════════════════

class GoalEditorScreen extends StatefulWidget {
  const GoalEditorScreen({super.key});

  @override
  State<GoalEditorScreen> createState() => _GoalEditorScreenState();
}

class _GoalEditorScreenState extends State<GoalEditorScreen> {
  final _title = TextEditingController();
  final _why = TextEditingController();
  final List<TextEditingController> _steps = [TextEditingController(), TextEditingController(), TextEditingController()];
  Stat _stat = Stat.intel;
  int? _days;

  @override
  void dispose() {
    _title.dispose();
    _why.dispose();
    for (final s in _steps) {
      s.dispose();
    }
    super.dispose();
  }

  void _applyTemplate(GoalTemplate t) {
    setState(() {
      _title.text = t.title;
      _why.text = t.why;
      _stat = t.stat;
      final old = List<TextEditingController>.from(_steps);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        for (final s in old) {
          s.dispose();
        }
      });
      _steps
        ..clear()
        ..addAll(t.steps.map((x) => TextEditingController(text: x)));
    });
  }

  void _save() {
    final g = context.read<GameState>();
    final title = _title.text.trim();
    final steps = _steps.map((c) => c.text.trim()).where((s) => s.isNotEmpty).toList();
    if (title.isEmpty || steps.isEmpty) {
      sysToast(context, '[SİSTEM] Hedefin adı ve en az bir adımı olmalı.');
      return;
    }
    g.addGoal(Goal(
      id: g.newId(),
      title: title,
      why: _why.text.trim(),
      stat: _stat,
      deadline: _days == null ? null : dateKey(addDays(today(), _days!)),
      milestones: [for (var i = 0; i < steps.length; i++) Milestone('${g.newId()}$i', steps[i])],
    ));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return SysScaffold(
      title: 'YENİ ANA HEDEF',
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          SystemPanel(
            title: 'Hazır şablonlar',
            icon: Icons.auto_awesome,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in goalTemplates)
                  SysPill(t.title, color: t.stat.color, selected: _title.text == t.title, onTap: () => _applyTemplate(t)),
              ],
            ),
          ),
          SystemPanel(
            title: 'Hedef',
            child: Column(
              children: [
                TextField(
                  controller: _title,
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(color: Sys.text, fontWeight: FontWeight.w800, fontSize: 16),
                  decoration: const InputDecoration(labelText: 'Ne başarmak istiyorsun?'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _why,
                  style: const TextStyle(color: Sys.text),
                  decoration: const InputDecoration(labelText: 'Neden? (zor anlarda bunu okuyacaksın)'),
                ),
              ],
            ),
          ),
          SystemPanel(
            title: 'Stat',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in Stat.values)
                  SysPill(s.label, icon: s.icon, color: s.color, selected: _stat == s, onTap: () => setState(() => _stat = s)),
              ],
            ),
          ),
          SystemPanel(
            title: 'Adımlar',
            trailing: IconButton(
              visualDensity: VisualDensity.compact,
              icon: Icon(Icons.add, color: Sys.accent),
              onPressed: () => setState(() => _steps.add(TextEditingController())),
            ),
            child: Column(
              children: [
                for (var i = 0; i < _steps.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Text('${i + 1}.', style: TextStyle(color: Sys.accent, fontWeight: FontWeight.w900)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _steps[i],
                            style: const TextStyle(color: Sys.text),
                            decoration: const InputDecoration(isDense: true, hintText: 'Adım'),
                          ),
                        ),
                        if (_steps.length > 1)
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(Icons.close, color: Sys.textDim, size: 18),
                            onPressed: () => setState(() {
                              final c = _steps.removeAt(i);
                              WidgetsBinding.instance.addPostFrameCallback((_) => c.dispose());
                            }),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          SystemPanel(
            title: 'Süre (isteğe bağlı)',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                SysPill('Süresiz', selected: _days == null, onTap: () => setState(() => _days = null)),
                for (final d in const [7, 14, 30, 66, 90])
                  SysPill('$d gün', selected: _days == d, onTap: () => setState(() => _days = d)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SysButton('Hedefi başlat', icon: Icons.flag, onTap: _save),
        ],
      ),
    );
  }
}
