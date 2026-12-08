import 'package:flutter/material.dart';

// ───────────────────────── Tarih yardımcıları ─────────────────────────

String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime parseKey(String k) {
  final p = k.split('-');
  return DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
}

DateTime today() {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day);
}

DateTime addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

int daysBetween(DateTime a, DateTime b) =>
    DateTime.utc(b.year, b.month, b.day).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

/// Haftanın pazartesi günü
DateTime weekStart(DateTime d) => addDays(DateTime(d.year, d.month, d.day), -(d.weekday - 1));

String weekKey(DateTime d) => dateKey(weekStart(d));

const weekdayShort = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
const monthShort = ['Oca', 'Şub', 'Mar', 'Nis', 'May', 'Haz', 'Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara'];

String prettyDate(DateTime d) => '${d.day} ${monthShort[d.month - 1]}';

// ───────────────────────── Statlar ─────────────────────────

enum Stat { str, intel, dis, vit, foc }

extension StatInfo on Stat {
  String get code => switch (this) {
        Stat.str => 'STR',
        Stat.intel => 'INT',
        Stat.dis => 'DIS',
        Stat.vit => 'VIT',
        Stat.foc => 'FOC',
      };

  String get label => switch (this) {
        Stat.str => 'Güç',
        Stat.intel => 'Zeka',
        Stat.dis => 'Disiplin',
        Stat.vit => 'Dayanıklılık',
        Stat.foc => 'Odak',
      };

  IconData get icon => switch (this) {
        Stat.str => Icons.fitness_center,
        Stat.intel => Icons.menu_book,
        Stat.dis => Icons.shield_outlined,
        Stat.vit => Icons.favorite_border,
        Stat.foc => Icons.center_focus_strong,
      };

  Color get color => switch (this) {
        Stat.str => const Color(0xFFFF5C5C),
        Stat.intel => const Color(0xFF4FA8FF),
        Stat.dis => const Color(0xFFB47CFF),
        Stat.vit => const Color(0xFF4CE0A0),
        Stat.foc => const Color(0xFFFFC94D),
      };
}

// ───────────────────────── Yaşam alanları ─────────────────────────

enum Area { body, mind, rest, fuel, bond, purpose }

extension AreaInfo on Area {
  String get label => switch (this) {
        Area.body => 'Beden',
        Area.mind => 'Zihin',
        Area.rest => 'Dinlenme',
        Area.fuel => 'Beslenme',
        Area.bond => 'Bağlar',
        Area.purpose => 'Amaç',
      };

  String get desc => switch (this) {
        Area.body => 'Spor, güç, kondisyon',
        Area.mind => 'Üniversite, öğrenme, kariyer',
        Area.rest => 'Uyku, stres, zihinsel sağlık',
        Area.fuel => 'Beslenme, su, enerji',
        Area.bond => 'Aile, arkadaşlar, ilişkiler',
        Area.purpose => 'Disiplin, hedefler, motivasyon',
      };

  IconData get icon => switch (this) {
        Area.body => Icons.fitness_center,
        Area.mind => Icons.school_outlined,
        Area.rest => Icons.bedtime_outlined,
        Area.fuel => Icons.eco_outlined,
        Area.bond => Icons.people_outline,
        Area.purpose => Icons.local_fire_department_outlined,
      };

  Color get color => switch (this) {
        Area.body => const Color(0xFFFF6B5C),
        Area.mind => const Color(0xFF4FA8FF),
        Area.rest => const Color(0xFF8C7CFF),
        Area.fuel => const Color(0xFF4CE0A0),
        Area.bond => const Color(0xFFFF8AC8),
        Area.purpose => const Color(0xFFFFB84D),
      };
}

Area areaFromStat(Stat s) => switch (s) {
      Stat.str => Area.body,
      Stat.intel => Area.mind,
      Stat.dis => Area.purpose,
      Stat.vit => Area.fuel,
      Stat.foc => Area.mind,
    };

// ───────────────────────── Rütbeler ─────────────────────────

enum Rank { e, d, c, b, a, s }

extension RankInfo on Rank {
  String get code => name.toUpperCase();

  int get xp => switch (this) {
        Rank.e => 10,
        Rank.d => 20,
        Rank.c => 35,
        Rank.b => 50,
        Rank.a => 75,
        Rank.s => 100,
      };

