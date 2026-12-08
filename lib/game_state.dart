import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'content.dart';
import 'models.dart';
import 'theme.dart';

// ═════════════════════════ UNVANLAR ═════════════════════════

class TitleDef {
  final String id;
  final String name;
  final String desc;
  final bool hidden;
  final bool Function(GameState g) cond;
  TitleDef(this.id, this.name, this.desc, this.cond, {this.hidden = false});
}

bool _never(GameState g) => false;

final List<TitleDef> titleDefs = [
  TitleDef('ilk_kan', 'İlk Kan', 'İlk görevini tamamla.', (g) => g.player!.questsDone >= 1),
  TitleDef('demir_irade', 'Demir İrade', '7 günlük seri.', (g) => g.bestStreakLive >= 7),
  TitleDef('aliskanlik', 'Alışkanlık Avcısı', '21 günlük seri.', (g) => g.bestStreakLive >= 21),
  TitleDef('kirilmaz', 'Kırılmaz Zincir', '45 günlük seri.', (g) => g.bestStreakLive >= 45),
  TitleDef('uyanmis', 'Uyanmış', '66 günlük programı bitir.', _never),
  TitleDef('yuz_kesik', 'Yüz Kesik', '100 görev tamamla.', (g) => g.player!.questsDone >= 100),
  TitleDef('bin_kesik', 'Bin Kesik', '1000 görev tamamla.', (g) => g.player!.questsDone >= 1000),
  TitleDef('boss_avcisi', 'Boss Avcısı', 'İlk bossunu devir.', (g) => g.player!.bossesDefeated >= 1),
  TitleDef('boss_efendisi', 'Boss Efendisi', '5 boss devir.', (g) => g.player!.bossesDefeated >= 5),
  TitleDef('zindan_ustasi', 'Zindan Ustası', '10 saat odak.', (g) => g.player!.focusMinutes >= 600),
  TitleDef('zindan_kesisi', 'Zindan Keşişi', '50 saat odak.', (g) => g.player!.focusMinutes >= 3000,
      hidden: true),
  TitleDef('celik_beden', 'Çelik Beden', 'STR 50.', (g) => g.stat(Stat.str) >= 50),
  TitleDef('bilge', 'Bilge', 'INT 50.', (g) => g.stat(Stat.intel) >= 50),
  TitleDef('yikilmaz', 'Yıkılmaz', 'DIS 50.', (g) => g.stat(Stat.dis) >= 50),
  TitleDef('olumsuz', 'Ölümsüz', 'VIT 50.', (g) => g.stat(Stat.vit) >= 50),
  TitleDef('keskin_goz', 'Keskin Göz', 'FOC 50.', (g) => g.stat(Stat.foc) >= 50),
  TitleDef('yukselen', 'Yükselen', 'D-Rütbe (Sv. 10).', (g) => g.level >= 10),
  TitleDef('golge', 'Gölge Savaşçı', 'C-Rütbe (Sv. 20).', (g) => g.level >= 20),
  TitleDef('komutan', 'Komutan', 'B-Rütbe (Sv. 35).', (g) => g.level >= 35),
  TitleDef('efsane', 'Efsane', 'S-Rütbe (Sv. 70).', (g) => g.level >= 70, hidden: true),
  TitleDef('hedef_avcisi', 'Hedef Avcısı', 'İlk ana hedefini bitir.', (g) => g.player!.goalsDone >= 1),
  TitleDef('hayal_mimari', 'Hayal Mimarı', '5 ana hedef bitir.', (g) => g.player!.goalsDone >= 5),
  TitleDef('hazine', 'Hazine Avcısı', '10 sandık aç.', (g) => g.player!.chestsOpened >= 10),
  TitleDef('kronikci', 'Kronikçi', '30 gün günlük yaz.', (g) => g.player!.journalCount >= 30),
  TitleDef('meydan', 'Meydan Okuyan', '20 meydan okuma tamamla.', (g) => g.player!.challengesDone >= 20),
  TitleDef('gece_kusu', 'Gece Kuşu', 'Gizli. Gecenin karanlığında savaş.', _never, hidden: true),
  TitleDef('safak', 'Şafak Savaşçısı', 'Gizli. Güneşten önce uyan.', _never, hidden: true),
  TitleDef('arsivci', 'Arşivci', 'Gizli. Tüm Kayıp Kayıtları oku.', _never, hidden: true),
];

TitleDef? titleById(String id) {
  for (final t in titleDefs) {
    if (t.id == id) return t;
  }
  return null;
}

class TapResult {
  final bool completed;
  final bool undone;
  final int xp;
  final String? msg;
  TapResult({this.completed = false, this.undone = false, this.xp = 0, this.msg});
}

enum SkillStatus { owned, available, noPoints, locked }

// ═════════════════════════ OYUN DURUMU ═════════════════════════

class GameState extends ChangeNotifier {
  static const _key = 'uyanis_state_v1';
  static const programLength = 66;

  SharedPreferences? _prefs;
  bool loaded = false;

  Player? player;
  List<Quest> quests = [];
  Map<String, DayLog> logs = {};
  List<Boss> bosses = [];
  List<Goal> goals = [];
  List<Chest> chests = [];
  Set<String> claimed = {};
  String? lastEvaluated;
  FocusSession? focus;

  // V3
  Profile? profile;
  List<Course> courses = [];
  List<Deadline> deadlines = [];
  List<Contact> contacts = [];
  List<QuitHabit> habits = [];
  List<Workout> workouts = [];
  List<Advice> advices = [];

  final List<SysEvent> events = [];
  final _rng = Random();

  // ─────────── Kalıcılık ───────────

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    final raw = _prefs!.getString(_key);
    if (raw != null) {
      try {
        _fromJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (e) {
        debugPrint('Kayıt okunamadı: $e');
      }
    }
    loaded = true;
    if (player != null) {
      refreshDay();
    } else {
      notifyListeners();
    }
  }

  Map<String, dynamic> _toJson() => {
        'version': 2,
        'player': player?.toJson(),
        'quests': quests.map((q) => q.toJson()).toList(),
        'logs': logs.values.map((l) => l.toJson()).toList(),
        'bosses': bosses.map((b) => b.toJson()).toList(),
        'goals': goals.map((g) => g.toJson()).toList(),
        'chests': chests.map((c) => c.toJson()).toList(),
        'claimed': claimed.toList(),
        'lastEvaluated': lastEvaluated,
        'focus': focus?.toJson(),
        'profile': profile?.toJson(),
        'courses': courses.map((e) => e.toJson()).toList(),
        'deadlines': deadlines.map((e) => e.toJson()).toList(),
        'contacts': contacts.map((e) => e.toJson()).toList(),
        'habits': habits.map((e) => e.toJson()).toList(),
        'workouts': workouts.map((e) => e.toJson()).toList(),
        'advices': advices.map((e) => e.toJson()).toList(),
      };

  List<T> _list<T>(dynamic raw, T Function(Map<String, dynamic>) f) =>
      (raw as List? ?? []).map((e) => f((e as Map).cast<String, dynamic>())).toList();

  void _fromJson(Map<String, dynamic> j) {
    final pj = j['player'];
    final newPlayer = pj == null ? null : Player.fromJson((pj as Map).cast<String, dynamic>());
    final newQuests = _list(j['quests'], Quest.fromJson);
    final newLogs = <String, DayLog>{};
    for (final l in _list(j['logs'], DayLog.fromJson)) {
      newLogs[l.date] = l;
    }
    final newBosses = _list(j['bosses'], Boss.fromJson);
    final newGoals = _list(j['goals'], Goal.fromJson);
    final newChests = _list(j['chests'], Chest.fromJson);
    final newClaimed = (j['claimed'] as List? ?? []).map((e) => e as String).toSet();
    final fj = j['focus'];
    final newFocus = fj == null ? null : FocusSession.fromJson((fj as Map).cast<String, dynamic>());
    final prj = j['profile'];
    final newProfile = prj == null ? null : Profile.fromJson((prj as Map).cast<String, dynamic>());
    final newCourses = _list(j['courses'], Course.fromJson);
    final newDeadlines = _list(j['deadlines'], Deadline.fromJson);
    final newContacts = _list(j['contacts'], Contact.fromJson);
    final newHabits = _list(j['habits'], QuitHabit.fromJson);
    final newWorkouts = _list(j['workouts'], Workout.fromJson);
    final newAdvices = _list(j['advices'], Advice.fromJson);

    player = newPlayer;
    quests = newQuests;
    logs = newLogs;
    bosses = newBosses;
    goals = newGoals;
    chests = newChests;
    claimed = newClaimed;
    lastEvaluated = j['lastEvaluated'] as String?;
    focus = newFocus;
    profile = newProfile;
    courses = newCourses;
    deadlines = newDeadlines;
    contacts = newContacts;
    habits = newHabits;
    workouts = newWorkouts;
    advices = newAdvices;
    if (player != null) Sys.current = themeById(player!.theme);
  }

