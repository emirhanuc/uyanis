import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../content.dart';
import '../game_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/avatar.dart';
import '../widgets/effects.dart';
import '../widgets/emblems.dart';
import '../widgets/motion.dart';
import '../widgets/scenes.dart';
import '../widgets/system_widgets.dart';
import 'challenges_screen.dart';
import 'chests_screen.dart';
import 'library_screen.dart';
import 'life_screen.dart';
import 'profile_flow.dart';
import 'tools_screen.dart';
import 'quests_screen.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameState>();
    final p = g.player!;
    final t = today();
    final list = g.questsOn(t);
    final log = g.todayLog;
    final mandatory = list.where((q) => q.mandatory).toList();
    final mandatoryDone = mandatory.where((q) => log.done.contains(q.id)).length;
    final day = g.programDay;
    final dayOfYear = daysBetween(DateTime(t.year), t);
    final line = battleLines[dayOfYear % battleLines.length];
    final greet = g.greeting(dayOfYear);
    final info = levelInfo(p.totalXp);
    final daily = g.dailyFor(t);

    return SysScaffold(
      transparent: true,
      title: 'GÜNLÜK GÖREVLER',
      actions: [
        IconButton(
          tooltip: 'Görev kütüphanesi',
          icon: const Icon(Icons.auto_stories_outlined),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LibraryScreen())),
        ),
        IconButton(
          tooltip: 'Görev listesi',
          icon: const Icon(Icons.tune),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const QuestsScreen())),
        ),
      ],
      fab: FloatingActionButton.extended(
        heroTag: 'side',
        backgroundColor: Sys.panelLight,
        foregroundColor: Sys.accent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4), side: BorderSide(color: Sys.accent)),
        onPressed: () =>
            Navigator.push(context, MaterialPageRoute(builder: (_) => const QuestEditorScreen(side: true))),
        icon: const Icon(Icons.add),
        label: const Text('YAN GÖREV', style: TextStyle(letterSpacing: 2, fontWeight: FontWeight.w800)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 100),
        children: appearAll([
          // ── Sahne başlığı ──
          SceneHeader(
            scene: Scene.sky,
            height: 200,
            child: Stack(
              children: [
                Positioned(
                  right: 6,
                  bottom: 4,
                  child: WarriorAvatar(rank: g.rank, size: 112),
                ),
                Positioned(
                  left: 14,
                  top: 12,
                  child: _Streak(g.liveStreak),
                ),
                Positioned(
                  left: 14,
                  right: 130,
                  bottom: 14,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(day > GameState.programLength ? 'GÜN $day' : 'GÜN $day',
                          style: Sys.display(Sys.text, 38)),
                      if (day <= GameState.programLength)
                        Text('/ ${GameState.programLength} · ${GameState.programLength - day} gün kaldı',
                            style: TextStyle(color: Sys.accent, fontSize: 12, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 6),
                      SysBar(value: day / GameState.programLength, height: 4),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Gün başlığı ──
          SystemPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TypewriterText(greet, style: TextStyle(color: Sys.accent, fontSize: 12, letterSpacing: 0.5)),
                const SizedBox(height: 6),
                Text('“$line”',
                    style: const TextStyle(color: Sys.text, fontSize: 16.5, fontWeight: FontWeight.w700, height: 1.35)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    RankBadge(g.rank, size: 22),
                    const SizedBox(width: 8),
                    Text('SV. ${info.level}', style: const TextStyle(color: Sys.text, fontWeight: FontWeight.w800)),
                    const SizedBox(width: 10),
                    Expanded(child: SysBar(value: info.into / info.need, height: 6)),
                    const SizedBox(width: 10),
                    Text('Bugün +${log.xp} XP', style: const TextStyle(color: Sys.textDim, fontSize: 12)),
                  ],
                ),
                if (p.boostQuests > 0 || p.shields > 0) ...[
                  const SizedBox(height: 10),
                  Wrap(spacing: 8, children: [
                    if (p.boostQuests > 0) Tag('XP İKSİRİ ×${p.boostQuests}', Sys.purple),
                    if (p.shields > 0) Tag('KALKAN ×${p.shields}', Sys.green),
                  ]),
                ],
              ],
            ),
          ),

          // ── Sistem seni tanımıyor (eski kullanıcı) ──
          if (g.profile == null)
            PulseGlow(
              color: Sys.accent,
              child: SystemPanel(
                title: 'Sistem seni tanımak istiyor',
                icon: Icons.psychology_alt,
                child: Row(
                  children: [
                    const Expanded(
                      child: Text('Birkaç soru: sana özel program, gelişim haritası ve öneriler.',
                          style: TextStyle(color: Sys.text, height: 1.35)),
                    ),
                    const SizedBox(width: 10),
                    SysButton('Başla',
                        compact: true,
                        onTap: () => Navigator.push(
                            context, MaterialPageRoute(builder: (_) => const ProfileFlow(existing: true)))),
                  ],
                ),
              ),
            ),

          // ── Günlük kontrol ──
          _CheckInPanel(log),

          // ── Yaklaşanlar (sınav, ödev, bağlar) ──
          const _UpcomingPanel(),

          // ── Sistem önerisi ──
          const _SuggestionPanel(),

          // ── Günlük giriş ödülü ──
          if (g.canClaimLogin) _LoginPanel(g),

          // ── Sandık bildirimi ──
          if (g.chests.isNotEmpty)
            PulseGlow(
              color: Sys.gold,
              child: SystemPanel(
                color: Sys.gold,
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                child: InkWell(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChestsScreen())),
                  child: Row(
                    children: [
                      ChestIcon(g.chests.last.rarity, size: 44),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${g.chests.length} SANDIK SENİ BEKLİYOR', style: Sys.header(Sys.gold, 13)),
                            const SizedBox(height: 3),
                            const Text('İçinde ne var? Sadece açan bilir.',
                                style: TextStyle(color: Sys.textDim, fontSize: 12)),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: Sys.gold),
                    ],
                  ),
                ),
              ),
            ),

          // ── Ceza görevi ──
          if (g.penaltyActive)
            Shake(
              child: SystemPanel(
                title: 'Ceza görevi',
                color: Sys.red,
                icon: Icons.warning_amber_rounded,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('[SİSTEM] Dünkü görevler tamamlanmadı. Bedeli öde.',
                        style: TextStyle(color: Sys.red, fontSize: 12)),
                    const SizedBox(height: 8),
                    Text(p.penaltyText,
                        style: const TextStyle(color: Sys.text, fontSize: 16, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 12),
                    SysButton('Tamamladım', color: Sys.red, onTap: g.completePenalty),
                  ],
                ),
              ),
            ),

          // ── Günlük meydan okumalar ──
          SystemPanel(
            title: 'Günlük meydan okuma',
            icon: Icons.bolt,
            trailing: InkWell(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChallengesScreen())),
              child: Text('HAFTALIK →', style: TextStyle(color: Sys.accent, fontSize: 11, fontWeight: FontWeight.w800)),
            ),
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
            child: Column(children: [for (final c in daily) ChallengeRow(c, weekly: false)]),
          ),

          // ── Görevler ──
          SystemPanel(
            title: 'Görev: Günlük antrenman',
            icon: Icons.checklist_rtl,
            trailing: Text(
              mandatory.isEmpty ? '${log.done.length}/${list.length}' : 'ZORUNLU $mandatoryDone/${mandatory.length}',
              style: TextStyle(
                  color: g.todayCleared ? Sys.green : Sys.textDim, fontSize: 11, fontWeight: FontWeight.w900),
            ),
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                if (list.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const Text('Bugün için görev yok.',
                            textAlign: TextAlign.center, style: TextStyle(color: Sys.textDim)),
                        const SizedBox(height: 12),
                        SysButton('Kütüphaneden ekle',
                            compact: true,
                            icon: Icons.auto_stories_outlined,
                            onTap: () =>
                                Navigator.push(context, MaterialPageRoute(builder: (_) => const LibraryScreen()))),
                      ],
                    ),
                  ),
                for (final q in list) QuestTile(key: ValueKey(q.id), q: q),
              ],
            ),
          ),

          // ── Savaş günlüğü ──
          const _JournalPanel(),

          // ── Durum ──
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            child: Row(
              children: [
                Icon(
                  g.todayCleared ? Icons.verified : Icons.warning_amber_rounded,
                  color: g.todayCleared ? Sys.green : (p.hardMode ? Sys.red : Sys.textDim),
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    g.todayCleared
                        ? 'Günlük görev tamamlandı. Sistem memnun.'
                        : (p.hardMode
                            ? 'Uyarı: Zorunlu görevler gece yarısına kadar bitmezse ceza uygulanır.'
                            : 'Zorunlu görevler gece yarısına kadar bitmezse seri sıfırlanır.'),
                    style: TextStyle(color: g.todayCleared ? Sys.green : Sys.textDim, fontSize: 12, height: 1.3),
                  ),
                ),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

class _Streak extends StatelessWidget {
  final int streak;
  const _Streak(this.streak);

  @override
  Widget build(BuildContext context) {
    final on = streak > 0;
    final c = on ? Sys.gold : Sys.textDim;
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.local_fire_department, color: c, shadows: on ? Sys.glow(Sys.gold, 10) : null),
        const SizedBox(width: 3),
        Text('$streak', style: Sys.header(c, 20)),
      ],
    );
    return on ? PulseGlow(color: Sys.gold, radius: 20, child: row) : row;
  }
}

