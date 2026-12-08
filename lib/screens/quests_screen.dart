import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../content.dart';
import '../game_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/emblems.dart';
import '../widgets/system_widgets.dart';
import 'library_screen.dart';

String daysLabel(List<int> days) {
  if (days.length == 7) return 'Her gün';
  if (days.length == 5 && !days.contains(6) && !days.contains(7)) return 'Hafta içi';
  if (days.length == 2 && days.contains(6) && days.contains(7)) return 'Hafta sonu';
  final sorted = [...days]..sort();
  return sorted.map((d) => weekdayShort[d - 1]).join(' ');
}

/// Tekrarlayan görevlerin listesi.
class QuestsScreen extends StatelessWidget {
  const QuestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameState>();
    final list = g.activeQuests;
    final xpPerDay = list.fold<int>(0, (a, q) => a + q.rank.xp * q.weekdays.length) ~/ 7;
    return SysScaffold(
      title: 'GÖREV LİSTESİ',
      actions: [
        IconButton(
          icon: const Icon(Icons.auto_stories_outlined),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LibraryScreen())),
        ),
      ],
      fab: FloatingActionButton(
        heroTag: 'addq',
        backgroundColor: Sys.accent,
        foregroundColor: Sys.bg,
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const QuestEditorScreen())),
        child: const Icon(Icons.add),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 90),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Text('${list.length} görev  ·  günlük ortalama ~$xpPerDay XP potansiyeli',
                style: const TextStyle(color: Sys.textDim, fontSize: 12)),
          ),
          if (list.isEmpty)
            const Padding(
              padding: EdgeInsets.all(30),
              child: Text('Henüz görev yok. + ile ekle ya da kütüphaneye göz at.',
                  textAlign: TextAlign.center, style: TextStyle(color: Sys.textDim)),
            ),
          for (final q in list)
            SystemPanel(
              padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
              color: q.mandatory ? Sys.red : null,
              child: InkWell(
                onTap: () =>
                    Navigator.push(context, MaterialPageRoute(builder: (_) => QuestEditorScreen(quest: q))),
                child: Row(
                  children: [
                    QuestEmblem(category: q.category, area: q.area, size: 38),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(q.counted ? '${q.title} · ${q.target} ${q.unit}' : q.title,
                              style: const TextStyle(color: Sys.text, fontWeight: FontWeight.w700, fontSize: 15)),
                          const SizedBox(height: 5),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              RankBadge(q.rank, size: 18),
                              StatChip(q.stat),
                              Text(daysLabel(q.weekdays), style: const TextStyle(color: Sys.textDim, fontSize: 11)),
                              if (q.mandatory) const Tag('ZORUNLU', Sys.red),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Sys.textDim),
                      onPressed: () async {
                        final ok = await confirmDialog(context, 'Görev silinsin mi?', q.title);
                        if (ok) g.archiveQuest(q);
                      },
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Görev ekleme / düzenleme. [side] true ise sadece bugüne ait yan görev.
class QuestEditorScreen extends StatefulWidget {
  final Quest? quest;
  final bool side;
  const QuestEditorScreen({super.key, this.quest, this.side = false});

  @override
  State<QuestEditorScreen> createState() => _QuestEditorScreenState();
}

class _QuestEditorScreenState extends State<QuestEditorScreen> {
  late final TextEditingController _title;
  late final TextEditingController _target;
  late final TextEditingController _unit;
  late Stat _stat;
  late Rank _rank;
  late Set<int> _days;
  late bool _mandatory;
  late bool _counted;
  late String _category;

  @override
  void initState() {
    super.initState();
    final q = widget.quest;
    _title = TextEditingController(text: q?.title ?? '');
    _target = TextEditingController(text: (q != null && q.counted) ? '${q.target}' : '50');
    _unit = TextEditingController(text: q?.unit ?? 'tekrar');
    _stat = q?.stat ?? Stat.str;
    _rank = q?.rank ?? Rank.d;
    _days = {...(q?.weekdays ?? [1, 2, 3, 4, 5, 6, 7])};
    _mandatory = q?.mandatory ?? false;
    _counted = q?.counted ?? false;
    _category = q?.category ?? 'Özel';
  }

  @override
  void dispose() {
    _title.dispose();
    _target.dispose();
    _unit.dispose();
    super.dispose();
  }

  void _save() {
    final g = context.read<GameState>();
    final title = _title.text.trim();
    if (title.isEmpty) {
      sysToast(context, '[SİSTEM] Görevin bir adı olmalı.');
      return;
    }
    if (!widget.side && _days.isEmpty) {
      sysToast(context, '[SİSTEM] En az bir gün seç.');
      return;
    }
    final target = _counted ? (int.tryParse(_target.text.trim()) ?? 1).clamp(1, 1000000).toInt() : 1;
    final unit = _counted ? _unit.text.trim() : '';
    final days = _days.toList()..sort();
    final q = widget.quest;
    if (q != null) {
      q.title = title;
      q.stat = _stat;
      q.rank = _rank;
      q.weekdays = days;
      q.mandatory = _mandatory;
      q.target = target;
      q.unit = unit;
      q.category = _category;
      g.updateQuest();
    } else if (widget.side) {
      g.addSideQuest(title, _stat, _rank, target: target, unit: unit);
    } else {
      g.addQuest(Quest(
        id: g.newId(),
        title: title,
        stat: _stat,
        rank: _rank,
        weekdays: days,
        mandatory: _mandatory,
        target: target,
        unit: unit,
        category: _category,
      ));
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.quest != null;
    return SysScaffold(
      title: widget.side ? 'YAN GÖREV' : (editing ? 'GÖREVİ DÜZENLE' : 'YENİ GÖREV'),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          SystemPanel(
            title: 'Görev',
            child: Column(
              children: [
                TextField(
                  controller: _title,
                  autofocus: !editing,
                  style: const TextStyle(color: Sys.text, fontWeight: FontWeight.w700),
                  decoration: const InputDecoration(labelText: 'Ne yapacaksın?'),
                ),
                const SizedBox(height: 6),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _counted,
                  onChanged: (v) => setState(() => _counted = v),
                  title: const Text('Sayaçlı görev', style: TextStyle(color: Sys.text, fontWeight: FontWeight.w700)),
                  subtitle: const Text('Ör. 50 şınav: her dokunuşta ilerler.',
                      style: TextStyle(color: Sys.textDim, fontSize: 12)),
                ),
                if (_counted)
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _target,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(color: Sys.text),
                          decoration: const InputDecoration(labelText: 'Hedef sayı'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _unit,
                          style: const TextStyle(color: Sys.text),
                          decoration: const InputDecoration(labelText: 'Birim'),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          SystemPanel(
            title: 'Hangi statı geliştirir?',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in Stat.values)
                  SysPill('${s.code} · ${s.label}',
                      icon: s.icon, color: s.color, selected: _stat == s, onTap: () => setState(() => _stat = s)),
              ],
            ),
          ),
          SystemPanel(
            title: 'Zorluk',
            trailing: Text('+${_rank.xp} XP · ${_stat.code} +${_rank.statGain}',
                style: TextStyle(color: _rank.color, fontWeight: FontWeight.w800, fontSize: 12)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final r in Rank.values)
                  GestureDetector(
                    onTap: () => setState(() => _rank = r),
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 200),
                      opacity: _rank == r ? 1 : 0.35,
                      child: RankBadge(r, size: _rank == r ? 42 : 34),
                    ),
                  ),
              ],
            ),
          ),
          if (!widget.side) ...[
            SystemPanel(
              title: 'Günler',
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (var d = 1; d <= 7; d++)
                    SysPill(weekdayShort[d - 1],
                        selected: _days.contains(d),
                        onTap: () => setState(() => _days.contains(d) ? _days.remove(d) : _days.add(d))),
                ],
              ),
            ),
            SystemPanel(
              title: 'Kategori',
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in libCategories)
                    SysPill(c.name,
                        icon: c.icon,
                        color: c.color,
                        selected: _category == c.name,
                        onTap: () => setState(() => _category = c.name)),
                ],
              ),
            ),
            SystemPanel(
              title: 'Zorunlu mu?',
              color: _mandatory ? Sys.red : null,
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _mandatory,
                onChanged: (v) => setState(() => _mandatory = v),
                title: const Text('Zorunlu görev', style: TextStyle(color: Sys.text, fontWeight: FontWeight.w700)),
                subtitle: const Text('Yapılmazsa günün başarısız sayılır, seri kırılır.',
                    style: TextStyle(color: Sys.textDim, fontSize: 12)),
              ),
            ),
          ],
          const SizedBox(height: 12),
          SysButton(editing ? 'Kaydet' : 'Görevi ekle', icon: Icons.check, onTap: _save),
        ],
      ),
    );
  }
}