  void _save() => _prefs?.setString(_key, jsonEncode(_toJson()));

  void _commit() {
    _save();
    notifyListeners();
  }

  String exportJson() => const JsonEncoder.withIndent('  ').convert(_toJson());

  bool importJson(String raw) {
    try {
      final decoded = jsonDecode(raw.trim()) as Map<String, dynamic>;
      if (decoded['player'] == null) return false;
      _fromJson(decoded);
      refreshDay();
      return true;
    } catch (e) {
      debugPrint('İçe aktarma hatası: $e');
      return false;
    }
  }

  Future<void> resetAll() async {
    await _prefs?.remove(_key);
    player = null;
    quests = [];
    logs = {};
    bosses = [];
    goals = [];
    chests = [];
    claimed = {};
    lastEvaluated = null;
    focus = null;
    profile = null;
    courses = [];
    deadlines = [];
    contacts = [];
    habits = [];
    workouts = [];
    advices = [];
    events.clear();
    Sys.current = themeDefs.first;
    notifyListeners();
  }

  // ─────────── Yardımcılar ───────────

  String newId() => '${DateTime.now().microsecondsSinceEpoch}${_rng.nextInt(9999)}';
  T pick<T>(List<T> list) => list[_rng.nextInt(list.length)];

  String get todayKey => dateKey(today());
  DayLog logFor(String k) => logs.putIfAbsent(k, () => DayLog(k));
  DayLog get todayLog => logFor(todayKey);

  int get level => levelInfo(player?.totalXp ?? 0).level;
  Rank get rank => rankForLevel(level);
  int stat(Stat s) => player?.stats[s] ?? 0;
  bool has(String skill) => player?.skills.contains(skill) ?? false;

  int get programDay => daysBetween(parseKey(player!.programStart), today()) + 1;

  double get xpMultiplier =>
      1.0 + (has('xp1') ? 0.10 : 0) + (has('xp2') ? 0.15 : 0) + (has('monarch') ? 0.30 : 0);

  List<Quest> get activeQuests => quests.where((q) => !q.archived && q.oneTimeDate == null).toList();

  List<Quest> questsOn(DateTime day) {
    final list = quests.where((q) => q.scheduledOn(day)).toList();
    list.sort((a, b) {
      if (a.mandatory != b.mandatory) return a.mandatory ? -1 : 1;
      return b.rank.index.compareTo(a.rank.index);
    });
    return list;
  }

  bool _clearedOn(DateTime day, DayLog log) {
    final mandatory = quests.where((q) => q.mandatory && q.scheduledOn(day)).toList();
    if (mandatory.isEmpty) return log.done.isNotEmpty;
    return mandatory.every((q) => log.done.contains(q.id));
  }

  bool get todayCleared => _clearedOn(today(), todayLog);
  int get liveStreak => (player?.streak ?? 0) + (todayCleared ? 1 : 0);
  int get bestStreakLive => max(player?.bestStreak ?? 0, liveStreak);
  bool get penaltyActive => player?.penaltyDate == todayKey && !todayLog.penaltyDone;

  Boss? get activeBoss {
    for (final b in bosses) {
      if (b.status == 'active') return b;
    }
    return null;
  }

  int clearedInProgram() {
    final start = parseKey(player!.programStart);
    var n = 0;
    for (var i = 0; i < programLength; i++) {
      if (logs[dateKey(addDays(start, i))]?.status == 'cleared') n++;
    }
    return n;
  }

  SysEvent? takeEvent() => events.isEmpty ? null : events.removeAt(0);

  // ─────────── Rozetler (menüdeki merak işaretleri) ───────────

  List<LoreChapter> get unlockedLore => loreChapters.where((c) => c.level <= level).toList();
  int get unreadLore => unlockedLore.where((c) => !player!.loreRead.contains(c.id)).length;
  int get availableSkills => skillDefs.where((s) => skillStatus(s) == SkillStatus.available).length;
  int get readyChallenges =>
      dailyFor(today()).where((c) => challengeReady(c, false)).length +
      weeklyFor(today()).where((c) => challengeReady(c, true)).length;

  // ─────────── Oyun başlatma ───────────

  void startGame({required String name, required List<Quest> starter, required bool hardMode}) {
    player = Player(name: name, programStart: todayKey, hardMode: hardMode);
    quests = starter;
    logs = {};
    bosses = [];
    goals = [];
    chests = [Chest(newId(), Rarity.rare, 'Uyanış hediyesi')];
    claimed = {};
    focus = null;
    lastEvaluated = dateKey(addDays(today(), -1));
    Sys.current = themeDefs.first;
    events.add(SysEvent(
      EventKind.info,
      'OYUNCU KAYDEDİLDİ',
      'Hoş geldin, $name.\n66 günlük uyanış programı başladı.\n\n'
          'Envanterinde bir NADİR SANDIK var.\nMenü → Sandıklar.',
    ));
    _commit();
  }

  // ─────────── XP / seviye ───────────

  void _gainXp(int amount, {bool hitBoss = true, bool counted = false}) {
    final p = player!;
    p.totalXp = max(0, p.totalXp + amount);
    if (counted) {
      todayLog.xp += amount;
      todayLog.bump('xp', amount);
    }
    final now = levelInfo(p.totalXp).level;
    if (now > p.peakLevel) {
      final from = p.peakLevel;
      final diff = now - from;
      p.peakLevel = now;
      p.freePoints += diff * 3;
      p.skillPoints += diff;
      final rewards = <String>[];
      for (var l = from + 1; l <= now; l++) {
        final r = l % 10 == 0 ? Rarity.legendary : (l % 5 == 0 ? Rarity.epic : Rarity.rare);
        _addChest(r, 'Seviye $l');
        rewards.add('${r.label} sandık');
      }
      final oldRank = rankForLevel(from);
      final newRank = rankForLevel(now);
      final rankLine = oldRank != newRank ? '\n\nYENİ RÜTBE: ${newRank.hunterName}' : '';
      final newLore = loreChapters.where((c) => c.level > from && c.level <= now).toList();
      final loreLine = newLore.isEmpty ? '' : '\n\nYeni Kayıp Kayıt açıldı: ${newLore.first.title}';
      events.add(SysEvent(
        EventKind.levelUp,
        'SEVİYE ATLADIN',
        '+${diff * 3} stat puanı  ·  +$diff yetenek puanı\n${rewards.join(', ')}$rankLine$loreLine\n\n${pick(levelUpLines)}',
        level: now,
      ));
    }
    if (hitBoss && amount != 0) _damageBoss(amount);
  }

  void _addChest(Rarity r, String source) => chests.add(Chest(newId(), r, source));

  int _penaltyXp() {
    final base = 30 + level * 5;
    return has('resist') ? base ~/ 2 : base;
  }

  // ─────────── Görevler ───────────

  bool _mastery(Stat s) => switch (s) {
        Stat.str => has('str_m'),
        Stat.intel => has('int_m'),
        Stat.dis => has('dis_m'),
        Stat.vit => has('vit_m'),
        Stat.foc => has('foc_m'),
      };

  /// Göreve dokunuldu: sayaçlıysa ilerletir, değilse tamamlar. Tamamlanmışsa geri alır.
  TapResult tapQuest(Quest q) {
    final log = todayLog;
    if (log.done.contains(q.id)) {
      _undoQuest(q, log);
      _commit();
      return TapResult(undone: true);
    }
    if (q.counted) {
      final cur = (log.progress[q.id] ?? 0) + q.step;
      if (cur < q.target) {
        log.progress[q.id] = cur;
        _commit();
        return TapResult(msg: '${q.title}: $cur / ${q.target} ${q.unit}');
      }
      log.progress[q.id] = q.target;
    }
    final xp = _completeQuest(q, log);
    _afterAction();
    return TapResult(
      completed: true,
      xp: xp,
      msg: '${pick(questDoneLines)}  +$xp XP',
    );
  }

  /// Sayaçlı görevi direkt tamamla
  TapResult completeQuestFully(Quest q) {
    final log = todayLog;
    if (log.done.contains(q.id)) return TapResult();
    log.progress[q.id] = q.target;
    final xp = _completeQuest(q, log);
    _afterAction();
    return TapResult(completed: true, xp: xp, msg: '${pick(questDoneLines)}  +$xp XP');
  }

  void resetQuest(Quest q) {
    final log = todayLog;
    if (log.done.contains(q.id)) _undoQuest(q, log);
    log.progress.remove(q.id);
    _commit();
  }

