import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../content.dart';
import '../game_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/charts.dart';
import '../widgets/effects.dart';
import '../widgets/scenes.dart';
import '../widgets/system_widgets.dart';

/// Sistemin seni tanıdığı akış: sorular → analiz → kişisel program özeti.
class ProfileFlow extends StatefulWidget {
  final bool existing;
  const ProfileFlow({super.key, this.existing = false});

  @override
  State<ProfileFlow> createState() => _ProfileFlowState();
}

class _ProfileFlowState extends State<ProfileFlow> {
  final _name = TextEditingController();
  final _uni = TextEditingController();
  final _dept = TextEditingController();
  final _exam = TextEditingController();
  final _why = TextEditingController();
  late Profile _p;
  bool _hasExam = false;
  int _examDays = 14;
  bool _hard = false;
  int _step = 0;
  ProgramPlan? _plan;
  int _radarMode = 1;

  // adımlar
  static const _intro = 'intro';
  static const _steps = [
    'name',
    'occupation',
    'focus',
    'ratings',
    'sleep',
    'body',
    'enemies',
    'time',
    'exam',
    'why',
    'hard',
    'analysis',
    'summary',
  ];

  List<String> get _flow => widget.existing ? _steps : [_intro, ..._steps];
  String get _cur => _flow[_step];

  @override
  void initState() {
    super.initState();
    final g = context.read<GameState>();
    final old = g.profile;
    _p = old == null
        ? Profile(focus: <Area>{})
        : Profile.fromJson(old.toJson());
    _name.text = g.player?.name ?? '';
    _uni.text = _p.university;
    _dept.text = _p.department;
    _why.text = _p.why;
    _hard = g.player?.hardMode ?? false;
  }