  int get statGain => switch (this) {
        Rank.e => 1,
        Rank.d => 1,
        Rank.c => 2,
        Rank.b => 2,
        Rank.a => 3,
        Rank.s => 4,
      };

  Color get color => switch (this) {
        Rank.e => const Color(0xFF8A94A6),
        Rank.d => const Color(0xFF4CE0A0),
        Rank.c => const Color(0xFF4FA8FF),
        Rank.b => const Color(0xFFB47CFF),
        Rank.a => const Color(0xFFFF8A3D),
        Rank.s => const Color(0xFFFFD54D),
      };

  String get hunterName => switch (this) {
        Rank.e => 'E-Rütbe Savaşçı',
        Rank.d => 'D-Rütbe Savaşçı',
        Rank.c => 'C-Rütbe Savaşçı',
        Rank.b => 'B-Rütbe Savaşçı',
        Rank.a => 'A-Rütbe Savaşçı',
        Rank.s => 'S-Rütbe Savaşçı',
      };
}

Rank rankForLevel(int level) {
  if (level >= 70) return Rank.s;
  if (level >= 50) return Rank.a;
  if (level >= 35) return Rank.b;
  if (level >= 20) return Rank.c;
  if (level >= 10) return Rank.d;
  return Rank.e;
}

int nextRankLevel(int level) {
  for (final l in const [10, 20, 35, 50, 70]) {
    if (level < l) return l;
  }
  return 0;
}

int xpToNext(int level) => 40 + level * 20;

({int level, int into, int need}) levelInfo(int totalXp) {
  var lvl = 1;
  var rem = totalXp < 0 ? 0 : totalXp;
  while (rem >= xpToNext(lvl)) {
    rem -= xpToNext(lvl);
    lvl++;
  }
  return (level: lvl, into: rem, need: xpToNext(lvl));
}

// ───────────────────────── Görev ─────────────────────────

class Quest {
  final String id;
  String title;
  Stat stat;
  Rank rank;
  List<int> weekdays; // 1 = Pzt ... 7 = Paz
  bool mandatory;
  String? oneTimeDate;
  bool archived;
  String createdAt;
  int target; // >1 ise sayaçlı görev (ör. 50 şınav)
  String unit;
  String category;
  Area area;

  Quest({
    required this.id,
    required this.title,
    required this.stat,
    required this.rank,
    List<int>? weekdays,
    this.mandatory = false,
    this.oneTimeDate,
    this.archived = false,
    String? createdAt,
    this.target = 1,
    this.unit = '',
    this.category = 'Özel',
    Area? area,
  })  : weekdays = weekdays ?? [1, 2, 3, 4, 5, 6, 7],
        createdAt = createdAt ?? dateKey(today()),
        area = area ?? areaFromStat(stat);

  bool get counted => target > 1;

  /// Sayaçlı görevde bir dokunuşta eklenecek miktar
  int get step {
    if (target <= 1) return 1;
    if (target <= 10) return 1;
    if (target <= 30) return 5;
    if (target <= 100) return 10;
    if (target <= 1000) return 100;
    return 1000;
  }

  bool scheduledOn(DateTime day) {
    if (archived) return false;
    final k = dateKey(day);
    if (k.compareTo(createdAt) < 0) return false;
    if (oneTimeDate != null) return oneTimeDate == k;
    return weekdays.contains(day.weekday);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'stat': stat.name,
        'rank': rank.name,
        'weekdays': weekdays,
        'mandatory': mandatory,
        'oneTimeDate': oneTimeDate,
        'archived': archived,
        'createdAt': createdAt,
        'target': target,
        'unit': unit,
        'category': category,
        'area': area.name,
      };

  factory Quest.fromJson(Map<String, dynamic> j) => Quest(
        id: j['id'] as String,
        title: j['title'] as String,
        stat: Stat.values.byName(j['stat'] as String),
        rank: Rank.values.byName(j['rank'] as String),
        weekdays: (j['weekdays'] as List).map((e) => e as int).toList(),
        mandatory: j['mandatory'] as bool? ?? false,
        oneTimeDate: j['oneTimeDate'] as String?,
        archived: j['archived'] as bool? ?? false,
        createdAt: j['createdAt'] as String?,
        target: j['target'] as int? ?? 1,
        unit: j['unit'] as String? ?? '',
        category: j['category'] as String? ?? 'Özel',
        area: j['area'] == null ? null : Area.values.byName(j['area'] as String),
      );
}