  int _completeQuest(Quest q, DayLog log) {
    final p = player!;
    final wasCleared = todayCleared;
    final firstOfDay = log.done.isEmpty;
    var mult = xpMultiplier;
    if (firstOfDay && has('second_wind')) mult += 1.0;
    var xp = (q.rank.xp * mult).round();
    if (p.boostQuests > 0) {
      xp *= 2;
      p.boostQuests--;
    }
    final gain = q.rank.statGain + (_mastery(q.stat) ? 1 : 0);
    log.done.add(q.id);
    log.questXp[q.id] = xp;
    log.counters['gain:${q.id}'] = gain;
    p.stats[q.stat] = (p.stats[q.stat] ?? 0) + gain;
    p.questsDone++;
    log.bump('quests');
    log.bump(q.stat.name);
    log.bump('area:${q.area.name}');
    if (q.rank.index >= Rank.a.index) log.bump('hard');
    if (q.oneTimeDate != null) log.bump('side');
    _gainXp(xp, counted: true);

    final h = DateTime.now().hour;
    if (h < 4) _grantTitle('gece_kusu');
    if (h >= 4 && h < 7) _grantTitle('safak');

    if (!wasCleared && todayCleared) _onDayCleared(log);
    return xp;
  }

  void _undoQuest(Quest q, DayLog log) {
    final p = player!;
    final xp = log.questXp.remove(q.id) ?? q.rank.xp;
    final gain = log.counters.remove('gain:${q.id}') ?? q.rank.statGain;
    log.done.remove(q.id);
    log.progress.remove(q.id);
    p.stats[q.stat] = max(0, (p.stats[q.stat] ?? 0) - gain);
    p.questsDone = max(0, p.questsDone - 1);
    log.bump('quests', -1);
    log.bump(q.stat.name, -1);
    log.bump('area:${q.area.name}', -1);
    if (q.rank.index >= Rank.a.index) log.bump('hard', -1);
    if (q.oneTimeDate != null) log.bump('side', -1);
    _gainXp(-xp, counted: true);
  }

  void _onDayCleared(DayLog log) {
    if (log.counter('clearReward') > 0) return;
    log.counters['clearReward'] = 1;
    final lines = <String>['Sıradan sandık'];
    _addChest(Rarity.common, 'Temiz gün');
    if (has('collector')) {
      _addChest(Rarity.common, 'Koleksiyoncu');
      lines.add('Sıradan sandık (Koleksiyoncu)');
    }
    final s = liveStreak;
    if (const [7, 14, 21, 30, 45, 66, 100].contains(s)) {
      final r = s >= 66 ? Rarity.legendary : Rarity.epic;
      _addChest(r, '$s günlük seri');
      lines.add('${r.label} sandık ($s gün serisi!)');
    }
    events.add(SysEvent(
      EventKind.info,
      'GÜNLÜK GÖREV TAMAMLANDI',
      'Zorunlu görevler bitti. Ceza yok.\nSeri: $s gün\n\nÖdül: ${lines.join(', ')}',
    ));
  }

  void completePenalty() {
    final p = player!;
    todayLog.penaltyDone = true;
    p.stats[Stat.dis] = (p.stats[Stat.dis] ?? 0) + 2;
    events.add(SysEvent(EventKind.info, 'CEZA TAMAMLANDI', 'Hayatta kaldın.\nDIS +2\n\nBir daha düşme.'));
    _afterAction();
  }

  void addQuest(Quest q) {
    quests.add(q);
    _commit();
  }

  void updateQuest() => _commit();

  void archiveQuest(Quest q) {
    q.archived = true;
    _commit();
  }

  void addSideQuest(String title, Stat stat, Rank rank, {int target = 1, String unit = '', Area? area}) {
    quests.add(Quest(
      id: newId(),
      title: title,
      stat: stat,
      rank: rank,
      oneTimeDate: todayKey,
      target: target,
      unit: unit,
      area: area,
    ));
    _commit();
  }

  bool hasQuestTitled(String title) => activeQuests.any((q) => q.title == title);

  void addFromLibrary(LibQuest l, {bool mandatory = false}) {
    quests.add(Quest(
      id: newId(),
      title: l.title,
      stat: l.stat,
      rank: l.rank,
      mandatory: mandatory,
      target: l.target,
      unit: l.unit,
      category: l.cat,
      area: l.area,
    ));
    _commit();
  }

  void allocatePoint(Stat s) {
    final p = player!;
    if (p.freePoints <= 0) return;
    p.freePoints--;
    p.stats[s] = (p.stats[s] ?? 0) + 1;
    _afterAction();
  }

  void _afterAction() {
    _checkTitles();
    _checkUnlocks();
    _commit();
  }

  // ─────────── Savaş günlüğü ───────────

  /// Günlük yazısını kaydeder. Günün ilk yazısıysa ödül verir ve true döner.
  bool saveJournal(String text) {
    final log = todayLog;
    final first = log.journal.trim().isEmpty && text.trim().isNotEmpty;
    log.journal = text.trim();
    if (first) {
      player!.journalCount++;
      log.bump('journal');
      log.bump('area:purpose');
      _gainXp(15, counted: true);
      player!.stats[Stat.foc] = stat(Stat.foc) + 1;
    }
    _afterAction();
    return first;
  }

  // ─────────── Ana hedefler ───────────

  void addGoal(Goal g) {
    goals.add(g);
    events.add(SysEvent(EventKind.info, 'YENİ ANA HEDEF', '${g.title}\n${g.milestones.length} adım\n\n'
        'Her adım +XP. Hedefi bitirirsen EPİK SANDIK.'));
    _commit();
  }

  void saveGoals() => _commit();

  void deleteGoal(Goal g) {
    goals.remove(g);
    _commit();
  }

  String? toggleMilestone(Goal g, Milestone m) {
    final p = player!;
    final xp = has('scholar') ? 50 : 25;
    String? msg;
    if (m.done) {
      m.done = false;
      p.stats[g.stat] = max(0, stat(g.stat) - 1);
      todayLog.bump('milestone', -1);
      todayLog.bump('area:${areaFromStat(g.stat).name}', -1);
      _gainXp(-xp, counted: true);
      if (g.status == 'done') {
        g.status = 'active';
        g.doneAt = null;
        p.goalsDone = max(0, p.goalsDone - 1);
      }
    } else {
      m.done = true;
      p.stats[g.stat] = stat(g.stat) + 1;
      todayLog.bump('milestone');
      todayLog.bump('area:${areaFromStat(g.stat).name}');
      _gainXp(xp, counted: true);
      msg = 'Adım tamamlandı  +$xp XP  ·  ${g.stat.code} +1';
      if (g.milestones.every((x) => x.done) && g.status != 'done') {
        g.status = 'done';
        g.doneAt = todayKey;
        p.goalsDone++;
        _addChest(Rarity.epic, 'Hedef: ${g.title}');
        _gainXp(g.rewardXp);
        events.add(SysEvent(
          EventKind.chest,
          'ANA HEDEF TAMAMLANDI',
          '${g.title}\n\n+${g.rewardXp} XP\nEpik sandık kazandın.',
        ));
      }
    }
    _afterAction();
    return msg;
  }

  // ─────────── Sandıklar ───────────

  ChestReward openChest(Chest c) {
    final p = player!;
    chests.remove(c);
    var r = c.rarity;
    var upgraded = false;
    if (has('lucky') && r != Rarity.legendary && _rng.nextDouble() < 0.25) {
      r = Rarity.values[r.index + 1];
      upgraded = true;
    }
    p.chestsOpened++;
    final reward = _rollReward(r);
    _afterAction();
    if (!upgraded) return reward;
    return ChestReward(reward.rarity, reward.icon, reward.title, '${reward.detail}\n\n✦ Şans Tılsımı sandığı yükseltti!');
  }

