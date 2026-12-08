import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../content.dart';
import '../game_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/charts.dart';
import '../widgets/effects.dart';
import '../widgets/emblems.dart';
import '../widgets/motion.dart';
import '../widgets/scenes.dart';
import '../widgets/system_widgets.dart';
import 'goals_screen.dart';
import 'library_screen.dart';
import 'tools_screen.dart';

// ═════════════════════════ HAYAT SEKMESİ ═════════════════════════

class LifeScreen extends StatelessWidget {
  const LifeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameState>();
    final h = g.areaHistory();
    final sc = g.currentScores(h);
    final delta = g.weeklyDelta(h);
    final goals = g.goals.where((x) => x.status == 'active').toList();
    final focus = g.profile?.focus ?? <Area>{};
    return SysScaffold(
      transparent: true,
      title: 'HAYAT',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 30),
        children: appearAll([
          SceneHeader(
            scene: Scene.citadel,
            height: 150,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('KALEN', style: Sys.display(Sys.text, 30)),
                  const Text('Hayatının her cephesi burada. Bir alana dokun, derinine in.',
                      style: TextStyle(color: Sys.text, fontSize: 12.5)),
                ],
              ),
            ),
          ),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.08,
            children: [
              for (final a in Area.values)
                _AreaCard(a, score: sc[a]!, delta: delta[a]!, focus: focus.contains(a), sub: _areaSub(g, a)),
            ],
          ),
          const SizedBox(height: 10),
          SystemPanel(
            title: 'Ana hedefler',
            icon: Icons.flag,
            trailing: InkWell(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GoalsScreen(pushed: true))),
              child: Text('TÜMÜ →', style: TextStyle(color: Sys.accent, fontSize: 11, fontWeight: FontWeight.w800)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (goals.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 10),
                    child: Text('Aktif ana hedef yok. Büyük bir şey seç, adımlara böl.',
                        style: TextStyle(color: Sys.textDim)),
                  ),
                for (final goal in goals.take(3)) GoalCard(goal),
                SysButton('Yeni ana hedef',
                    compact: true,
                    icon: Icons.add,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GoalEditorScreen()))),
              ],
            ),
          ),
        ]),
      ),
    );
  }

  static String _areaSub(GameState g, Area a) {
    switch (a) {
      case Area.mind:
        final ex = g.upcomingExams.length;
        final dl = g.openDeadlines.length;
        if (ex == 0 && dl == 0) return 'Sınav / ödev ekle';
        return '$ex sınav · $dl ödev';
      case Area.body:
        return '${g.workoutMinutesThisWeek()} dk antrenman (hafta)';
      case Area.rest:
        final sl = g.todayLog.sleep;
        return sl == null ? 'Bugün uyku girilmedi' : 'Dün gece ${sl.toStringAsFixed(1)} saat';
      case Area.fuel:
        return 'Su: ${g.todayLog.water}/8 bardak';
      case Area.bond:
        final o = g.overdueContacts.length;
        return g.contacts.isEmpty ? 'Önemli insanlarını ekle' : (o == 0 ? 'Herkesle bağ taze' : '$o kişi seni bekliyor');
      case Area.purpose:
        if (g.habits.isEmpty) return 'Neden + bıraktıkların';
        final best = g.habits.map((h) => h.days).reduce((x, y) => x > y ? x : y);
        return '${g.habits.length} alışkanlık · en uzun $best gün';
    }
    // ignore: dead_code
    return '';
  }
}

class _AreaCard extends StatelessWidget {
  final Area a;
  final int score;
  final int delta;
  final bool focus;
  final String sub;
  const _AreaCard(this.a, {required this.score, required this.delta, required this.focus, required this.sub});