// ═════════════════════════ Giriş ödülü ═════════════════════════

class _LoginPanel extends StatelessWidget {
  final GameState g;
  const _LoginPanel(this.g);

  @override
  Widget build(BuildContext context) {
    final d = g.nextLoginDay;
    return PulseGlow(
      color: Sys.accent,
      child: SystemPanel(
        title: 'Günlük giriş ödülü',
        icon: Icons.card_giftcard,
        child: Column(
          children: [
            Row(
              children: [
                for (var i = 1; i <= 7; i++)
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: i < d ? Sys.accent.withAlpha(60) : (i == d ? Sys.gold.withAlpha(50) : Colors.transparent),
                        borderRadius: BorderRadius.circular(3),
                        border: Border.all(color: i == d ? Sys.gold : Sys.accent.withAlpha(60)),
                      ),
                      child: Column(
                        children: [
                          Text('$i',
                              style: TextStyle(
                                  color: i == d ? Sys.gold : Sys.text, fontWeight: FontWeight.w900, fontSize: 12)),
                          Icon(i >= 6 ? Icons.inventory_2 : (i == 2 || i == 4 ? Icons.inventory_2_outlined : Icons.bolt),
                              size: 13, color: i >= 6 ? Sys.purple : Sys.textDim),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text('Gün $d: ${loginRewards[d - 1]}',
                style: const TextStyle(color: Sys.text, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            SysButton('Ödülü al', color: Sys.gold, icon: Icons.redeem, onTap: () {
              final msg = g.claimLogin();
              haptic(true);
              sysToast(context, '[SİSTEM] $msg');
            }),
          ],
        ),
      ),
    );
  }
}

// ═════════════════════════ Meydan okuma satırı ═════════════════════════

class ChallengeRow extends StatelessWidget {
  final ChallengeDef c;
  final bool weekly;
  const ChallengeRow(this.c, {super.key, required this.weekly});

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameState>();
    final prog = g.challengeProgress(c, weekly);
    final claimed = g.isClaimed(c, weekly);
    final ready = !claimed && prog >= c.target;
    final col = c.reward.color;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          ChestIcon(c.reward, size: 30),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(c.text,
                    style: TextStyle(
                      color: claimed ? Sys.textDim : Sys.text,
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                      decoration: claimed ? TextDecoration.lineThrough : null,
                    )),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Expanded(child: SysBar(value: prog / c.target, color: col, height: 5)),
                    const SizedBox(width: 8),
                    Text('${prog > c.target ? c.target : prog}/${c.target}',
                        style: const TextStyle(color: Sys.textDim, fontSize: 11)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          if (claimed)
            const Icon(Icons.check_circle, color: Sys.green, size: 22)
          else if (ready)
            PulseGlow(
              color: col,
              child: SysButton('Al', compact: true, color: col, onTap: () {
                g.claimChallenge(c, weekly);
                sysToast(context, '[SİSTEM] ${c.reward.label} sandık kazandın!');
              }),
            )
          else
            Icon(Icons.lock_outline, color: col.withAlpha(120), size: 20),
        ],
      ),
    );
  }
}

// ═════════════════════════ Görev satırı ═════════════════════════

class QuestTile extends StatefulWidget {
  final Quest q;
  const QuestTile({super.key, required this.q});

  @override
  State<QuestTile> createState() => _QuestTileState();
}

class _QuestTileState extends State<QuestTile> {
  Offset? _tapPos;

  void _tap() {
    final g = context.read<GameState>();
    final q = widget.q;
    final res = g.tapQuest(q);
    final pos = _tapPos ?? _center();
    if (res.completed) {
      haptic(true);
      showBurst(context, pos, q.rank.color, text: '+${res.xp} XP');
    } else if (res.undone) {
      haptic();
      sysToast(context, '[SİSTEM] Görev geri alındı.');
    } else {
      haptic();
      showBurst(context, pos, q.stat.color, text: '+${q.step}');
    }
  }

  Offset _center() {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return Offset.zero;
    return box.localToGlobal(box.size.center(Offset.zero));
  }

  void _menu() {
    final g = context.read<GameState>();
    final q = widget.q;
    haptic();
    showModalBottomSheet(
      context: context,
      backgroundColor: Sys.panel,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
        side: BorderSide(color: Sys.accent.withAlpha(120)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Text(q.title.toUpperCase(), style: Sys.header(null, 13)),
            const SizedBox(height: 6),
            if (q.counted && !g.todayLog.done.contains(q.id))
              ListTile(
                leading: const Icon(Icons.done_all, color: Sys.green),
                title: const Text('Tamamını işaretle', style: TextStyle(color: Sys.text)),
                onTap: () {
                  Navigator.pop(ctx);
                  final res = g.completeQuestFully(q);
                  if (res.completed) showBurst(context, _center(), q.rank.color, text: '+${res.xp} XP');
                },
              ),
            ListTile(
              leading: const Icon(Icons.restart_alt, color: Sys.textDim),
              title: const Text('Sıfırla', style: TextStyle(color: Sys.text)),
              onTap: () {
                Navigator.pop(ctx);
                g.resetQuest(q);
              },
            ),
            if (q.oneTimeDate == null)
              ListTile(
                leading: Icon(Icons.edit_outlined, color: Sys.accent),
                title: const Text('Düzenle', style: TextStyle(color: Sys.text)),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => QuestEditorScreen(quest: q)));
                },
              ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Sys.red),
              title: const Text('Sil', style: TextStyle(color: Sys.red)),
              onTap: () {
                Navigator.pop(ctx);
                g.archiveQuest(q);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameState>();
    final q = widget.q;
    final log = g.todayLog;
    final done = log.done.contains(q.id);
    final prog = log.progress[q.id] ?? 0;
    final c = done ? Sys.green : (q.mandatory ? Sys.red : Sys.accent);
    return InkWell(
        onTapDown: (d) => _tapPos = d.globalPosition,
        onTap: _tap,
        onLongPress: _menu,
        splashColor: c.withAlpha(50),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: done ? Sys.green.withAlpha(50) : Colors.transparent,
                  borderRadius: BorderRadius.circular(3),
                  border: Border.all(color: c, width: 1.5),
                  boxShadow: [BoxShadow(color: c.withAlpha(done ? 150 : 60), blurRadius: done ? 14 : 6)],
                ),
                child: done
                    ? const Icon(Icons.check, size: 19, color: Sys.green)
                    : (q.counted ? Icon(Icons.add, size: 17, color: c) : null),
              ),
              const SizedBox(width: 10),
              QuestEmblem(category: q.category, area: q.area, size: 34, done: done),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      q.counted ? '${q.title} · ${q.target} ${q.unit}' : q.title,
                      style: TextStyle(
                        color: done ? Sys.textDim : Sys.text,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        decoration: done ? TextDecoration.lineThrough : null,
                        decorationColor: Sys.green,
                      ),
                    ),
                    if (q.counted && !done) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(child: SysBar(value: prog / q.target, color: q.stat.color, height: 5)),
                          const SizedBox(width: 8),
                          Text('$prog/${q.target}', style: const TextStyle(color: Sys.textDim, fontSize: 11)),
                        ],
                      ),
                    ],
                    const SizedBox(height: 5),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        StatChip(q.stat, text: '${q.stat.code} +${q.rank.statGain}'),
                        if (q.mandatory) const Tag('ZORUNLU', Sys.red),
                        if (q.oneTimeDate != null) const Tag('YAN GÖREV', Sys.gold),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                children: [
                  RankBadge(q.rank, size: 24),
                  const SizedBox(height: 3),
                  Text(done ? '+${log.questXp[q.id] ?? q.rank.xp}' : '+${q.rank.xp}',
                      style: TextStyle(color: q.rank.color, fontSize: 10, fontWeight: FontWeight.w800)),
                ],
              ),
            ],
          ),
        ),
    );
  }
}