  ChestReward _rollReward(Rarity r) {
    final p = player!;
    final roll = _rng.nextDouble();
    ChestReward xpReward(int lo, int hi) {
      final x = lo + _rng.nextInt(hi - lo + 1);
      _gainXp(x);
      return ChestReward(r, Icons.bolt, '+$x XP', 'Saf deneyim. Bossa da hasar verdi.');
    }

    if (r == Rarity.common) {
        if (roll < 0.55) return xpReward(30, 60);
        if (roll < 0.85) {
          final s = pick(Stat.values);
          p.stats[s] = stat(s) + 1;
          return ChestReward(r, Icons.trending_up, '${s.code} +1', '${s.label} kalıcı olarak arttı.');
        }
        p.boostQuests += 2;
        return ChestReward(r, Icons.science_outlined, 'XP İksiri', 'Sonraki 2 görev 2x XP verir.');
    }
    if (r == Rarity.rare) {
        if (roll < 0.40) return xpReward(80, 150);
        if (roll < 0.65) {
          p.freePoints += 2;
          return ChestReward(r, Icons.trending_up, '+2 Stat Puanı', 'Durum ekranından dağıt.');
        }
        if (roll < 0.85) {
          p.shields += 1;
          return ChestReward(r, Icons.security, 'Seri Kalkanı', 'Bir gün kaçırırsan serin kırılmaz.');
        }
        p.boostQuests += 3;
        return ChestReward(r, Icons.science_outlined, 'Büyük XP İksiri', 'Sonraki 3 görev 2x XP verir.');
    }
    if (r == Rarity.epic) {
        if (roll < 0.25 && !p.themes.contains('frost')) {
          _unlockTheme('frost', silent: true);
          return ChestReward(r, Icons.palette_outlined, 'TEMA: Buz Kalbi', 'Yeni renk teması açıldı. Menü → Temalar.');
        }
        if (roll < 0.55) return xpReward(200, 350);
        if (roll < 0.80) {
          p.skillPoints += 1;
          return ChestReward(r, Icons.auto_awesome, '+1 Yetenek Puanı', 'Yetenek ağacında kullan.');
        }
        p.boostQuests += 5;
        p.shields += 1;
        return ChestReward(r, Icons.science_outlined, 'Savaş Paketi', '5 görev 2x XP + 1 seri kalkanı.');
    }
    // Efsanevi
    if (roll < 0.35 && !p.themes.contains('inferno')) {
          _unlockTheme('inferno', silent: true);
          return ChestReward(r, Icons.palette_outlined, 'TEMA: Cehennem Ateşi', 'Efsanevi tema açıldı. Menü → Temalar.');
        }
        if (roll < 0.65) return xpReward(500, 800);
        p.skillPoints += 2;
        p.freePoints += 3;
        return ChestReward(r, Icons.auto_awesome, 'Kadim Güç', '+2 yetenek puanı, +3 stat puanı.');
  }

  // ─────────── Günlük giriş ───────────

  bool get canClaimLogin => player != null && player!.lastLogin != todayKey;

  int get nextLoginDay {
    final p = player!;
    final y = dateKey(addDays(today(), -1));
    return p.lastLogin == y ? (p.loginDay % 7) + 1 : 1;
  }

  String claimLogin() {
    final p = player!;
    if (!canClaimLogin) return '';
    final d = nextLoginDay;
    p.loginDay = d;
    p.lastLogin = todayKey;
    switch (d) {
      case 1:
        _gainXp(30);
      case 2:
        _addChest(Rarity.common, 'Giriş ödülü');
      case 3:
        _gainXp(60);
      case 4:
        _addChest(Rarity.common, 'Giriş ödülü');
      case 5:
        p.freePoints += 1;
      case 6:
        _addChest(Rarity.rare, 'Giriş ödülü');
      default:
        _addChest(Rarity.epic, 'Giriş ödülü');
    }
    _afterAction();
    return 'Gün $d ödülü: ${loginRewards[d - 1]}';
  }

  // ─────────── Meydan okumalar ───────────

  int _seed(String s) => s.codeUnits.fold(7, (a, b) => (a * 31 + b) & 0x7fffffff);

  List<ChallengeDef> dailyFor(DateTime d) {
    final list = List<ChallengeDef>.from(dailyChallenges)..shuffle(Random(_seed(dateKey(d))));
    return list.take(3).toList();
  }

  List<ChallengeDef> weeklyFor(DateTime d) {
    final list = List<ChallengeDef>.from(weeklyChallenges)..shuffle(Random(_seed('w${weekKey(d)}')));
    return list.take(3).toList();
  }

  int challengeProgress(ChallengeDef c, bool weekly) {
    final t = today();
    if (!weekly) {
      if (c.counter == 'clear') return todayCleared ? 1 : 0;
      return todayLog.counter(c.counter);
    }
    var sum = 0;
    final start = weekStart(t);
    for (var i = 0; i < 7; i++) {
      final d = addDays(start, i);
      if (d.isAfter(t)) break;
      final k = dateKey(d);
      if (c.counter == 'clear') {
        if (k == todayKey) {
          if (todayCleared) sum++;
        } else if (logs[k]?.status == 'cleared') {
          sum++;
        }
      } else {
        sum += logs[k]?.counter(c.counter) ?? 0;
      }
    }
    return sum;
  }

  String _claimKey(ChallengeDef c, bool weekly) =>
      weekly ? 'W${weekKey(today())}:${c.id}' : '$todayKey:${c.id}';

  bool isClaimed(ChallengeDef c, bool weekly) => claimed.contains(_claimKey(c, weekly));

  bool challengeReady(ChallengeDef c, bool weekly) =>
      !isClaimed(c, weekly) && challengeProgress(c, weekly) >= c.target;

  bool claimChallenge(ChallengeDef c, bool weekly) {
    if (!challengeReady(c, weekly)) return false;
    claimed.add(_claimKey(c, weekly));
    player!.challengesDone++;
    _addChest(c.reward, weekly ? 'Haftalık meydan okuma' : 'Günlük meydan okuma');
    _afterAction();
    return true;
  }

  // ─────────── Gün değerlendirme ───────────

  void refreshDay() {
    if (player == null) return;
    _evaluateDays();
    _weeklyShield();
    _checkHabits();
    _weeklyReview();
    _checkBosses();
    _checkProgram();
    _finishFocusIfDone();
    _checkTitles();
    _checkUnlocks();
    _commit();
  }

  void _weeklyShield() {
    final p = player!;
    if (!has('shield')) return;
    final wk = weekKey(today());
    if (p.shieldWeek != wk) {
      p.shieldWeek = wk;
      p.shields = min(3, p.shields + 1);
    }
  }

  void _evaluateDays() {
    final p = player!;
    final t = today();
    final yesterday = addDays(t, -1);
    final start = parseKey(p.programStart);
    var cursor = lastEvaluated == null ? start : addDays(parseKey(lastEvaluated!), 1);
    if (cursor.isBefore(start)) cursor = start;

    var failedDays = 0;
    var shielded = 0;
    var extraLoss = 0;
    while (!cursor.isAfter(yesterday)) {
      final k = dateKey(cursor);
      final log = logFor(k);
      if (_clearedOn(cursor, log)) {
        log.status = 'cleared';
        p.streak++;
        p.bestStreak = max(p.bestStreak, p.streak);
      } else if (p.shields > 0) {
        p.shields--;
        log.status = 'shielded';
        shielded++;
      } else {
        log.status = 'failed';
        p.streak = 0;
        failedDays++;
      }
      if (p.hardMode && p.penaltyDate == k && !log.penaltyDone) extraLoss += _penaltyXp();
      cursor = addDays(cursor, 1);
    }
    if (lastEvaluated == null || dateKey(yesterday).compareTo(lastEvaluated!) > 0) {
      lastEvaluated = dateKey(yesterday);
    }

    if (shielded > 0) {
      events.add(SysEvent(
        EventKind.shield,
        'KALKAN DEVREDE',
        '$shielded gün kaçırıldı ama seri kalkanı seni korudu.\nSeri korundu: ${p.streak} gün\nKalan kalkan: ${p.shields}',
      ));
    }
    if (failedDays > 0) {
      var text = failedDays == 1
          ? 'Dün zorunlu görevler tamamlanmadı.\nSeri sıfırlandı.'
          : '$failedDays gün görevler tamamlanmadı.\nSeri sıfırlandı.';
      if (p.hardMode) {
        final loss = _penaltyXp() * min<int>(failedDays, 3) + extraLoss;
        _gainXp(-loss, hitBoss: false);
        p.penaltyDate = dateKey(t);
        text += '\n\nZOR MOD: -$loss XP\nBugün CEZA GÖREVİ aktif.';
      }
      final why = profile?.why ?? '';
      if (why.isNotEmpty) text += '\n\nUnutma neden başladığını:\n“$why”';
      events.add(SysEvent(EventKind.penalty, 'UYARI', text));
    } else if (extraLoss > 0) {
      _gainXp(-extraLoss, hitBoss: false);
      events.add(SysEvent(EventKind.penalty, 'UYARI', 'Ceza görevi tamamlanmadı.\n-$extraLoss XP'));
    }
  }

  void _checkBosses() {
    final k = todayKey;
    for (final b in bosses) {
      if (b.status == 'active' && b.deadline.compareTo(k) < 0) {
        b.status = 'failed';
        events.add(SysEvent(
          EventKind.bossFail,
          'BOSS KAÇTI',
          '${b.name} süresi doldu.\nKalan HP: ${b.hp}/${b.maxHp}\n\nDaha güçlü dön.',
        ));
      }
    }
  }