// ───────────────────────── Gün kaydı ─────────────────────────

class DayLog {
  final String date;
  final Set<String> done;
  final Map<String, int> progress; // sayaçlı görev ilerlemesi
  final Map<String, int> questXp; // görev başına verilen XP (geri alma için)
  final Map<String, int> counters; // meydan okuma sayaçları
  int xp;
  String status; // open | cleared | failed | shielded
  bool penaltyDone;
  String journal;
  double? sleep; // saat
  int? energy; // 1..5
  int? mood; // 1..5
  int water; // bardak

  DayLog(
    this.date, {
    Set<String>? done,
    Map<String, int>? progress,
    Map<String, int>? questXp,
    Map<String, int>? counters,
    this.xp = 0,
    this.status = 'open',
    this.penaltyDone = false,
    this.journal = '',
    this.sleep,
    this.energy,
    this.mood,
    this.water = 0,
  })  : done = done ?? <String>{},
        progress = progress ?? <String, int>{},
        questXp = questXp ?? <String, int>{},
        counters = counters ?? <String, int>{};

  int counter(String k) => counters[k] ?? 0;
  bool get checkedIn => energy != null;
  void bump(String k, [int by = 1]) {
    final v = (counters[k] ?? 0) + by;
    counters[k] = v < 0 ? 0 : v;
  }

  Map<String, dynamic> toJson() => {
        'date': date,
        'done': done.toList(),
        'progress': progress,
        'questXp': questXp,
        'counters': counters,
        'xp': xp,
        'status': status,
        'penaltyDone': penaltyDone,
        'journal': journal,
        'sleep': sleep,
        'energy': energy,
        'mood': mood,
        'water': water,
      };

  static Map<String, int> _intMap(dynamic m) {
    if (m == null) return <String, int>{};
    return (m as Map).map((k, v) => MapEntry(k as String, v as int));
  }

  factory DayLog.fromJson(Map<String, dynamic> j) => DayLog(
        j['date'] as String,
        done: (j['done'] as List).map((e) => e as String).toSet(),
        progress: _intMap(j['progress']),
        questXp: _intMap(j['questXp']),
        counters: _intMap(j['counters']),
        xp: j['xp'] as int? ?? 0,
        status: j['status'] as String? ?? 'open',
        penaltyDone: j['penaltyDone'] as bool? ?? false,
        journal: j['journal'] as String? ?? '',
        sleep: (j['sleep'] as num?)?.toDouble(),
        energy: j['energy'] as int?,
        mood: j['mood'] as int?,
        water: j['water'] as int? ?? 0,
      );
}

// ───────────────────────── Ana hedef ─────────────────────────

class Milestone {
  final String id;
  String title;
  bool done;
  Milestone(this.id, this.title, {this.done = false});

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'done': done};
  factory Milestone.fromJson(Map<String, dynamic> j) =>
      Milestone(j['id'] as String, j['title'] as String, done: j['done'] as bool? ?? false);
}

class Goal {
  final String id;
  String title;
  String why;
  Stat stat;
  String? deadline;
  List<Milestone> milestones;
  String status; // active | done
  String createdAt;
  String? doneAt;

  Goal({
    required this.id,
    required this.title,
    this.why = '',
    required this.stat,
    this.deadline,
    List<Milestone>? milestones,
    this.status = 'active',
    String? createdAt,
    this.doneAt,
  })  : milestones = milestones ?? [],
        createdAt = createdAt ?? dateKey(today());

  int get doneCount => milestones.where((m) => m.done).length;
  double get progress => milestones.isEmpty ? 0.0 : doneCount / milestones.length;
  int get rewardXp => 100 + milestones.length * 20;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'why': why,
        'stat': stat.name,
        'deadline': deadline,
        'milestones': milestones.map((m) => m.toJson()).toList(),
        'status': status,
        'createdAt': createdAt,
        'doneAt': doneAt,
      };

  factory Goal.fromJson(Map<String, dynamic> j) => Goal(
        id: j['id'] as String,
        title: j['title'] as String,
        why: j['why'] as String? ?? '',
        stat: Stat.values.byName(j['stat'] as String),
        deadline: j['deadline'] as String?,
        milestones: (j['milestones'] as List? ?? [])
            .map((e) => Milestone.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
        status: j['status'] as String? ?? 'active',
        createdAt: j['createdAt'] as String?,
        doneAt: j['doneAt'] as String?,
      );
}