  @override
  Widget build(BuildContext context) {
    final c = a.color;
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: () {
        haptic();
        Navigator.push(context, MaterialPageRoute(builder: (_) => AreaScreen(a)));
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: c.withAlpha(focus ? 200 : 90)),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [c.withAlpha(45), Sys.panel.withAlpha(235)],
          ),
          boxShadow: focus ? [BoxShadow(color: c.withAlpha(50), blurRadius: 14)] : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AreaEmblem(a, size: 30),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(a.label.toUpperCase(),
                      style: TextStyle(color: c, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1.5)),
                ),
                if (focus) Icon(Icons.star, size: 13, color: c),
              ],
            ),
            const Spacer(),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('$score', style: const TextStyle(color: Sys.text, fontSize: 32, fontWeight: FontWeight.w900, height: 1)),
                const SizedBox(width: 6),
                if (delta != 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(delta > 0 ? '▲$delta' : '▼${-delta}',
                        style: TextStyle(color: delta > 0 ? Sys.green : Sys.red, fontSize: 12, fontWeight: FontWeight.w900)),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            SysBar(value: score / 100, color: c, height: 5),
            const SizedBox(height: 6),
            Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Sys.textDim, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

// ═════════════════════════ ALAN DETAYI ═════════════════════════

class AreaScreen extends StatelessWidget {
  final Area area;
  const AreaScreen(this.area, {super.key});

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameState>();
    final h = g.areaHistory();
    final series = h[area]!;
    final last = series.length > 30 ? series.sublist(series.length - 30) : series;
    final score = g.currentScores(h)[area]!;
    final delta = g.weeklyDelta(h)[area]!;
    final target = g.projectedScores[area]!;
    final base = g.baselineScores[area]!;
    final c = area.color;
    final qs = g.activeQuests.where((q) => q.area == area).toList();

    return SysScaffold(
      title: area.label.toUpperCase(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 30),
        children: [
          SystemPanel(
            color: c,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AreaEmblem(area, size: 56),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(area.desc, style: const TextStyle(color: Sys.textDim, fontSize: 12)),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('$score', style: const TextStyle(color: Sys.text, fontSize: 40, fontWeight: FontWeight.w900, height: 1.1)),
                              const SizedBox(width: 6),
                              Text('/ 100', style: TextStyle(color: c, fontWeight: FontWeight.w800)),
                              const SizedBox(width: 10),
                              if (delta != 0)
                                Text(delta > 0 ? '▲$delta bu hafta' : '▼${-delta} bu hafta',
                                    style: TextStyle(color: delta > 0 ? Sys.green : Sys.red, fontSize: 12, fontWeight: FontWeight.w800)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                LineChart(values: last, color: c, minY: 0, maxY: 100, height: 110),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Tag('1. GÜN $base', Sys.textDim),
                    const SizedBox(width: 6),
                    Tag('HEDEF $target', c),
                  ],
                ),
              ],
            ),
          ),
          ..._module(context, g),
          SystemPanel(
            title: 'Bu alandaki görevler',
            icon: Icons.checklist_rtl,
            color: c,
            trailing: InkWell(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LibraryScreen(area: area))),
              child: Text('+ EKLE', style: TextStyle(color: c, fontSize: 11, fontWeight: FontWeight.w900)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (qs.isEmpty)
                  const Text('Bu alanda görev yok. Kütüphaneden ekle; alan puanın görevlerle büyür.',
                      style: TextStyle(color: Sys.textDim)),
                for (final q in qs)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      children: [
                        Icon(g.todayLog.done.contains(q.id) ? Icons.check_circle : Icons.radio_button_unchecked,
                            size: 18, color: g.todayLog.done.contains(q.id) ? Sys.green : Sys.textDim),
                        const SizedBox(width: 10),
                        Expanded(child: Text(q.title, style: const TextStyle(color: Sys.text, fontWeight: FontWeight.w600))),
                        if (q.mandatory) const Padding(padding: EdgeInsets.only(right: 6), child: Tag('ZORUNLU', Sys.red)),
                        RankBadge(q.rank, size: 22),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          SystemPanel(
            title: 'Sistem tavsiyesi',
            icon: Icons.lightbulb_outline,
            color: c,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final t in areaTips[area] ?? const <String>[])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('▸ ', style: TextStyle(color: c, fontWeight: FontWeight.w900)),
                        Expanded(child: Text(t, style: const TextStyle(color: Sys.text, height: 1.4))),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _module(BuildContext context, GameState g) => switch (area) {
        Area.mind => [const UniversityModule()],
        Area.body => [const BodyModule()],
        Area.rest => [const RestModule()],
        Area.fuel => [const FuelModule()],
        Area.bond => [const BondModule()],
        Area.purpose => [const PurposeModule()],
      };
}

// ═════════════════════════ ORTAK: tarih seçici & alt sayfa ═════════════════════════

Future<DateTime?> pickDate(BuildContext context, {DateTime? initial}) {
  final t = today();
  return showDatePicker(
    context: context,
    initialDate: initial ?? addDays(t, 7),
    firstDate: t,
    lastDate: addDays(t, 730),
    builder: (ctx, child) => Theme(
      data: Theme.of(ctx).copyWith(
        colorScheme: ColorScheme.dark(primary: Sys.accent, surface: Sys.panel, onPrimary: Sys.bg),
      ),
      child: child!,
    ),
  );
}

Future<void> sysSheet(BuildContext context, String title, Widget Function(BuildContext, StateSetter) builder) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Sys.panel,
    shape: RoundedRectangleBorder(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
      side: BorderSide(color: Sys.accent.withAlpha(120)),
    ),
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
          child: StatefulBuilder(
            builder: (c2, upd) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(title.toUpperCase(), textAlign: TextAlign.center, style: Sys.header(null, 14)),
                const SizedBox(height: 14),
                builder(c2, upd),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

// ═════════════════════════ ZİHİN: ÜNİVERSİTE ═════════════════════════

class UniversityModule extends StatelessWidget {
  const UniversityModule({super.key});

  void _addCourse(BuildContext context) {
    final g = context.read<GameState>();
    final name = TextEditingController();
    DateTime? exam;
    sysSheet(context, 'Ders / sınav ekle', (ctx, upd) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: name,
            autofocus: true,
            style: const TextStyle(color: Sys.text),
            decoration: const InputDecoration(labelText: 'Ders adı (ör. Derin Öğrenme)'),
          ),
          const SizedBox(height: 12),
          SysButton(exam == null ? 'Sınav tarihi seç (isteğe bağlı)' : 'Sınav: ${prettyDate(exam!)} ${exam!.year}',
              compact: true, icon: Icons.event, onTap: () async {
            final d = await pickDate(ctx);
            if (d != null) upd(() => exam = d);
          }),
          const SizedBox(height: 12),
          SysButton('Kaydet', icon: Icons.check, onTap: () {
            if (name.text.trim().isEmpty) return;
            g.addCourse(name.text.trim(), exam == null ? null : dateKey(exam!));
            Navigator.pop(ctx);
          }),
        ],
      );
    });
  }

  void _addDeadline(BuildContext context) {
    final g = context.read<GameState>();
    final title = TextEditingController();
    DateTime date = addDays(today(), 3);
    String? courseId;
    sysSheet(context, 'Ödev / teslim ekle', (ctx, upd) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: title,
            autofocus: true,
            style: const TextStyle(color: Sys.text),
            decoration: const InputDecoration(labelText: 'Ne teslim edilecek?'),
          ),
          const SizedBox(height: 12),
          SysButton('Tarih: ${prettyDate(date)} ${date.year}', compact: true, icon: Icons.event, onTap: () async {
            final d = await pickDate(ctx, initial: date);
            if (d != null) upd(() => date = d);
          }),
          if (g.courses.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final c in g.courses)
                SysPill(c.name, selected: courseId == c.id, onTap: () => upd(() => courseId = courseId == c.id ? null : c.id)),
            ]),
          ],
          const SizedBox(height: 12),
          SysButton('Kaydet', icon: Icons.check, onTap: () {
            if (title.text.trim().isEmpty) return;
            g.addDeadline(title.text.trim(), dateKey(date), courseId: courseId);
            Navigator.pop(ctx);
          }),
        ],
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameState>();
    final pr = g.profile;
    final c = Area.mind.color;
    return Column(
      children: [
        SystemPanel(
          title: pr != null && pr.university.isNotEmpty ? pr.university : 'Üniversite',
          icon: Icons.school_outlined,
          color: c,
          trailing: InkWell(
            onTap: () => _addCourse(context),
            child: Text('+ DERS', style: TextStyle(color: c, fontSize: 11, fontWeight: FontWeight.w900)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (pr != null && pr.department.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text('${pr.department} · ${pr.classYear == 6 ? 'Yüksek lisans' : '${pr.classYear}. sınıf'}',
                      style: const TextStyle(color: Sys.textDim, fontSize: 12)),
                ),
              if (g.courses.isEmpty)
                const Text('Derslerini ve sınav tarihlerini ekle. Sistem geri sayımı tutar ve sınav yaklaşınca seni uyarır.',
                    style: TextStyle(color: Sys.textDim, height: 1.4)),
              for (final course in g.courses)
                Builder(builder: (_) {
                  final left = course.examDate == null ? null : daysBetween(today(), parseKey(course.examDate!));
                  final col = left == null ? Sys.textDim : (left <= 3 ? Sys.red : (left <= 10 ? Sys.gold : c));
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Icon(Icons.menu_book, color: c, size: 18),
                        const SizedBox(width: 10),
                        Expanded(child: Text(course.name, style: const TextStyle(color: Sys.text, fontWeight: FontWeight.w700))),
                        InkWell(
                          onTap: () async {
                            final d = await pickDate(context,
                                initial: course.examDate == null ? null : parseKey(course.examDate!));
                            if (d != null) g.setCourseExam(course, dateKey(d));
                          },
                          child: left == null
                              ? const Tag('SINAV TARİHİ', Sys.textDim)
                              : (left < 0 ? const Tag('BİTTİ', Sys.textDim) : Tag(left == 0 ? 'BUGÜN!' : '$left GÜN', col)),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(Icons.close, size: 16, color: Sys.textDim),
                          onPressed: () async {
                            final ok = await confirmDialog(context, 'Ders silinsin mi?', course.name);
                            if (ok) g.removeCourse(course);
                          },
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        ),
        SystemPanel(
          title: 'Ödevler & teslimler',
          icon: Icons.assignment_outlined,
          color: c,
          trailing: InkWell(
            onTap: () => _addDeadline(context),
            child: Text('+ EKLE', style: TextStyle(color: c, fontSize: 11, fontWeight: FontWeight.w900)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (g.openDeadlines.isEmpty)
                const Text('Açık teslim yok. Her tamamlanan teslim +30 XP.', style: TextStyle(color: Sys.textDim)),
              for (final d in g.openDeadlines) DeadlineRow(d),
            ],
          ),
        ),
      ],
    );
  }
}

class DeadlineRow extends StatelessWidget {
  final Deadline d;
  const DeadlineRow(this.d, {super.key});

  @override
  Widget build(BuildContext context) {
    final g = context.read<GameState>();
    final left = daysBetween(today(), parseKey(d.date));
    final col = left < 0 ? Sys.red : (left <= 1 ? Sys.red : (left <= 3 ? Sys.gold : Sys.textDim));
    final course = g.courseById(d.courseId);
    return InkWell(
      onTapUp: (det) {
        g.toggleDeadline(d);
        haptic(true);
        showBurst(context, det.globalPosition, Area.mind.color, text: '+30 XP');
      },
      onLongPress: () async {
        final ok = await confirmDialog(context, 'Silinsin mi?', d.title);
        if (ok) g.removeDeadline(d);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          children: [
            Icon(Icons.check_box_outline_blank, color: Area.mind.color, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(d.title, style: const TextStyle(color: Sys.text, fontWeight: FontWeight.w700)),
                  if (course != null) Text(course.name, style: const TextStyle(color: Sys.textDim, fontSize: 11)),
                ],
              ),
            ),
            Tag(left < 0 ? 'GECİKTİ' : (left == 0 ? 'BUGÜN' : '$left GÜN'), col),
          ],
        ),
      ),
    );
  }
}