  void _checkProgram() {
    final p = player!;
    if (programDay > programLength && !p.programCompleteShown) {
      p.programCompleteShown = true;
      final cleared = clearedInProgram();
      _grantTitle('uyanmis');
      _addChest(Rarity.legendary, '66 gün');
      events.add(SysEvent(
        EventKind.program,
        '66 GÜN TAMAMLANDI',
        'Program bitti.\nBaşarılı gün: $cleared / $programLength\n\nEfsanevi sandık kazandın.\n'
            'Kayıt ekranından yeni döngü başlatabilirsin.',
      ));
    }
  }

  void restartProgram() {
    final p = player!;
    p.programStart = todayKey;
    p.cycle++;
    p.programCompleteShown = false;
    lastEvaluated = dateKey(addDays(today(), -1));
    events.add(SysEvent(EventKind.info, 'YENİ DÖNGÜ', 'Döngü ${p.cycle} başladı.\nSeviyen, statların ve eşyaların korunuyor.'));
    _commit();
  }

  // ─────────── Unvanlar & kilitler ───────────

  void _grantTitle(String id) {
    final p = player!;
    if (p.titles.contains(id)) return;
    p.titles.add(id);
    final t = titleById(id);
    if (t != null) {
      events.add(SysEvent(EventKind.title, t.hidden ? 'GİZLİ UNVAN!' : 'UNVAN KAZANILDI', '「${t.name}」\n${t.desc}'));
    }
  }

  void _checkTitles() {
    if (player == null) return;
    for (final t in titleDefs) {
      if (!player!.titles.contains(t.id) && t.cond(this)) _grantTitle(t.id);
    }
  }

  void _unlockTheme(String id, {bool silent = false}) {
    final p = player!;
    if (p.themes.contains(id)) return;
    p.themes.add(id);
    if (!silent) {
      events.add(SysEvent(EventKind.unlock, 'YENİ TEMA AÇILDI', '「${themeById(id).name}」\n\nMenü → Temalar'));
    }
  }

  void _checkUnlocks() {
    final p = player;
    if (p == null) return;
    if (level >= 10) _unlockTheme('shadow');
    if (p.bossesDefeated >= 1) _unlockTheme('crimson');
    if (bestStreakLive >= 21) _unlockTheme('emerald');
    if (p.goalsDone >= 1) _unlockTheme('sakura');
    if (level >= 50) _unlockTheme('gold');
    if (p.loreRead.length >= loreChapters.length) {
      _unlockTheme('void');
      _grantTitle('arsivci');
    }
  }

  void setActiveTitle(String? id) {
    player!.activeTitle = id;
    _commit();
  }

  void setTheme(String id) {
    final p = player!;
    if (!p.themes.contains(id)) return;
    p.theme = id;
    Sys.current = themeById(id);
    _commit();
  }

  void markLoreRead(String id) {
    if (player!.loreRead.add(id)) _afterAction();
  }

  // ─────────── Yetenekler ───────────

  SkillStatus skillStatus(SkillDef s) {
    final p = player!;
    if (p.skills.contains(s.id)) return SkillStatus.owned;
    if (level < s.level || (s.requires != null && !p.skills.contains(s.requires))) return SkillStatus.locked;
    if (p.skillPoints < s.cost) return SkillStatus.noPoints;
    return SkillStatus.available;
  }

  bool unlockSkill(SkillDef s) {
    if (skillStatus(s) != SkillStatus.available) return false;
    final p = player!;
    p.skillPoints -= s.cost;
    p.skills.add(s.id);
    if (s.id == 'shield') _weeklyShield();
    events.add(SysEvent(EventKind.unlock, 'YETENEK KAZANILDI', '「${s.name}」\n${s.desc}'));
    _afterAction();
    return true;
  }

  // ─────────── Boss ───────────

  void _damageBoss(int amount) {
    final b = activeBoss;
    if (b == null) return;
    var mult = has('slayer') ? 1.5 : 1.0;
    if (has('berserk') && b.phase >= 1) mult *= 2;
    final dmg = (amount * mult).round();
    b.damage = min(b.maxHp, max(0, b.damage + dmg));
    final ratio = b.hp / b.maxHp;
    if (b.hp > 0 && b.phase == 0 && ratio <= 0.5) {
      b.phase = 1;
      events.add(SysEvent(EventKind.bossPhase, 'BOSS ÖFKELENDİ',
          '${b.name} yarı canında!\n\nŞimdi bırakma. Saldırıya devam.'));
    }
    if (b.hp > 0 && b.phase <= 1 && ratio <= 0.2) {
      b.phase = 2;
      events.add(SysEvent(EventKind.bossPhase, 'SON NEFES', '${b.name} dizlerinin üstünde.\nSon vuruş senin.'));
    }
    if (b.damage >= b.maxHp) {
      b.status = 'defeated';
      player!.bossesDefeated++;
      final r = b.maxHp >= 1500 ? Rarity.legendary : Rarity.epic;
      _addChest(r, 'Boss: ${b.name}');
      events.add(SysEvent(
        EventKind.bossDown,
        'BOSS DEVRİLDİ',
        '${b.name} yenildi.\n\n+${b.rewardXp} XP\n${r.label} sandık kazandın.',
      ));
      _gainXp(b.rewardXp, hitBoss: false);
    }
  }

  void summonBoss({required String name, required String note, required int hp, required int days, required int kind}) {
    if (activeBoss != null) return;
    bosses.add(Boss(
      id: newId(),
      name: name,
      note: note,
      maxHp: hp,
      start: todayKey,
      deadline: dateKey(addDays(today(), days)),
      kind: kind,
    ));
    events.add(SysEvent(
      EventKind.bossPhase,
      'BOSS ORTAYA ÇIKTI',
      '$name\nForm: ${bossKinds[kind].name}\nHP: $hp  ·  Süre: $days gün\n\nKazandığın her XP bossa hasar verir.',
    ));
    _commit();
  }

  void abandonBoss() {
    activeBoss?.status = 'failed';
    _commit();
  }

  // ─────────── Zindan ───────────

  void startFocus(int minutes, Stat stat) {
    focus = FocusSession(DateTime.now().add(Duration(minutes: minutes)), minutes, stat);
    _commit();
  }

  void abandonFocus() {
    focus = null;
    _commit();
  }

  void tickFocus() {
    if (_finishFocusIfDone()) _afterAction();
  }

  bool _finishFocusIfDone() {
    final f = focus;
    if (f == null || DateTime.now().isBefore(f.endsAt)) return false;
    final p = player!;
    final statGain = max(1, f.minutes ~/ 25);
    final xp = (f.minutes * (has('focus_m') ? 1.5 : 1.0) * xpMultiplier).round();
    focus = null;
    p.focusMinutes += f.minutes;
    p.stats[f.stat] = stat(f.stat) + statGain;
    todayLog.bump('focus', f.minutes);
    todayLog.bump('area:${areaFromStat(f.stat).name}');
    events.add(SysEvent(
      EventKind.info,
      'ZİNDAN TEMİZLENDİ',
      '${f.minutes} dakika odak.\n+$xp XP  ·  ${f.stat.code} +$statGain',
    ));
    _gainXp(xp, counted: true);
    return true;
  }

  // ─────────── Ayarlar ───────────

  void setName(String name) {
    player!.name = name;
    _commit();
  }

  void setHardMode(bool v) {
    player!.hardMode = v;
    _commit();
  }

  void setPenaltyText(String v) {
    player!.penaltyText = v;
    _commit();
  }

  // ═════════════════════════ V3: TANIŞMA & KİŞİSEL PROGRAM ═════════════════════════

  static int _scaleTarget(int t, int intensity) {
    if (t <= 1) return t;
    final f = intensity == 1 ? 0.6 : (intensity == 3 ? 1.5 : 1.0);
    final v = t * f;
    final int step;
    if (t <= 10) {
      step = 1;
    } else if (t <= 100) {
      step = 5;
    } else if (t <= 1000) {
      step = 50;
    } else {
      step = 1000;
    }
    return max(1, (v / step).round() * step);
  }

  static int _project(int base, bool focus, int intensity) {
    final f = (focus ? 0.55 : 0.25) * (intensity == 1 ? 0.8 : (intensity == 3 ? 1.2 : 1.0));
    return min(98, (base + (100 - base) * f).round());
  }

  Quest _questFromLib(LibQuest l, {bool mandatory = false, int intensity = 2}) => Quest(
        id: newId(),
        title: l.title,
        stat: l.stat,
        rank: l.rank,
        mandatory: mandatory,
        target: _scaleTarget(l.target, intensity),
        unit: l.unit,
        category: l.cat,
        area: l.area,
      );