// ───────────────────────── Boss ─────────────────────────

class Boss {
  final String id;
  String name;
  String note;
  int maxHp;
  int damage;
  String start;
  String deadline;
  String status; // active | defeated | failed
  int kind; // görünüm
  int phase; // 0, 1 (%50), 2 (%20)

  Boss({
    required this.id,
    required this.name,
    this.note = '',
    required this.maxHp,
    this.damage = 0,
    required this.start,
    required this.deadline,
    this.status = 'active',
    this.kind = 0,
    this.phase = 0,
  });

  int get hp => maxHp - damage < 0 ? 0 : maxHp - damage;
  int get rewardXp => maxHp ~/ 3;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'note': note,
        'maxHp': maxHp,
        'damage': damage,
        'start': start,
        'deadline': deadline,
        'status': status,
        'kind': kind,
        'phase': phase,
      };

  factory Boss.fromJson(Map<String, dynamic> j) => Boss(
        id: j['id'] as String,
        name: j['name'] as String,
        note: j['note'] as String? ?? '',
        maxHp: j['maxHp'] as int,
        damage: j['damage'] as int? ?? 0,
        start: j['start'] as String,
        deadline: j['deadline'] as String,
        status: j['status'] as String? ?? 'active',
        kind: j['kind'] as int? ?? 0,
        phase: j['phase'] as int? ?? 0,
      );
}

// ───────────────────────── Sandık ─────────────────────────

enum Rarity { common, rare, epic, legendary }

extension RarityInfo on Rarity {
  String get label => switch (this) {
        Rarity.common => 'Sıradan',
        Rarity.rare => 'Nadir',
        Rarity.epic => 'Epik',
        Rarity.legendary => 'Efsanevi',
      };

  Color get color => switch (this) {
        Rarity.common => const Color(0xFF9FB3C8),
        Rarity.rare => const Color(0xFF4FA8FF),
        Rarity.epic => const Color(0xFFB47CFF),
        Rarity.legendary => const Color(0xFFFFC94D),
      };
}

class Chest {
  final String id;
  final Rarity rarity;
  final String source;
  Chest(this.id, this.rarity, this.source);

  Map<String, dynamic> toJson() => {'id': id, 'rarity': rarity.name, 'source': source};
  factory Chest.fromJson(Map<String, dynamic> j) =>
      Chest(j['id'] as String, Rarity.values.byName(j['rarity'] as String), j['source'] as String? ?? '');
}

class ChestReward {
  final Rarity rarity;
  final IconData icon;
  final String title;
  final String detail;
  ChestReward(this.rarity, this.icon, this.title, this.detail);
}

// ───────────────────────── Oyuncu ─────────────────────────

class Player {
  String name;
  int totalXp;
  Map<Stat, int> stats;
  int freePoints;
  int skillPoints;
  Set<String> skills;
  String programStart;
  int cycle;
  int streak;
  int bestStreak;
  bool hardMode;
  String penaltyText;
  String? penaltyDate;
  List<String> titles;
  String? activeTitle;
  int focusMinutes;
  int questsDone;
  int bossesDefeated;
  int goalsDone;
  int chestsOpened;
  int challengesDone;
  int journalCount;
  bool programCompleteShown;
  String theme;
  Set<String> themes;
  Set<String> loreRead;
  int boostQuests; // sonraki N görev 2x XP
  int shields; // seri kalkanı
  String? shieldWeek;
  int loginDay; // 1..7
  String? lastLogin;
  int peakLevel; // ödüller sadece ilk kez ulaşılan seviyelerde
  Map<Stat, int> startStats; // programın 1. günündeki statlar
  String? lastReview; // haftalık analiz yapılan hafta