// ═════════════════════════ BEDEN ═════════════════════════

class BodyModule extends StatelessWidget {
  const BodyModule({super.key});

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameState>();
    final c = Area.body.color;
    final ws = g.recentWorkouts;
    return SystemPanel(
      title: 'Antrenman kaydı',
      icon: Icons.fitness_center,
      color: c,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: StatCard(label: 'BU HAFTA DK', value: g.workoutMinutesThisWeek(), color: c)),
              const SizedBox(width: 8),
              Expanded(child: StatCard(label: 'TOPLAM SEANS', value: g.workouts.length, color: c)),
              const SizedBox(width: 8),
              Expanded(child: StatCard(label: 'STR', value: g.stat(Stat.str), color: Stat.str.color)),
            ],
          ),
          const SizedBox(height: 12),
          SysButton('Antrenman kaydet', icon: Icons.add, color: c, onTap: () => showWorkoutSheet(context)),
          if (ws.isNotEmpty) ...[
            const SizedBox(height: 12),
            for (final w in ws.take(6))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Icon(Icons.bolt, color: c, size: 16),
                    const SizedBox(width: 8),
                    Expanded(child: Text(w.type, style: const TextStyle(color: Sys.text))),
                    Text('${w.minutes} dk · ${prettyDate(parseKey(w.date))}',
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

// ═════════════════════════ DİNLENME ═════════════════════════

class RestModule extends StatelessWidget {
  const RestModule({super.key});

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameState>();
    final c = Area.rest.color;
    final t = today();
    final sleep = <double>[];
    final moods = <double>[];
    for (var i = 13; i >= 0; i--) {
      final l = g.logs[dateKey(addDays(t, -i))];
      if (l?.sleep != null) sleep.add(l!.sleep!);
      if (l?.mood != null) moods.add(l!.mood!.toDouble());
    }
    final avgSleep = sleep.isEmpty ? null : sleep.reduce((a, b) => a + b) / sleep.length;
    return SystemPanel(
      title: 'Uyku & zihin',
      icon: Icons.bedtime_outlined,
      color: c,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (sleep.length >= 2) ...[
            Text('Uyku (son ${sleep.length} kayıt) · ort. ${avgSleep!.toStringAsFixed(1)} saat',
                style: const TextStyle(color: Sys.textDim, fontSize: 12)),
            const SizedBox(height: 6),
            LineChart(values: sleep, color: c, minY: 3, maxY: 11, height: 90),
            const SizedBox(height: 10),
          ] else
            const Padding(
              padding: EdgeInsets.only(bottom: 10),
              child: Text('Her sabah günlük kontrolü doldur; uyku grafiğin burada oluşur.',
                  style: TextStyle(color: Sys.textDim)),
            ),
          if (moods.length >= 2) ...[
            const Text('Ruh hali (1-5)', style: TextStyle(color: Sys.textDim, fontSize: 12)),
            const SizedBox(height: 6),
            LineChart(values: moods, color: Sys.gold, minY: 1, maxY: 5, height: 70),
            const SizedBox(height: 10),
          ],
          SysButton('Nefes egzersizi', icon: Icons.air, color: c,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BreathScreen()))),
        ],
      ),
    );
  }
}