  @override
  void dispose() {
    for (final c in [_name, _uni, _dept, _exam, _why]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _canNext => switch (_cur) {
        'name' => _name.text.trim().isNotEmpty,
        'focus' => _p.focus.isNotEmpty,
        'exam' => !_hasExam || _exam.text.trim().isNotEmpty,
        _ => true,
      };

  void _next() {
    if (!_canNext) return;
    haptic();
    FocusScope.of(context).unfocus();
    if (_cur == 'hard') {
      _p.university = _uni.text.trim();
      _p.department = _dept.text.trim();
      _p.why = _why.text.trim();
    }
    setState(() => _step = (_step + 1).clamp(0, _flow.length - 1).toInt());
  }

  void _back() {
    if (_step == 0 || _cur == 'analysis') return;
    haptic();
    setState(() {
      _step--;
      if (_cur == 'analysis') _step--;
    });
  }

  void _onAnalysisDone() {
    if (!mounted) return;
    final g = context.read<GameState>();
    _plan = g.buildPlan(_p, examName: _hasExam ? _exam.text : '', examDays: _examDays);
    setState(() => _step = _flow.indexOf('summary'));
  }

  void _start({bool replace = true}) {
    final g = context.read<GameState>();
    final plan = _plan;
    if (plan == null) return;
    haptic(true);
    g.applyProgram(p: _p, plan: plan, name: _name.text.trim(), hardMode: _hard, replaceQuests: replace);
    if (widget.existing) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final questionIdx = _steps.indexOf(_cur);
    final showProgress = questionIdx >= 0 && questionIdx < _steps.indexOf('analysis');
    final total = _steps.indexOf('analysis');
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: SysBackground()),
          SafeArea(
            child: Column(
              children: [
                if (showProgress)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 6, 16, 0),
                    child: Row(
                      children: [
                        IconButton(
                          icon: Icon(Icons.arrow_back_ios_new, color: Sys.accent, size: 18),
                          onPressed: (_step == 0 && widget.existing)
                              ? () => Navigator.of(context).pop()
                              : (_step == 0 ? null : _back),
                        ),
                        Expanded(child: SysBar(value: (questionIdx + 1) / total, height: 5)),
                        const SizedBox(width: 10),
                        Text('${questionIdx + 1}/$total', style: const TextStyle(color: Sys.textDim, fontSize: 12)),
                      ],
                    ),
                  ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 380),
                    transitionBuilder: (child, a) => FadeTransition(
                      opacity: a,
                      child: SlideTransition(
                        position: Tween(begin: const Offset(0.06, 0), end: Offset.zero).animate(a),
                        child: child,
                      ),
                    ),
                    child: KeyedSubtree(key: ValueKey(_cur), child: _page()),
                  ),
                ),
                if (showProgress)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
                    child: SizedBox(
                      width: double.infinity,
                      child: SysButton(_cur == 'hard' ? 'Analizi başlat' : 'Devam',
                          icon: _cur == 'hard' ? Icons.memory : Icons.arrow_forward, onTap: _canNext ? _next : null),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _page() => switch (_cur) {
        'intro' => _introPage(),
        'name' => _q(
            '[SİSTEM] Kimliğini doğrula.',
            'Sana nasıl hitap edeyim?',
            TextField(
              controller: _name,
              autofocus: true,
              onChanged: (_) => setState(() {}),
              style: const TextStyle(color: Sys.text, fontWeight: FontWeight.w800, fontSize: 20),
              decoration: const InputDecoration(labelText: 'Savaşçı adın'),
            ),
          ),
        'occupation' => _q(
            'Şu an hayatında ne var?',
            'Programı günlük temponuza göre kuracağım.',
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final o in const [
                  ('student', 'Öğrenciyim', Icons.school_outlined),
                  ('working', 'Çalışıyorum', Icons.work_outline),
                  ('both', 'Hem okuyorum hem çalışıyorum', Icons.all_inclusive),
                  ('other', 'Diğer / ara dönem', Icons.explore_outlined),
                ])
                  _choiceTile(o.$2, o.$3, _p.occupation == o.$1, () => setState(() => _p.occupation = o.$1)),
                if (_p.isStudent) ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: _uni,
                    style: const TextStyle(color: Sys.text),
                    decoration: const InputDecoration(labelText: 'Üniversite (isteğe bağlı)'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _dept,
                    style: const TextStyle(color: Sys.text),
                    decoration: const InputDecoration(labelText: 'Bölüm (isteğe bağlı)'),
                  ),
                  const SizedBox(height: 12),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    for (var y = 1; y <= 6; y++)
                      SysPill(y == 6 ? 'Yüksek L.' : '$y. sınıf',
                          selected: _p.classYear == y, onTap: () => setState(() => _p.classYear = y)),
                  ]),
                ],
              ],
            ),
          ),
        'focus' => _q(
            'Hangi alanlarda uyanmak istiyorsun?',
            'Birden fazla seçebilirsin. Sistem bu alanlara odaklanacak.',
            Column(
              children: [
                for (final a in Area.values)
                  _choiceTile('${a.label}  ·  ${a.desc}', a.icon, _p.focus.contains(a), () {
                    setState(() => _p.focus.contains(a) ? _p.focus.remove(a) : _p.focus.add(a));
                  }, color: a.color),
              ],
            ),
          ),
        'ratings' => _q(
            'Dürüst ol: şu an neredesin?',
            'Her alanı 1-10 arası puanla. Bu senin 1. gün noktan olacak.',
            Column(
              children: [
                for (final a in Area.values)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        Icon(a.icon, color: a.color, size: 20),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 84,
                          child: Text(a.label, style: const TextStyle(color: Sys.text, fontWeight: FontWeight.w700)),
                        ),
                        Expanded(
                          child: Slider(
                            value: (_p.ratings[a] ?? 5).toDouble(),
                            min: 1,
                            max: 10,
                            divisions: 9,
                            activeColor: a.color,
                            onChanged: (v) => setState(() => _p.ratings[a] = v.round()),
                          ),
                        ),
                        SizedBox(
                          width: 24,
                          child: Text('${_p.ratings[a]}',
                              style: TextStyle(color: a.color, fontWeight: FontWeight.w900, fontSize: 16)),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        'sleep' => _q(
            'Uykun nasıl?',
            'Ortalama kaç saat uyuyorsun ve kaçta kalkıyorsun?',
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Text('${_p.sleepHours.toStringAsFixed(1)} saat',
                      style: Sys.header(Area.rest.color, 26).copyWith(letterSpacing: 1)),
                ),
                Slider(
                  value: _p.sleepHours,
                  min: 3,
                  max: 11,
                  divisions: 16,
                  activeColor: Area.rest.color,
                  onChanged: (v) => setState(() => _p.sleepHours = v),
                ),
                const SizedBox(height: 10),
                const Text('Kalkış saati', style: TextStyle(color: Sys.textDim)),
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (var h = 5; h <= 11; h++)
                    SysPill('${h.toString().padLeft(2, '0')}:00',
                        selected: _p.wakeHour == h, onTap: () => setState(() => _p.wakeHour = h)),
                ]),
              ],
            ),
          ),
        'body' => _q(
            'Beden ve ekran',
            'Haftada kaç gün spor yapıyorsun? Günde kaç saat telefondasın?',
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Spor (gün / hafta)', style: TextStyle(color: Sys.textDim)),
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (var d = 0; d <= 7; d++)
                    SysPill('$d',
                        color: Area.body.color,
                        selected: _p.exerciseDays == d,
                        onTap: () => setState(() => _p.exerciseDays = d)),
                ]),
                const SizedBox(height: 18),
                const Text('Ekran süresi (saat / gün)', style: TextStyle(color: Sys.textDim)),
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final o in const [(2, '0-2'), (4, '3-4'), (6, '5-6'), (8, '7+')])
                    SysPill(o.$2,
                        color: Area.purpose.color,
                        selected: _p.screenHours == o.$1,
                        onTap: () => setState(() => _p.screenHours = o.$1)),
                ]),
              ],
            ),
          ),
        'enemies' => _q(
            'En büyük düşmanın kim?',
            'Sistem seni bunlara karşı uyaracak. Birden fazla seçebilirsin.',
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final e in enemyDefs)
                  SysPill(e.label,
                      icon: e.icon,
                      color: Sys.red,
                      selected: _p.enemies.contains(e.id),
                      onTap: () => setState(() => _p.enemies.contains(e.id) ? _p.enemies.remove(e.id) : _p.enemies.add(e.id))),
              ],
            ),
          ),
        'time' => _q(
            'Ne kadar savaşabilirsin?',
            'Günde kendine ayırabileceğin süre ve tempon.',
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final m in const [15, 30, 60, 90, 120])
                    SysPill(m >= 120 ? '2+ saat' : '$m dk',
                        selected: _p.dailyMinutes == m, onTap: () => setState(() => _p.dailyMinutes = m)),
                ]),
                const SizedBox(height: 18),
                for (final o in const [
                  (1, 'Hafif', 'Az ama her gün. Alışkanlık önce.', Icons.spa_outlined),
                  (2, 'Dengeli', 'Zorlayıcı ama sürdürülebilir.', Icons.balance),
                  (3, 'Savaşçı', 'Tam güç. Bahane yok.', Icons.whatshot),
                ])
                  _choiceTile('${o.$2} · ${o.$3}', o.$4, _p.intensity == o.$1, () => setState(() => _p.intensity = o.$1),
                      color: o.$1 == 3 ? Sys.red : null),
              ],
            ),
          ),
        'exam' => _q(
            'Yaklaşan büyük bir savaş var mı?',
            'Sınav, proje teslimi, mülakat... Varsa ilk bossun o olacak.',
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _choiceTile('Hayır, şimdilik yok', Icons.check_circle_outline, !_hasExam, () => setState(() => _hasExam = false)),
                _choiceTile('Evet, var', Icons.whatshot, _hasExam, () => setState(() => _hasExam = true), color: Sys.red),
                if (_hasExam) ...[
                  const SizedBox(height: 10),
                  TextField(
                    controller: _exam,
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(color: Sys.text, fontWeight: FontWeight.w700),
                    decoration: const InputDecoration(labelText: 'Ne? (ör. Final haftası)'),
                  ),
                  const SizedBox(height: 10),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    for (final d in const [7, 14, 21, 30, 45])
                      SysPill('$d gün', color: Sys.red, selected: _examDays == d, onTap: () => setState(() => _examDays = d)),
                  ]),
                ],
              ],
            ),
          ),
        'why' => _q(
            'Bunu neden istiyorsun?',
            'Zor günlerde sistem bunu sana hatırlatacak. Bir de seni sen yapan değerleri seç.',
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _why,
                  maxLines: 3,
                  style: const TextStyle(color: Sys.text, fontSize: 15),
                  decoration: const InputDecoration(hintText: 'ör. Ailemi gururlandırmak, kendime saygı duymak...'),
                ),
                const SizedBox(height: 14),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final v in valueOptions)
                    SysPill(v,
                        color: Sys.gold,
                        selected: _p.values.contains(v),
                        onTap: () => setState(() {
                              if (_p.values.contains(v)) {
                                _p.values.remove(v);
                              } else if (_p.values.length < 5) {
                                _p.values.add(v);
                              }
                            })),
                ]),
              ],
            ),
          ),
        'hard' => _q(
            'Son soru: zor mod?',
            'Zorunlu görevleri kaçırırsan XP kaybı ve ertesi gün ceza görevi. Gerçek savaşçılar için.',
            Column(
              children: [
                _choiceTile('Normal · seri kırılır, ceza yok', Icons.shield_outlined, !_hard, () => setState(() => _hard = false)),
                _choiceTile('Zor mod · bedel ödenir', Icons.whatshot, _hard, () => setState(() => _hard = true), color: Sys.red),
              ],
            ),
          ),
        'analysis' => _Analysis(onDone: _onAnalysisDone),
        _ => _summary(),
      };

  Widget _q(String title, String sub, Widget body) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      children: [
        TypewriterText(title, msPerChar: 22, style: Sys.header(null, 19).copyWith(letterSpacing: 1.2)),
        const SizedBox(height: 8),
        Text(sub, style: const TextStyle(color: Sys.textDim, fontSize: 14, height: 1.4)),
        const SizedBox(height: 22),
        body,
      ],
    );
  }

  Widget _choiceTile(String text, IconData icon, bool selected, VoidCallback onTap, {Color? color}) {
    final c = color ?? Sys.accent;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: () {
          haptic();
          onTap();
        },
        borderRadius: BorderRadius.circular(8),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: selected ? c.withAlpha(40) : Sys.panel.withAlpha(200),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: selected ? c : c.withAlpha(50), width: selected ? 1.6 : 1),
            boxShadow: selected ? [BoxShadow(color: c.withAlpha(70), blurRadius: 14)] : null,
          ),
          child: Row(
            children: [
              Icon(icon, color: selected ? c : Sys.textDim),
              const SizedBox(width: 12),
              Expanded(
                child: Text(text,
                    style: TextStyle(color: selected ? Sys.text : Sys.textDim, fontWeight: FontWeight.w700, height: 1.3)),
              ),
              Icon(selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                  color: selected ? c : Sys.textDim, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _introPage() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 150,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  ClipRRect(borderRadius: BorderRadius.circular(14), child: const SizedBox(width: 300, height: 150, child: SceneView(Scene.gate))),
                  Icon(Icons.priority_high_rounded, color: Sys.accent, size: 64, shadows: Sys.glow(Sys.accent, 18)),
                ],
              ),
            ),
            SystemPanel(
              title: 'Bildirim',
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
              child: Column(
                children: [
                  const TypewriterText(
                    '[SİSTEM]\n\nGizli görevin şartlarını karşıladın.\n\n'
                    'Oyuncu olarak uyanmadan önce seni tanımam gerekiyor. '
                    'Birkaç soru soracağım ve sana özel 66 günlük bir program kuracağım.\n\n'
                    'Hazır mısın?',
                    align: TextAlign.center,
                    msPerChar: 26,
                    style: TextStyle(color: Sys.text, fontSize: 15, height: 1.5),
                  ),
                  const SizedBox(height: 22),
                  PulseGlow(color: Sys.accent, child: SysButton('Kabul ediyorum', onTap: _next)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────── Özet ───────────

  Widget _summary() {
    final g = context.read<GameState>();
    final plan = _plan;
    if (plan == null) return const SizedBox.shrink();
    final start = today();
    final end = addDays(start, GameState.programLength - 1);
    final fromStats = g.player?.stats ?? {for (final s in Stat.values) s: 10};
    final toStats = g.projectStats(plan.quests, fromStats, GameState.programLength);
    final shown = _radarMode == 0 ? fromStats : toStats;
    final name = _name.text.trim();
    final mand = plan.quests.where((q) => q.mandatory).length;
    final minutes = plan.quests.length * 12;

    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 140),
          children: [
            Center(
              child: Text('$name için\nkişisel uyanış programı',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Sys.text, fontSize: 24, fontWeight: FontWeight.w900, height: 1.25)),
            ),
            const SizedBox(height: 22),
            const Text('Bugün başlarsan', style: TextStyle(color: Sys.text, fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            const Text('Hayatını sıfırlayacak ve şu tarihte yeni biri olacaksın:',
                style: TextStyle(color: Sys.textDim, fontSize: 13.5)),
            const SizedBox(height: 12),
            DateJourney(start: start, end: end),
            const SizedBox(height: 26),
            Center(
              child: Text('$name\'ın 66 günde gelişimi',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Sys.text, fontSize: 20, fontWeight: FontWeight.w900)),
            ),
            const SizedBox(height: 6),
            const Text('Kesikli çizgi bugün olduğun yer. Dolu çizgi, programın seni 66. günde götüreceği yer.',
                textAlign: TextAlign.center, style: TextStyle(color: Sys.textDim, fontSize: 13, height: 1.4)),
            AreaRadar(
              layers: _radarMode == 0
                  ? [RadarLayer(plan.baseline, LayerStyle.solid, Sys.accent, fill: true)]
                  : [
                      RadarLayer(plan.baseline, LayerStyle.dashed, Sys.textDim),
                      RadarLayer(plan.projected, LayerStyle.solid, Sys.accent, fill: true),
                    ],
            ),
            SegmentToggle(
              items: const ['Gün 1', 'Gün 66'],
              index: _radarMode,
              onChanged: (i) {
                haptic();
                setState(() => _radarMode = i);
              },
            ),
            const SizedBox(height: 18),
            const Text('STAT TAHMİNİ', style: TextStyle(color: Sys.textDim, letterSpacing: 2, fontWeight: FontWeight.w800, fontSize: 12)),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final s in Stat.values)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: StatCard(
                        label: s.code,
                        value: shown[s] ?? 0,
                        color: _radarMode == 0 ? Sys.text : s.color,
                        delta: _radarMode == 1 ? (toStats[s] ?? 0) - (fromStats[s] ?? 0) : null,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 22),
            SystemPanel(
              title: 'Sistemin senin için kurduğu program',
              icon: Icons.memory,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('${plan.quests.length} günlük görev · $mand zorunlu · günde ~$minutes dk',
                      style: TextStyle(color: Sys.accent, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 10),
                  for (final q in plan.quests)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        children: [
                          Icon(q.area.icon, color: q.area.color, size: 18),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(q.counted ? '${q.title} · ${q.target} ${q.unit}' : q.title,
                                style: const TextStyle(color: Sys.text, fontWeight: FontWeight.w600)),
                          ),
                          if (q.mandatory) const Padding(padding: EdgeInsets.only(right: 6), child: Tag('ZORUNLU', Sys.red)),
                          RankBadge(q.rank, size: 22),
                        ],
                      ),
                    ),
                  const Divider(color: Sys.textDim, height: 22),
                  if (plan.goal != null) _summaryLine(Icons.flag, 'İlk ana hedef', plan.goal!.title, Sys.gold),
                  if (plan.bossName != null) _summaryLine(Icons.whatshot, 'İlk boss', '${plan.bossName} · ${plan.bossDays} gün', Sys.red),
                  if (_hard) _summaryLine(Icons.warning_amber_rounded, 'Ceza görevi', plan.penalty, Sys.red),
                  if (_p.enemies.isNotEmpty)
                    _summaryLine(Icons.visibility, 'İzlenen düşmanlar',
                        _p.enemies.map((e) => enemyById(e)?.label ?? e).join(', '), Sys.purple),
                ],
              ),
            ),
            SystemPanel(
              title: 'Seni neler bekliyor',
              icon: Icons.auto_awesome,
              child: const Column(
                children: [
                  _Feature(Icons.bar_chart, 'Kişisel program', 'Zayıf yanlarına göre seçilmiş görevler. Her hafta sistem yeniden ayarlar.'),
                  _Feature(Icons.radar, 'Gelişim takibi', '6 yaşam alanı, radar, grafikler ve sana özel içgörüler.'),
                  _Feature(Icons.school_outlined, 'Hayat modülleri', 'Sınav geri sayımı, ödevler, antrenman, uyku, bağlar, bıraktığın alışkanlıklar.'),
                  _Feature(Icons.inventory_2, 'Sandık · yetenek · hikaye', 'Seviye atladıkça açılan gizemler.'),
                  _Feature(Icons.edit_note, 'Günlük kontrol & günlük', 'Uyku, enerji ve ruh halin. Sistem bağlantıları bulur.'),
                ],
              ),
            ),
          ],
        ),
        Positioned(
          left: 18,
          right: 18,
          bottom: 16,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PulseGlow(
                color: Sys.accent,
                radius: 30,
                child: _BigButton(widget.existing ? 'Programı yenile' : 'Programımı başlat', () => _start(replace: true)),
              ),
              if (widget.existing)
                TextButton(
                  onPressed: () => _start(replace: false),
                  child: const Text('Mevcut görevlerimi koru, yenilerini ekle', style: TextStyle(color: Sys.textDim)),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _summaryLine(IconData icon, String k, String v, Color c) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: c),
            const SizedBox(width: 10),
            Text('$k: ', style: const TextStyle(color: Sys.textDim)),
            Expanded(child: Text(v, style: const TextStyle(color: Sys.text, fontWeight: FontWeight.w700))),
          ],
        ),
      );
}