  Player({
    required this.name,
    this.totalXp = 0,
    Map<Stat, int>? stats,
    this.freePoints = 0,
    this.skillPoints = 0,
    Set<String>? skills,
    required this.programStart,
    this.cycle = 1,
    this.streak = 0,
    this.bestStreak = 0,
    this.hardMode = false,
    this.penaltyText = '100 şınav + 100 mekik + 5 km koşu (ya da gücün neyse)',
    this.penaltyDate,
    List<String>? titles,
    this.activeTitle,
    this.focusMinutes = 0,
    this.questsDone = 0,
    this.bossesDefeated = 0,
    this.goalsDone = 0,
    this.chestsOpened = 0,
    this.challengesDone = 0,
    this.journalCount = 0,
    this.programCompleteShown = false,
    this.theme = 'system',
    Set<String>? themes,
    Set<String>? loreRead,
    this.boostQuests = 0,
    this.shields = 0,
    this.shieldWeek,
    this.loginDay = 0,
    this.lastLogin,
    this.peakLevel = 1,
    Map<Stat, int>? startStats,
    this.lastReview,
  })  : stats = stats ?? {for (final s in Stat.values) s: 10},
        startStats = startStats ?? {for (final s in Stat.values) s: 10},
        skills = skills ?? <String>{},
        titles = titles ?? [],
        themes = themes ?? {'system'},
        loreRead = loreRead ?? <String>{};

  Map<String, dynamic> toJson() => {
        'name': name,
        'totalXp': totalXp,
        'stats': {for (final e in stats.entries) e.key.name: e.value},
        'freePoints': freePoints,
        'skillPoints': skillPoints,
        'skills': skills.toList(),
        'programStart': programStart,
        'cycle': cycle,
        'streak': streak,
        'bestStreak': bestStreak,
        'hardMode': hardMode,
        'penaltyText': penaltyText,
        'penaltyDate': penaltyDate,
        'titles': titles,
        'activeTitle': activeTitle,
        'focusMinutes': focusMinutes,
        'questsDone': questsDone,
        'bossesDefeated': bossesDefeated,
        'goalsDone': goalsDone,
        'chestsOpened': chestsOpened,
        'challengesDone': challengesDone,
        'journalCount': journalCount,
        'programCompleteShown': programCompleteShown,
        'theme': theme,
        'themes': themes.toList(),
        'loreRead': loreRead.toList(),
        'boostQuests': boostQuests,
        'shields': shields,
        'shieldWeek': shieldWeek,
        'loginDay': loginDay,
        'lastLogin': lastLogin,
        'peakLevel': peakLevel,
        'startStats': {for (final e in startStats.entries) e.key.name: e.value},
        'lastReview': lastReview,
      };

  static Set<String> _strSet(dynamic v) => (v as List? ?? []).map((e) => e as String).toSet();

  factory Player.fromJson(Map<String, dynamic> j) {
    final rawStats = (j['stats'] as Map).cast<String, dynamic>();
    final themes = _strSet(j['themes']);
    themes.add('system');
    return Player(
      name: j['name'] as String,
      totalXp: j['totalXp'] as int? ?? 0,
      stats: {for (final s in Stat.values) s: (rawStats[s.name] as int?) ?? 10},
      freePoints: j['freePoints'] as int? ?? 0,
      skillPoints: j['skillPoints'] as int? ?? 0,
      skills: _strSet(j['skills']),
      programStart: j['programStart'] as String,
      cycle: j['cycle'] as int? ?? 1,
      streak: j['streak'] as int? ?? 0,
      bestStreak: j['bestStreak'] as int? ?? 0,
      hardMode: j['hardMode'] as bool? ?? false,
      penaltyText: j['penaltyText'] as String? ?? '100 şınav',
      penaltyDate: j['penaltyDate'] as String?,
      titles: (j['titles'] as List? ?? []).map((e) => e as String).toList(),
      activeTitle: j['activeTitle'] as String?,
      focusMinutes: j['focusMinutes'] as int? ?? 0,
      questsDone: j['questsDone'] as int? ?? 0,
      bossesDefeated: j['bossesDefeated'] as int? ?? 0,
      goalsDone: j['goalsDone'] as int? ?? 0,
      chestsOpened: j['chestsOpened'] as int? ?? 0,
      challengesDone: j['challengesDone'] as int? ?? 0,
      journalCount: j['journalCount'] as int? ?? 0,
      programCompleteShown: j['programCompleteShown'] as bool? ?? false,
      theme: j['theme'] as String? ?? 'system',
      themes: themes,
      loreRead: _strSet(j['loreRead']),
      boostQuests: j['boostQuests'] as int? ?? 0,
      shields: j['shields'] as int? ?? 0,
      shieldWeek: j['shieldWeek'] as String?,
      loginDay: j['loginDay'] as int? ?? 0,
      lastLogin: j['lastLogin'] as String?,
      peakLevel: j['peakLevel'] as int? ?? levelInfo(j['totalXp'] as int? ?? 0).level,
      startStats: j['startStats'] == null
          ? null
          : {
              for (final s in Stat.values)
                s: ((j['startStats'] as Map)[s.name] as int?) ?? 10,
            },
      lastReview: j['lastReview'] as String?,
    );
  }
}