  /// Profile göre kişisel program üretir (henüz uygulamaz).
  ProgramPlan buildPlan(Profile p, {String examName = '', int examDays = 0}) {
    final perArea = p.intensity.clamp(1, 3).toInt();
    const caps = [0, 4, 7, 10];
    final cap = caps[perArea];
    final focus = p.focus.isEmpty ? {Area.purpose} : p.focus;
    final order = Area.values.toList()..sort((a, b) => (p.ratings[a] ?? 5).compareTo(p.ratings[b] ?? 5));
    final focusOrdered = order.where(focus.contains).toList();
    final chosen = <String>[];
    final mandatory = <String>{};
    final maxMandatory = p.intensity == 3 ? 3 : 2;
    for (final a in focusOrdered) {
      var n = 0;
      for (final t in areaPicks(a, p)) {
        if (n >= perArea || chosen.length >= cap) break;
        if (chosen.contains(t) || libByTitle(t) == null) continue;
        chosen.add(t);
        if (n == 0 && mandatory.length < maxMandatory) mandatory.add(t);
        n++;
      }
    }
    if (!focus.contains(Area.rest) && p.sleepHours < 6.5 && chosen.length < cap + 1 && !chosen.contains('7+ saat uyu')) {
      chosen.add('7+ saat uyu');
    }
    if (!focus.contains(Area.fuel) && chosen.length < cap + 1 && !chosen.contains('Su iç')) chosen.add('Su iç');

    final list = [
      for (final t in chosen) _questFromLib(libByTitle(t)!, mandatory: mandatory.contains(t), intensity: p.intensity),
    ];
    final goal = goalTemplateByTitle(goalForArea(focusOrdered.first, p));
    final penalty = p.exerciseDays >= 3
        ? '100 şınav + 100 mekik + 5 km koşu'
        : (p.exerciseDays >= 1 ? '50 şınav + 50 squat + 30 dk tempolu yürüyüş' : '30 şınav + 20 dk tempolu yürüyüş');
    final baseline = {for (final a in Area.values) a: Profile.baselineFromRating(p.ratings[a] ?? 5)};
    final projected = {for (final a in Area.values) a: _project(baseline[a]!, focus.contains(a), p.intensity)};
    final name = examName.trim();
    return ProgramPlan(
      quests: list,
      goal: goal,
      bossName: name.isEmpty ? null : name,
      bossDays: examDays,
      penalty: penalty,
      baseline: baseline,
      projected: projected,
    );
  }

  /// [days] gün sonra statların tahmini (%75 tamamlama varsayımıyla)
  Map<Stat, int> projectStats(List<Quest> qs, Map<Stat, int> from, int days) {
    final res = {...from};
    for (final q in qs) {
      if (q.oneTimeDate != null || q.archived) continue;
      final gain = (q.rank.statGain * q.weekdays.length * days / 7 * 0.75).round();
      res[q.stat] = (res[q.stat] ?? 0) + gain;
    }
    return res;
  }

  void applyProgram({
    required Profile p,
    required ProgramPlan plan,
    required String name,
    required bool hardMode,
    bool replaceQuests = true,
  }) {
    final isNew = player == null;
    p.baseline = plan.baseline;
    p.createdAt = todayKey;
    profile = p;
    if (isNew) {
      player = Player(name: name, programStart: todayKey, hardMode: hardMode, penaltyText: plan.penalty);
      quests = [];
      logs = {};
      bosses = [];
      goals = [];
      chests = [Chest(newId(), Rarity.rare, 'Uyanış hediyesi')];
      claimed = {};
      focus = null;
      Sys.current = themeDefs.first;
    } else {
      final pl = player!;
      pl.name = name;
      pl.hardMode = hardMode;
      pl.penaltyText = plan.penalty;
      pl.programStart = todayKey;
      pl.programCompleteShown = false;
      _addChest(Rarity.epic, 'Yeni program');
    }
    lastEvaluated = dateKey(addDays(today(), -1));
    player!.startStats = {...player!.stats};
    if (replaceQuests) {
      for (final q in quests) {
        if (q.oneTimeDate == null) q.archived = true;
      }
    }
    for (final q in plan.quests) {
      if (!hasQuestTitled(q.title)) quests.add(q);
    }
    final gt = plan.goal;
    if (gt != null && !goals.any((g) => g.title == gt.title && g.status == 'active')) {
      goals.add(Goal(
        id: newId(),
        title: gt.title,
        why: p.why.isNotEmpty ? p.why : gt.why,
        stat: gt.stat,
        deadline: dateKey(addDays(today(), 66)),
        milestones: [for (var i = 0; i < gt.steps.length; i++) Milestone('${newId()}$i', gt.steps[i])],
      ));
    }
    final bossName = plan.bossName;
    if (bossName != null && activeBoss == null) {
      final d = max(3, plan.bossDays);
      bosses.add(Boss(
        id: newId(),
        name: bossName,
        maxHp: d <= 7 ? 300 : (d <= 21 ? 700 : 1500),
        start: todayKey,
        deadline: dateKey(addDays(today(), d)),
        kind: 5,
      ));
    }
    final mand = plan.quests.where((q) => q.mandatory).length;
    events.add(SysEvent(
      EventKind.info,
      isNew ? 'OYUNCU KAYDEDİLDİ' : 'PROGRAM GÜNCELLENDİ',
      'Hoş geldin, $name.\n\n${plan.quests.length} günlük görev · $mand zorunlu'
          '${gt != null ? '\nİlk ana hedef: ${gt.title}' : ''}'
          '${bossName != null ? '\nİlk boss: $bossName' : ''}'
          '\n\nEnvanterinde bir sandık var. Menü → Sandıklar.',
    ));
    _commit();
  }

  void saveProfile() => _commit();

  // ═════════════════════════ V3: ALAN PUANLARI ═════════════════════════

  DateTime get _areaStart => parseKey(profile?.createdAt ?? player!.programStart);

  Map<Area, int> get baselineScores => profile?.baseline ?? {for (final a in Area.values) a: 45};

  Map<Area, int> get projectedScores {
    final pr = profile;
    final b = baselineScores;
    return {
      for (final a in Area.values) a: _project(b[a] ?? 45, pr?.focus.contains(a) ?? true, pr?.intensity ?? 2),
    };
  }

  /// Her alan için başlangıçtan bugüne günlük puan geçmişi (0..100)
  Map<Area, List<double>> areaHistory() {
    final start = _areaStart;
    final t = today();
    final days = max(0, daysBetween(start, t)) + 1;
    final hist = {for (final a in Area.values) a: <double>[]};
    final cur = {for (final a in Area.values) a: (baselineScores[a] ?? 45).toDouble()};
    final recurring = quests.where((q) => q.oneTimeDate == null && !q.archived).toList();
    for (var i = 0; i < days; i++) {
      final d = addDays(start, i);
      final log = logs[dateKey(d)];
      final isToday = i == days - 1;
      final sched = <Area, int>{};
      for (final q in recurring) {
        if (q.scheduledOn(d)) sched[q.area] = (sched[q.area] ?? 0) + 1;
      }
      for (final a in Area.values) {
        final actions = log?.counter('area:${a.name}') ?? 0;
        final sc = sched[a] ?? 0;
        double? p;
        if (sc > 0) {
          p = min(1.0, actions / sc);
        } else if (actions > 0) {
          p = 1.0;
        }
        final sl = log?.sleep;
        if (a == Area.rest && sl != null) {
          final ps = sl >= 7 ? 1.0 : (sl >= 6 ? 0.5 : 0.0);
          p = p == null ? ps : (p + ps) / 2;
        }
        if (a == Area.fuel && log != null && log.water > 0) {
          final pw = min(1.0, log.water / 8);
          p = p == null ? pw : (p + pw) / 2;
        }
        if (p != null && !(isToday && p < 0.5)) {
          cur[a] = (cur[a]! + p * 1.3 - 0.4).clamp(0.0, 100.0).toDouble();
        }
        hist[a]!.add(cur[a]!);
      }
    }
    return hist;
  }

  Map<Area, int> currentScores([Map<Area, List<double>>? h]) {
    final hist = h ?? areaHistory();
    return {for (final a in Area.values) a: hist[a]!.isEmpty ? (baselineScores[a] ?? 45) : hist[a]!.last.round()};
  }

  /// Son 7 gündeki değişim
  Map<Area, int> weeklyDelta([Map<Area, List<double>>? h]) {
    final hist = h ?? areaHistory();
    return {
      for (final a in Area.values)
        a: hist[a]!.length < 2 ? 0 : (hist[a]!.last - hist[a]![max(0, hist[a]!.length - 8)]).round(),
    };
  }

  // ═════════════════════════ V3: İÇGÖRÜLER & RAPOR ═════════════════════════

  static const _weekdayLong = ['Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar'];