// ═════════════════════════ Savaş günlüğü ═════════════════════════

class _JournalPanel extends StatefulWidget {
  const _JournalPanel();

  @override
  State<_JournalPanel> createState() => _JournalPanelState();
}

class _JournalPanelState extends State<_JournalPanel> {
  final _ctrl = TextEditingController();
  String _loadedFor = '';
  bool _editing = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameState>();
    final log = g.todayLog;
    if (_loadedFor != log.date) {
      _loadedFor = log.date;
      _ctrl.text = log.journal;
      _editing = false;
    }
    final written = log.journal.isNotEmpty;
    return SystemPanel(
      title: 'Savaş günlüğü',
      icon: Icons.edit_note,
      trailing: written ? const Tag('YAZILDI', Sys.green) : const Tag('+15 XP', Sys.gold),
      child: written && !_editing
          ? InkWell(
              onTap: () => setState(() => _editing = true),
              child: Text('“${log.journal}”',
                  style: const TextStyle(color: Sys.text, fontStyle: FontStyle.italic, height: 1.4)),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _ctrl,
                  maxLines: 3,
                  minLines: 2,
                  style: const TextStyle(color: Sys.text),
                  decoration: const InputDecoration(hintText: 'Bugün neyi yendin? Neyi öğrendin?'),
                ),
                const SizedBox(height: 10),
                SysButton('Kaydet', compact: true, icon: Icons.save_outlined, onTap: () {
                  if (_ctrl.text.trim().isEmpty) return;
                  final first = g.saveJournal(_ctrl.text);
                  FocusScope.of(context).unfocus();
                  setState(() => _editing = false);
                  sysToast(context, first ? '[SİSTEM] Kayıt düşüldü. +15 XP · FOC +1' : '[SİSTEM] Günlük güncellendi.');
                }),
              ],
            ),
    );
  }
}