// ───────────────────────── Zindan ─────────────────────────

class FocusSession {
  final DateTime endsAt;
  final int minutes;
  final Stat stat;

  FocusSession(this.endsAt, this.minutes, this.stat);

  Map<String, dynamic> toJson() => {
        'endsAt': endsAt.toIso8601String(),
        'minutes': minutes,
        'stat': stat.name,
      };

  factory FocusSession.fromJson(Map<String, dynamic> j) => FocusSession(
        DateTime.parse(j['endsAt'] as String),
        j['minutes'] as int,
        Stat.values.byName(j['stat'] as String),
      );
}

// ───────────────────────── Sistem olayları ─────────────────────────

enum EventKind { levelUp, title, bossDown, bossFail, bossPhase, penalty, info, program, chest, unlock, shield }

class SysEvent {
  final EventKind kind;
  final String title;
  final String message;
  final int? level; // seviye atlama ekranı için
  SysEvent(this.kind, this.title, this.message, {this.level});
}

// ═════════════════════════ V3: Profil & yaşam modülleri ═════════════════════════

Map<Area, int> _areaIntMap(dynamic m, int def) {
  final raw = (m as Map? ?? {});
  return {for (final a in Area.values) a: (raw[a.name] as int?) ?? def};
}

/// Sistemin seni tanıdığı profil (tanışma anketinden).
class Profile {
  String occupation; // student | working | both | other
  String university;
  String department;
  int classYear;
  Set<Area> focus;
  Map<Area, int> ratings; // 1..10 öz değerlendirme
  double sleepHours;
  int wakeHour;
  int exerciseDays;
  int screenHours;
  Set<String> enemies;
  int dailyMinutes;
  int intensity; // 1 hafif, 2 dengeli, 3 savaşçı
  String why;
  List<String> values;
  String vision;
  String createdAt;
  Map<Area, int> baseline; // 0..100, 1. gün alan puanı

  Profile({
    this.occupation = 'student',
    this.university = '',
    this.department = '',
    this.classYear = 1,
    Set<Area>? focus,
    Map<Area, int>? ratings,
    this.sleepHours = 7,
    this.wakeHour = 8,
    this.exerciseDays = 1,
    this.screenHours = 4,
    Set<String>? enemies,
    this.dailyMinutes = 60,
    this.intensity = 2,
    this.why = '',
    List<String>? values,
    this.vision = '',
    String? createdAt,
    Map<Area, int>? baseline,
  })  : focus = focus ?? {Area.body, Area.mind, Area.purpose},
        ratings = ratings ?? {for (final a in Area.values) a: 5},
        enemies = enemies ?? <String>{},
        values = values ?? [],
        createdAt = createdAt ?? dateKey(today()),
        baseline = baseline ?? {for (final a in Area.values) a: 45};

  bool get isStudent => occupation == 'student' || occupation == 'both';

  static int baselineFromRating(int r) => 15 + r * 6;

  Map<String, dynamic> toJson() => {
        'occupation': occupation,
        'university': university,
        'department': department,
        'classYear': classYear,
        'focus': focus.map((a) => a.name).toList(),
        'ratings': {for (final e in ratings.entries) e.key.name: e.value},
        'sleepHours': sleepHours,
        'wakeHour': wakeHour,
        'exerciseDays': exerciseDays,
        'screenHours': screenHours,
        'enemies': enemies.toList(),
        'dailyMinutes': dailyMinutes,
        'intensity': intensity,
        'why': why,
        'values': values,
        'vision': vision,
        'createdAt': createdAt,
        'baseline': {for (final e in baseline.entries) e.key.name: e.value},
      };