  ({int xp, int quests, int clean, int focus, int days}) weekStats(DateTime anyDay) {
    final start = weekStart(anyDay);
    final t = today();
    var xp = 0, qs = 0, clean = 0, f = 0, days = 0;
    for (var i = 0; i < 7; i++) {
      final d = addDays(start, i);
      if (d.isAfter(t)) break;
      days++;
      final k = dateKey(d);
      final l = logs[k];
      if (l == null) continue;
      xp += l.xp;
      qs += l.done.length;
      f += l.counter('focus');
      if (k == todayKey ? todayCleared : l.status == 'cleared') clean++;
    }
    return (xp: xp, quests: qs, clean: clean, focus: f, days: days);
  }

  List<(IconData, String)> insights() {
    final res = <(IconData, String)>[];
    final t = today();
    final recent = <DayLog>[];
    for (var i = 1; i <= 28; i++) {
      final l = logs[dateKey(addDays(t, -i))];
      if (l != null) recent.add(l);
    }
    double avg(List<DayLog> ls, int Function(DayLog) f) =>
        ls.isEmpty ? 0 : ls.map(f).fold<int>(0, (a, b) => a + b) / ls.length;

    final good = recent.where((l) => (l.sleep ?? 0) >= 7).toList();
    final bad = recent.where((l) => l.sleep != null && l.sleep! < 7).toList();
    if (good.length >= 2 && bad.length >= 2) {
      final gq = avg(good, (l) => l.done.length);
      final bq = avg(bad, (l) => l.done.length);
      res.add((
        Icons.bedtime_outlined,
        gq >= bq
            ? '7+ saat uyuduğun günlerde ortalama ${gq.toStringAsFixed(1)} görev yapıyorsun, az uyuduğunda ${bq.toStringAsFixed(1)}. Uyku senin gizli güçlendiricin.'
            : 'Az uyuduğun günlerde daha çok görev yapmışsın (${bq.toStringAsFixed(1)} / ${gq.toStringAsFixed(1)}). Kısa vadede işe yarıyor ama uzun vadede bedelini ödetir.',
      ));
    }
    final hiE = recent.where((l) => (l.energy ?? 0) >= 4).toList();
    final loE = recent.where((l) => l.energy != null && l.energy! <= 2).toList();
    if (hiE.length >= 2 && loE.length >= 2) {
      final h = avg(hiE, (l) => l.xp);
      final lo = avg(loE, (l) => l.xp);
      res.add((
        Icons.battery_charging_full,
        'Enerjin yüksekken günde ~${h.round()} XP, düşükken ~${lo.round()} XP kazanıyorsun. Enerjini neyin düşürdüğünü günlüğüne yaz.',
      ));
    }
    final byWd = <int, List<int>>{};
    for (var i = 1; i <= 28; i++) {
      final d = addDays(t, -i);
      final l = logs[dateKey(d)];
      if (l == null) continue;
      byWd.putIfAbsent(d.weekday, () => []).add(l.xp);
    }
    if (byWd.length >= 5) {
      double a(int wd) => byWd[wd]!.fold<int>(0, (x, y) => x + y) / byWd[wd]!.length;
      final keys = byWd.keys.toList()..sort((x, y) => a(y).compareTo(a(x)));
      res.add((
        Icons.calendar_today,
        'En güçlü günün ${_weekdayLong[keys.first - 1]}, en zayıf günün ${_weekdayLong[keys.last - 1]}. Zayıf güne daha hafif görevler koy.',
      ));
    }
    final h = areaHistory();
    final sc = currentScores(h);
    final delta = weeklyDelta(h);
    final sorted = Area.values.toList()..sort((x, y) => sc[y]!.compareTo(sc[x]!));
    res.add((
      Icons.radar,
      'En güçlü alanın ${sorted.first.label} (${sc[sorted.first]}), en zayıfın ${sorted.last.label} (${sc[sorted.last]}). Sistem önerileri zayıf alana odaklanacak.',
    ));
    final riser = Area.values.toList()..sort((x, y) => delta[y]!.compareTo(delta[x]!));
    if (delta[riser.first]! > 0) {
      res.add((Icons.trending_up, 'Bu hafta en çok gelişen alanın ${riser.first.label}: +${delta[riser.first]} puan.'));
    }
    if (delta[riser.last]! < 0) {
      res.add((Icons.trending_down, '${riser.last.label} alanın bu hafta ${delta[riser.last]} puan geriledi. Bir görev ekle ya da önerilere bak.'));
    }
    final s = liveStreak;
    if (s >= 14 && s < 21) {
      res.add((Icons.local_fire_department, 'Serin $s gün. Arşive göre bırakanların çoğu 21. günde bırakıyor. Sen onlardan değilsin.'));
    }
    final moods = recent.where((l) => l.mood != null).toList();
    if (moods.length >= 5) {
      final m = avg(moods, (l) => l.mood!);
      if (m < 2.6) {
        res.add((
          Icons.favorite_border,
          'Son haftalarda ruh halin düşük görünüyor. Yüklenme; dinlenme görevleri de görevdir. Güvendiğin biriyle konuşmak da güçtür.',
        ));
      }
    }
    final tw = weekStats(t);
    final lw = weekStats(addDays(t, -7));
    if (lw.xp > 0) {
      final pct = ((tw.xp - lw.xp) * 100 / lw.xp).round();
      res.add((
        pct >= 0 ? Icons.north_east : Icons.south_east,
        pct >= 0 ? 'Bu hafta geçen haftadan %$pct daha fazla XP topladın.' : 'Bu hafta geçen haftanın %${-pct} gerisindesin. Hâlâ zaman var.',
      ));
    }
    if (recent.length < 5) {
      res.add((Icons.info_outline, 'Veri topladıkça sistem seni daha iyi tanıyacak. Her gün kontrol formunu doldur.'));
    }
    return res;
  }

  // ═════════════════════════ V3: HAFTALIK ANALİZ & ÖNERİLER ═════════════════════════

  void _weeklyReview() {
    final p = player!;
    final wk = weekKey(today());
    if (p.lastReview == wk) return;
    p.lastReview = wk;
    final lastStart = addDays(weekStart(today()), -7);
    if (daysBetween(parseKey(p.programStart), addDays(lastStart, 6)) < 3) return;

    final out = <Advice>[];
    var schedAll = 0, doneAll = 0;
    for (final q in activeQuests) {
      var sc = 0, dn = 0;
      for (var i = 0; i < 7; i++) {
        final d = addDays(lastStart, i);
        if (!q.scheduledOn(d)) continue;
        sc++;
        if (logs[dateKey(d)]?.done.contains(q.id) ?? false) dn++;
      }
      schedAll += sc;
      doneAll += dn;
      if (sc < 3) continue;
      final rate = dn / sc;
      if (rate >= 1.0 && q.rank != Rank.s) {
        final next = Rank.values[q.rank.index + 1];
        out.add(Advice(newId(), 'promote',
            '“${q.title}” geçen hafta $dn/$sc. Sana kolay gelmeye başladı: zorluğu ${q.rank.code} → ${next.code} yap.',
            questId: q.id));
      } else if (rate <= 0.34 && q.mandatory) {
        out.add(Advice(newId(), 'relax',
            '“${q.title}” zorunlu ama sadece $dn/$sc yapıldı. Zorunluluğu kaldıralım mı? Önce alışkanlık, sonra baskı.',
            questId: q.id));
      } else if (rate <= 0.34 && q.counted) {
        final nt = max(1, (q.target * 0.7).round());
        out.add(Advice(newId(), 'shrink',
            '“${q.title}” hedefi ağır gelmiş olabilir ($dn/$sc). Hedefi ${q.target} → $nt yap, sonra tekrar büyütürüz.',
            questId: q.id));
      }
    }
    final pr = profile;
    if (pr != null) {
      for (final a in pr.focus) {
        var acts = 0;
        for (var i = 0; i < 7; i++) {
          acts += logs[dateKey(addDays(lastStart, i))]?.counter('area:${a.name}') ?? 0;
        }
        if (acts > 0) continue;
        for (final t in areaPicks(a, pr)) {
          if (!hasQuestTitled(t) && libByTitle(t) != null) {
            out.add(Advice(newId(), 'add',
                '${a.label} senin odak alanın ama geçen hafta hiç hareket yok. “$t” görevini ekleyelim mi?',
                libTitle: t));
            break;
          }
        }
      }
    }
    if (schedAll > 0 && doneAll / schedAll >= 0.85) {
      out.insert(
          0,
          Advice(newId(), 'praise',
              'Geçen hafta %${(doneAll * 100 / schedAll).round()} tamamlama. Sistem etkilendi. Yeni bir boss ya da ana hedef zamanı.'));
    }
    advices = out.take(5).toList();
    if (advices.isNotEmpty) {
      events.add(SysEvent(EventKind.info, 'HAFTALIK ANALİZ',
          'Sistem geçen haftanı inceledi.\n${advices.length} öneri hazır.\n\nGelişim → Sistem önerileri'));
    }
  }