// ═════════════════════════ V3: Günlük kontrol ═════════════════════════

class _CheckInPanel extends StatelessWidget {
  final DayLog log;
  const _CheckInPanel(this.log);

  @override
  Widget build(BuildContext context) {
    if (!log.checkedIn) {
      return PulseGlow(
        color: Sys.green,
        child: SystemPanel(
          color: Sys.green,
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: InkWell(
            onTap: () => showCheckInSheet(context),
            child: const Row(
              children: [
                Icon(Icons.fact_check_outlined, color: Sys.green, size: 30),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('GÜNLÜK KONTROL', style: TextStyle(color: Sys.green, fontWeight: FontWeight.w900, letterSpacing: 2)),
                      SizedBox(height: 2),
                      Text('Uyku, enerji, ruh hali · 15 saniye · +10 XP',
                          style: TextStyle(color: Sys.textDim, fontSize: 12)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: Sys.green),
              ],
            ),
          ),
        ),
      );
    }
    return InkWell(
      onTap: () => showCheckInSheet(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Row(
          children: [
            Icon(Icons.bedtime_outlined, size: 16, color: Area.rest.color),
            const SizedBox(width: 4),
            Text('${log.sleep?.toStringAsFixed(1) ?? '-'} sa', style: const TextStyle(color: Sys.textDim, fontSize: 12)),
            const SizedBox(width: 12),
            Icon(energyIcons[(log.energy ?? 3) - 1], size: 16, color: Sys.green),
            const SizedBox(width: 12),
            Icon(moodIcons[(log.mood ?? 3) - 1], size: 16, color: Sys.gold),
            const SizedBox(width: 12),
            const Icon(Icons.water_drop_outlined, size: 16, color: Sys.blue),
            const SizedBox(width: 4),
            Text('${log.water}/8', style: const TextStyle(color: Sys.textDim, fontSize: 12)),
            const Spacer(),
            const Text('düzenle', style: TextStyle(color: Sys.textDim, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

// ═════════════════════════ V3: Yaklaşanlar ═════════════════════════

class _UpcomingPanel extends StatelessWidget {
  const _UpcomingPanel();

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameState>();
    final t = today();
    final exams = g.upcomingExams.where((c) => daysBetween(t, parseKey(c.examDate!)) <= 14).toList();
    final dls = g.openDeadlines.where((d) => daysBetween(t, parseKey(d.date)) <= 7).toList();
    final people = g.overdueContacts.take(2).toList();
    if (exams.isEmpty && dls.isEmpty && people.isEmpty) return const SizedBox.shrink();
    return SystemPanel(
      title: 'Radar: yaklaşanlar',
      icon: Icons.track_changes,
      color: Sys.gold,
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final c in exams)
            Builder(builder: (_) {
              final left = daysBetween(t, parseKey(c.examDate!));
              return _line(context, Icons.school_outlined, 'Sınav: ${c.name}', left == 0 ? 'BUGÜN' : '$left GÜN',
                  left <= 3 ? Sys.red : Sys.gold, () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const AreaScreen(Area.mind)));
              });
            }),
          for (final d in dls) DeadlineRow(d),
          for (final p in people)
            _line(context, Icons.people_outline, '${p.name} ile ${p.daysSince} gündür konuşmadın', 'ULAŞ', Area.bond.color, () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const AreaScreen(Area.bond)));
            }),
        ],
      ),
    );
  }

  Widget _line(BuildContext context, IconData icon, String text, String tag, Color c, VoidCallback onTap) => InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Row(
            children: [
              Icon(icon, size: 19, color: c),
              const SizedBox(width: 10),
              Expanded(child: Text(text, style: const TextStyle(color: Sys.text, fontWeight: FontWeight.w600))),
              Tag(tag, c),
            ],
          ),
        ),
      );
}