class _Feature extends StatelessWidget {
  final IconData icon;
  final String title;
  final String sub;
  const _Feature(this.icon, this.title, this.sub);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(color: Sys.panelLight, borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: Sys.gold),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Sys.text, fontWeight: FontWeight.w800, fontSize: 15)),
                const SizedBox(height: 2),
                Text(sub, style: const TextStyle(color: Sys.textDim, fontSize: 12.5, height: 1.35)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BigButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  const _BigButton(this.text, this.onTap);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Ink(
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: LinearGradient(colors: [Sys.accent, Color.lerp(Sys.accent, Colors.white, 0.25)!]),
          ),
          child: Center(
            child: Text(text,
                style: const TextStyle(color: Sys.bg, fontSize: 19, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
          ),
        ),
      ),
    );
  }
}

/// "Sistem seni analiz ediyor" ekranı
class _Analysis extends StatefulWidget {
  final VoidCallback onDone;
  const _Analysis({required this.onDone});

  @override
  State<_Analysis> createState() => _AnalysisState();
}

class _AnalysisState extends State<_Analysis> {
  int _shown = 0;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(milliseconds: 520), (t) {
      if (!mounted) return;
      if (_shown >= analysisSteps.length) {
        t.cancel();
        haptic(true);
        Future.delayed(const Duration(milliseconds: 500), widget.onDone);
        return;
      }
      haptic();
      setState(() => _shown++);
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 170,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  ClipRRect(borderRadius: BorderRadius.circular(14), child: const SizedBox(width: 300, height: 170, child: SceneView(Scene.gate))),
                  SizedBox(
                    width: 110,
                    height: 110,
                    child: CircularProgressIndicator(
                      value: _shown / analysisSteps.length,
                      strokeWidth: 5,
                      color: Sys.accent,
                      backgroundColor: Sys.accent.withAlpha(30),
                    ),
                  ),
                  Icon(Icons.memory, color: Sys.accent, size: 44, shadows: Sys.glow(Sys.accent, 14)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text('SİSTEM SENİ ANALİZ EDİYOR', style: Sys.header(null, 15)),
            const SizedBox(height: 18),
            for (var i = 0; i < _shown && i < analysisSteps.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check, size: 15, color: i == analysisSteps.length - 1 ? Sys.gold : Sys.green),
                    const SizedBox(width: 8),
                    Text(analysisSteps[i],
                        style: TextStyle(
                            color: i == analysisSteps.length - 1 ? Sys.gold : Sys.text,
                            fontWeight: i == analysisSteps.length - 1 ? FontWeight.w900 : FontWeight.w500)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