  Quest? _questById(String? id) {
    if (id == null) return null;
    for (final q in quests) {
      if (q.id == id) return q;
    }
    return null;
  }

  void applyAdvice(Advice a) {
    final q = _questById(a.questId);
    switch (a.kind) {
      case 'promote':
        if (q != null && q.rank != Rank.s) q.rank = Rank.values[q.rank.index + 1];
      case 'relax':
        q?.mandatory = false;
      case 'shrink':
        if (q != null) q.target = max(1, (q.target * 0.7).round());
      case 'add':
        final l = a.libTitle == null ? null : libByTitle(a.libTitle!);
        if (l != null && !hasQuestTitled(l.title)) {
          quests.add(_questFromLib(l, intensity: profile?.intensity ?? 2));
        }
    }
    advices.remove(a);
    _afterAction();
  }

  void dismissAdvice(Advice a) {
    advices.remove(a);
    _commit();
  }

  // ═════════════════════════ V3: GÜNLÜK SİSTEM ÖNERİSİ ═════════════════════════

  ({Area area, LibQuest quest})? dailySuggestion() {
    final pr = profile;
    if (pr == null || claimed.contains('sug:$todayKey')) return null;
    final sc = currentScores();
    final pool = (pr.focus.isEmpty ? Area.values.toSet() : pr.focus).toList()
      ..sort((a, b) => sc[a]!.compareTo(sc[b]!));
    final seed = _seed(todayKey);
    for (final a in pool) {
      final cands = <LibQuest>[];
      for (final t in areaPicks(a, pr)) {
        final l = libByTitle(t);
        if (l != null && !hasQuestTitled(t)) cands.add(l);
      }
      for (final l in questLibrary) {
        if (l.area == a && !hasQuestTitled(l.title) && !cands.contains(l)) cands.add(l);
      }
      if (cands.isNotEmpty) return (area: a, quest: cands[seed % min<int>(cands.length, 6)]);
    }
    return null;
  }

  void acceptSuggestion(LibQuest l) {
    claimed.add('sug:$todayKey');
    final r = l.rank == Rank.s ? Rank.s : Rank.values[l.rank.index + 1];
    addSideQuest('${l.title} ✦', l.stat, r,
        target: _scaleTarget(l.target, profile?.intensity ?? 2), unit: l.unit, area: l.area);
  }

  void skipSuggestion() {
    claimed.add('sug:$todayKey');
    _commit();
  }

  String greeting(int seed) {
    final pool = <String>[...systemGreetings];
    final pr = profile;
    if (pr != null) {
      for (final id in pr.enemies) {
        final e = enemyById(id);
        if (e != null) pool.addAll(e.lines);
      }
    }
    return pool[seed % pool.length];
  }

  // ═════════════════════════ V3: GÜNLÜK KONTROL ═════════════════════════

  bool saveCheckIn({required double sleep, required int energy, required int mood, required int water}) {
    final log = todayLog;
    final first = !log.checkedIn;
    log.sleep = sleep;
    log.energy = energy;
    log.mood = mood;
    log.water = water;
    if (first) {
      log.bump('checkin');
      player!.stats[Stat.vit] = stat(Stat.vit) + 1;
      _gainXp(10, counted: true);
    }
    _afterAction();
    return first;
  }

  void addWater(int delta) {
    final log = todayLog;
    log.water = max(0, log.water + delta);
    _commit();
  }

  // ═════════════════════════ V3: ÜNİVERSİTE ═════════════════════════

  void addCourse(String name, String? examDate) {
    courses.add(Course(newId(), name, examDate: examDate));
    _commit();
  }

  void setCourseExam(Course c, String? examDate) {
    c.examDate = examDate;
    _commit();
  }

  void removeCourse(Course c) {
    courses.remove(c);
    _commit();
  }

  Course? courseById(String? id) {
    if (id == null) return null;
    for (final c in courses) {
      if (c.id == id) return c;
    }
    return null;
  }

  List<Course> get upcomingExams {
    final k = todayKey;
    final list = courses.where((c) => c.examDate != null && c.examDate!.compareTo(k) >= 0).toList();
    list.sort((a, b) => a.examDate!.compareTo(b.examDate!));
    return list;
  }

  void addDeadline(String title, String date, {String? courseId}) {
    deadlines.add(Deadline(newId(), title, date, courseId: courseId));
    _commit();
  }

  void toggleDeadline(Deadline d) {
    final log = todayLog;
    d.done = !d.done;
    if (d.done) {
      log.bump('area:mind');
      log.bump('deadline');
      player!.stats[Stat.intel] = stat(Stat.intel) + 1;
      _gainXp(30, counted: true);
    } else {
      log.bump('area:mind', -1);
      log.bump('deadline', -1);
      player!.stats[Stat.intel] = max(0, stat(Stat.intel) - 1);
      _gainXp(-30, counted: true);
    }
    _afterAction();
  }

  void removeDeadline(Deadline d) {
    deadlines.remove(d);
    _commit();
  }

  List<Deadline> get openDeadlines {
    final list = deadlines.where((d) => !d.done).toList();
    list.sort((a, b) => a.date.compareTo(b.date));
    return list;
  }

  // ═════════════════════════ V3: BAĞLAR ═════════════════════════

  void addContact(String name, String relation, int everyDays) {
    contacts.add(Contact(newId(), name, relation, everyDays, todayKey));
    _commit();
  }

  bool logContact(Contact c) {
    if (c.lastContact == todayKey) return false;
    c.lastContact = todayKey;
    todayLog.bump('area:bond');
    todayLog.bump('contact');
    player!.stats[Stat.vit] = stat(Stat.vit) + 1;
    _gainXp(15, counted: true);
    _afterAction();
    return true;
  }

  void removeContact(Contact c) {
    contacts.remove(c);
    _commit();
  }

  List<Contact> get overdueContacts {
    final list = contacts.where((c) => c.overdue).toList();
    list.sort((a, b) => (b.daysSince - b.everyDays).compareTo(a.daysSince - a.everyDays));
    return list;
  }

  // ═════════════════════════ V3: BIRAKTIKLARIM ═════════════════════════

  void addHabit(String name) {
    habits.add(QuitHabit(newId(), name, todayKey));
    _commit();
  }

  void relapse(QuitHabit h) {
    h.best = max(h.best, h.days);
    h.since = todayKey;
    h.relapses++;
    h.awarded = 0;
    _commit();
  }

  void removeHabit(QuitHabit h) {
    habits.remove(h);
    _commit();
  }

  void _checkHabits() {
    for (final h in habits) {
      while (h.awarded < quitMilestones.length && h.days >= quitMilestones[h.awarded]) {
        final m = quitMilestones[h.awarded];
        h.awarded++;
        final xp = 10 + m * 2;
        player!.stats[Stat.dis] = stat(Stat.dis) + 1;
        _gainXp(xp);
        events.add(SysEvent(EventKind.shield, 'TEMİZ SERİ', '“${h.name}”\n$m gün temiz.\n\n+$xp XP · DIS +1'));
      }
    }
  }

  // ═════════════════════════ V3: ANTRENMAN & NEFES ═════════════════════════

  int logWorkout(String type, int minutes) {
    workouts.add(Workout(todayKey, type, minutes));
    final cardio = const ['Koşu', 'Yürüyüş', 'Bisiklet', 'Yüzme', 'Futbol / basketbol'].contains(type);
    final s = cardio ? Stat.vit : Stat.str;
    player!.stats[s] = stat(s) + max<int>(1, minutes ~/ 20);
    todayLog.bump('area:body');
    todayLog.bump('workout', minutes);
    final xp = (minutes * xpMultiplier).round();
    _gainXp(xp, counted: true);
    _afterAction();
    return xp;
  }

  List<Workout> get recentWorkouts => workouts.reversed.take(15).toList();

  int workoutMinutesThisWeek() {
    final ws = weekKey(today());
    return workouts.where((w) => weekKey(parseKey(w.date)) == ws).fold<int>(0, (a, w) => a + w.minutes);
  }

  bool completeBreathing() {
    final log = todayLog;
    final first = log.counter('breath') == 0;
    log.bump('breath');
    if (first) {
      log.bump('area:rest');
      player!.stats[Stat.foc] = stat(Stat.foc) + 1;
      _gainXp(10, counted: true);
    }
    _afterAction();
    return first;
  }
}

class ProgramPlan {
  final List<Quest> quests;
  final GoalTemplate? goal;
  final String? bossName;
  final int bossDays;
  final String penalty;
  final Map<Area, int> baseline;
  final Map<Area, int> projected;
  ProgramPlan({
    required this.quests,
    required this.goal,
    required this.bossName,
    required this.bossDays,
    required this.penalty,
    required this.baseline,
    required this.projected,
  });
}