// ═════════════════════════ V3: Sistem önerisi ═════════════════════════

class _SuggestionPanel extends StatelessWidget {
  const _SuggestionPanel();

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameState>();
    final sug = g.dailySuggestion();
    if (sug == null) return const SizedBox.shrink();
    final a = sug.area;
    final l = sug.quest;
    final boosted = l.rank == Rank.s ? Rank.s : Rank.values[l.rank.index + 1];
    return SystemPanel(
      title: 'Sistem önerisi',
      icon: Icons.auto_awesome,
      color: a.color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('[SİSTEM] ${a.label} alanın şu an en zayıf halkan. Bugün için özel görev:',
              style: const TextStyle(color: Sys.textDim, fontSize: 12.5, height: 1.35)),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(a.icon, color: a.color),
              const SizedBox(width: 10),
              Expanded(
                child: Text(l.target > 1 ? '${l.title} · ${l.target} ${l.unit}' : l.title,
                    style: const TextStyle(color: Sys.text, fontWeight: FontWeight.w800, fontSize: 15.5)),
              ),
              RankBadge(boosted, size: 26),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(onPressed: g.skipSuggestion, child: const Text('Bugün değil', style: TextStyle(color: Sys.textDim))),
              SysButton('Kabul et · +${boosted.xp} XP', compact: true, color: a.color, onTap: () {
                g.acceptSuggestion(l);
                sysToast(context, '[SİSTEM] Görev kabul edildi. Bonus rütbe: ${boosted.code}');
              }),
            ],
          ),
        ],
      ),
    );
  }
}