// ═════════════════════════ BESLENME ═════════════════════════

class FuelModule extends StatelessWidget {
  const FuelModule({super.key});

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameState>();
    final c = Area.fuel.color;
    final w = g.todayLog.water;
    final t = today();
    final last7 = [for (var i = 6; i >= 0; i--) g.logs[dateKey(addDays(t, -i))]?.water ?? 0];
    final labels = [for (var i = 6; i >= 0; i--) weekdayShort[addDays(t, -i).weekday - 1]];
    return SystemPanel(
      title: 'Su takibi',
      icon: Icons.water_drop_outlined,
      color: c,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < 8; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Icon(i < w ? Icons.water_drop : Icons.water_drop_outlined,
                      color: i < w ? Sys.blue : Sys.textDim, size: 26),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(onPressed: () => g.addWater(-1), icon: const Icon(Icons.remove_circle_outline, color: Sys.textDim)),
              Text('$w / 8', style: Sys.header(Sys.blue, 22).copyWith(letterSpacing: 1)),
              IconButton(
                onPressed: () {
                  haptic();
                  g.addWater(1);
                },
                icon: const Icon(Icons.add_circle, color: Sys.blue, size: 30),
              ),
            ],
          ),
          const SizedBox(height: 8),
          MiniBars(values: last7, labels: labels),
        ],
      ),
    );
  }
}