  factory Profile.fromJson(Map<String, dynamic> j) => Profile(
        occupation: j['occupation'] as String? ?? 'student',
        university: j['university'] as String? ?? '',
        department: j['department'] as String? ?? '',
        classYear: j['classYear'] as int? ?? 1,
        focus: (j['focus'] as List? ?? []).map((e) => Area.values.byName(e as String)).toSet(),
        ratings: _areaIntMap(j['ratings'], 5),
        sleepHours: (j['sleepHours'] as num?)?.toDouble() ?? 7,
        wakeHour: j['wakeHour'] as int? ?? 8,
        exerciseDays: j['exerciseDays'] as int? ?? 1,
        screenHours: j['screenHours'] as int? ?? 4,
        enemies: (j['enemies'] as List? ?? []).map((e) => e as String).toSet(),
        dailyMinutes: j['dailyMinutes'] as int? ?? 60,
        intensity: j['intensity'] as int? ?? 2,
        why: j['why'] as String? ?? '',
        values: (j['values'] as List? ?? []).map((e) => e as String).toList(),
        vision: j['vision'] as String? ?? '',
        createdAt: j['createdAt'] as String?,
        baseline: _areaIntMap(j['baseline'], 45),
      );
}

class Course {
  final String id;
  String name;
  String? examDate;
  Course(this.id, this.name, {this.examDate});

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'examDate': examDate};
  factory Course.fromJson(Map<String, dynamic> j) =>
      Course(j['id'] as String, j['name'] as String, examDate: j['examDate'] as String?);
}

class Deadline {
  final String id;
  String title;
  String date;
  String? courseId;
  bool done;
  Deadline(this.id, this.title, this.date, {this.courseId, this.done = false});

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'date': date, 'courseId': courseId, 'done': done};
  factory Deadline.fromJson(Map<String, dynamic> j) => Deadline(
        j['id'] as String,
        j['title'] as String,
        j['date'] as String,
        courseId: j['courseId'] as String?,
        done: j['done'] as bool? ?? false,
      );
}

class Contact {
  final String id;
  String name;
  String relation;
  int everyDays;
  String lastContact;
  Contact(this.id, this.name, this.relation, this.everyDays, this.lastContact);

  int get daysSince => daysBetween(parseKey(lastContact), today());
  bool get overdue => daysSince >= everyDays;

  Map<String, dynamic> toJson() =>
      {'id': id, 'name': name, 'relation': relation, 'everyDays': everyDays, 'lastContact': lastContact};
  factory Contact.fromJson(Map<String, dynamic> j) => Contact(
        j['id'] as String,
        j['name'] as String,
        j['relation'] as String? ?? '',
        j['everyDays'] as int? ?? 7,
        j['lastContact'] as String,
      );
}

/// Bırakılan kötü alışkanlık ("X gündür temiz")
class QuitHabit {
  final String id;
  String name;
  String since;
  int best;
  int relapses;
  int awarded; // ödül verilen kilometre taşı sayısı
  QuitHabit(this.id, this.name, this.since, {this.best = 0, this.relapses = 0, this.awarded = 0});

  int get days => daysBetween(parseKey(since), today());

  Map<String, dynamic> toJson() =>
      {'id': id, 'name': name, 'since': since, 'best': best, 'relapses': relapses, 'awarded': awarded};
  factory QuitHabit.fromJson(Map<String, dynamic> j) => QuitHabit(
        j['id'] as String,
        j['name'] as String,
        j['since'] as String,
        best: j['best'] as int? ?? 0,
        relapses: j['relapses'] as int? ?? 0,
        awarded: j['awarded'] as int? ?? 0,
      );
}

const quitMilestones = [1, 3, 7, 14, 30, 60, 90, 180, 365];

class Workout {
  final String date;
  final String type;
  final int minutes;
  Workout(this.date, this.type, this.minutes);

  Map<String, dynamic> toJson() => {'date': date, 'type': type, 'minutes': minutes};
  factory Workout.fromJson(Map<String, dynamic> j) =>
      Workout(j['date'] as String, j['type'] as String, j['minutes'] as int);
}

/// Haftalık analizden gelen öneri
class Advice {
  final String id;
  final String kind; // promote | relax | shrink | add | praise
  final String text;
  final String? questId;
  final String? libTitle;
  Advice(this.id, this.kind, this.text, {this.questId, this.libTitle});

  Map<String, dynamic> toJson() => {'id': id, 'kind': kind, 'text': text, 'questId': questId, 'libTitle': libTitle};
  factory Advice.fromJson(Map<String, dynamic> j) => Advice(
        j['id'] as String,
        j['kind'] as String,
        j['text'] as String,
        questId: j['questId'] as String?,
        libTitle: j['libTitle'] as String?,
      );
}