// ═════════════════════════ BAĞLAR ═════════════════════════

class BondModule extends StatelessWidget {
  const BondModule({super.key});

  void _add(BuildContext context) {
    final g = context.read<GameState>();
    final name = TextEditingController();
    var rel = 'Arkadaş';
    var every = 7;
    sysSheet(context, 'Önemli biri', (ctx, upd) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: name,
            autofocus: true,
            style: const TextStyle(color: Sys.text),
            decoration: const InputDecoration(labelText: 'İsim'),
          ),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final r in const ['Aile', 'Arkadaş', 'Partner', 'Mentor', 'İş / okul'])
              SysPill(r, color: Area.bond.color, selected: rel == r, onTap: () => upd(() => rel = r)),
          ]),
          const SizedBox(height: 12),
          const Text('Ne sıklıkla görüşmek istersin?', style: TextStyle(color: Sys.textDim)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final d in const [1, 3, 7, 14, 30])
              SysPill(d == 1 ? 'Her gün' : '$d günde bir', selected: every == d, onTap: () => upd(() => every = d)),
          ]),
          const SizedBox(height: 14),
          SysButton('Kaydet', icon: Icons.check, onTap: () {
            if (name.text.trim().isEmpty) return;
            g.addContact(name.text.trim(), rel, every);
            Navigator.pop(ctx);
          }),
        ],
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameState>();
    final c = Area.bond.color;
    final list = [...g.contacts]..sort((a, b) => (b.daysSince - b.everyDays).compareTo(a.daysSince - a.everyDays));
    return SystemPanel(
      title: 'Önemli insanlar',
      icon: Icons.people_outline,
      color: c,
      trailing: InkWell(
        onTap: () => _add(context),
        child: Text('+ EKLE', style: TextStyle(color: c, fontSize: 11, fontWeight: FontWeight.w900)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (list.isEmpty)
            const Text('Ailen, arkadaşların, sevdiğin insanlar. Uzun süre konuşmadığında sistem hatırlatır.',
                style: TextStyle(color: Sys.textDim, height: 1.4)),
          for (final p in list)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 17,
                    backgroundColor: c.withAlpha(50),
                    child: Text(p.name.characters.first.toUpperCase(),
                        style: TextStyle(color: c, fontWeight: FontWeight.w900)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onLongPress: () async {
                        final ok = await confirmDialog(context, 'Listeden çıkar?', p.name);
                        if (ok) g.removeContact(p);
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.name, style: const TextStyle(color: Sys.text, fontWeight: FontWeight.w700)),
                          Text(
                            '${p.relation} · ${p.daysSince == 0 ? 'bugün konuştun' : '${p.daysSince} gün önce'}',
                            style: TextStyle(color: p.overdue ? Sys.red : Sys.textDim, fontSize: 11.5),
                          ),
                        ],
                      ),
                    ),
                  ),
                  p.daysSince == 0
                      ? const Icon(Icons.check_circle, color: Sys.green)
                      : Builder(
                          builder: (bctx) => SysButton('Konuştum', compact: true, color: c, onTap: () {
                            if (g.logContact(p)) {
                              final box = bctx.findRenderObject() as RenderBox?;
                              if (box != null) {
                                showBurst(bctx, box.localToGlobal(box.size.center(Offset.zero)), c, text: '+15 XP');
                              }
                            }
                          }),
                        ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// ═════════════════════════ AMAÇ ═════════════════════════

class PurposeModule extends StatelessWidget {
  const PurposeModule({super.key});

  void _editWhy(BuildContext context) {
    final g = context.read<GameState>();
    final pr = g.profile;
    if (pr == null) return;
    final why = TextEditingController(text: pr.why);
    final vision = TextEditingController(text: pr.vision);
    sysSheet(context, 'Neden & vizyon', (ctx, upd) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: why,
            maxLines: 3,
            style: const TextStyle(color: Sys.text),
            decoration: const InputDecoration(labelText: 'Neden başladın?'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: vision,
            maxLines: 3,
            style: const TextStyle(color: Sys.text),
            decoration: const InputDecoration(labelText: '1 yıl sonra kim olmak istiyorsun?'),
          ),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final v in valueOptions)
              SysPill(v,
                  color: Sys.gold,
                  selected: pr.values.contains(v),
                  onTap: () => upd(() {
                        if (pr.values.contains(v)) {
                          pr.values.remove(v);
                        } else if (pr.values.length < 5) {
                          pr.values.add(v);
                        }
                      })),
          ]),
          const SizedBox(height: 14),
          SysButton('Kaydet', icon: Icons.check, onTap: () {
            pr.why = why.text.trim();
            pr.vision = vision.text.trim();
            g.saveProfile();
            Navigator.pop(ctx);
          }),
        ],
      );
    });
  }

  void _addHabit(BuildContext context) {
    final g = context.read<GameState>();
    final name = TextEditingController();
    sysSheet(context, 'Bıraktığın alışkanlık', (ctx, upd) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final s in const ['Sigara', 'Şeker', 'Sosyal medya', 'Gece atıştırması', 'Oyun bağımlılığı', 'Fast food', 'Erteleme'])
              SysPill(s, color: Sys.purple, selected: name.text == s, onTap: () => upd(() => name.text = s)),
          ]),
          const SizedBox(height: 12),
          TextField(
            controller: name,
            style: const TextStyle(color: Sys.text),
            decoration: const InputDecoration(labelText: 'ya da kendin yaz'),
          ),
          const SizedBox(height: 14),
          SysButton('Bugünden itibaren bırakıyorum', icon: Icons.block, color: Sys.purple, onTap: () {
            if (name.text.trim().isEmpty) return;
            g.addHabit(name.text.trim());
            Navigator.pop(ctx);
          }),
        ],
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameState>();
    final pr = g.profile;
    final c = Area.purpose.color;
    return Column(
      children: [
        SystemPanel(
          title: 'Neden & değerler',
          icon: Icons.local_fire_department_outlined,
          color: c,
          trailing: InkWell(
            onTap: () => _editWhy(context),
            child: Text('DÜZENLE', style: TextStyle(color: c, fontSize: 11, fontWeight: FontWeight.w900)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                (pr?.why ?? '').isEmpty ? 'Nedenini henüz yazmadın. Zor günlerin yakıtı bu.' : '“${pr!.why}”',
                style: const TextStyle(color: Sys.text, fontSize: 15.5, fontStyle: FontStyle.italic, height: 1.4),
              ),
              if ((pr?.vision ?? '').isNotEmpty) ...[
                const SizedBox(height: 10),
                Text('1 yıl sonra: ${pr!.vision}', style: const TextStyle(color: Sys.textDim, height: 1.4)),
              ],
              if (pr != null && pr.values.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(spacing: 6, runSpacing: 6, children: [for (final v in pr.values) Tag(v.toUpperCase(), Sys.gold)]),
              ],
            ],
          ),
        ),
        SystemPanel(
          title: 'Bıraktıklarım',
          icon: Icons.block,
          color: Sys.purple,
          trailing: InkWell(
            onTap: () => _addHabit(context),
            child: const Text('+ EKLE', style: TextStyle(color: Sys.purple, fontSize: 11, fontWeight: FontWeight.w900)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (g.habits.isEmpty)
                const Text('Bırakmak istediğin bir alışkanlığı ekle. Temiz gün sayacı başlar; 1, 3, 7, 14, 30... günlerde ödül.',
                    style: TextStyle(color: Sys.textDim, height: 1.4)),
              for (final h in g.habits) _HabitRow(h),
            ],
          ),
        ),
      ],
    );
  }
}

class _HabitRow extends StatelessWidget {
  final QuitHabit h;
  const _HabitRow(this.h);

  @override
  Widget build(BuildContext context) {
    final g = context.read<GameState>();
    var next = 0;
    for (final m in quitMilestones) {
      if (m > h.days) {
        next = m;
        break;
      }
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 62,
            child: Column(
              children: [
                Text('${h.days}', style: Sys.header(Sys.purple, 26).copyWith(letterSpacing: 0)),
                const Text('GÜN', style: TextStyle(color: Sys.textDim, fontSize: 10, letterSpacing: 2)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: GestureDetector(
              onLongPress: () async {
                final ok = await confirmDialog(context, 'Listeden kaldır?', h.name);
                if (ok) g.removeHabit(h);
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(h.name, style: const TextStyle(color: Sys.text, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 3),
                  if (next > 0) ...[
                    SysBar(value: h.days / next, color: Sys.purple, height: 4),
                    const SizedBox(height: 3),
                    Text('Sonraki ödül: $next gün · en iyi ${h.best > h.days ? h.best : h.days}',
                        style: const TextStyle(color: Sys.textDim, fontSize: 11)),
                  ],
                ],
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              final ok = await confirmDialog(context, 'Düştün mü?',
                  'Sorun değil. Sayaç sıfırlanır ama en iyi serin kayıtlı kalır. Önemli olan tekrar kalkmak.',
                  color: Sys.purple);
              if (ok) g.relapse(h);
            },
            child: const Text('Düştüm', style: TextStyle(color: Sys.textDim, fontSize: 12)),
          ),
        ],
      ),
    );
  }
}
