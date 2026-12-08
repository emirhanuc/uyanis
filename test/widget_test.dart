import 'package:flutter_test/flutter_test.dart';
import 'package:uyanis/content.dart';
import 'package:uyanis/game_state.dart';
import 'package:uyanis/models.dart';

void main() {
  test('seviye hesabı', () {
    expect(levelInfo(0).level, 1);
    expect(levelInfo(59).level, 1);
    expect(levelInfo(60).level, 2);
    expect(rankForLevel(10), Rank.d);
  });

  test('tarih anahtarı', () {
    expect(dateKey(DateTime(2026, 1, 5)), '2026-01-05');
    expect(daysBetween(DateTime(2026, 3, 28), DateTime(2026, 3, 30)), 2);
  });

  test('içerik tutarlı', () {
    expect(questLibrary.length, greaterThan(70));
    for (final l in questLibrary) {
      expect(libCategories.any((c) => c.name == l.cat), true);
    }
    for (final s in skillDefs) {
      if (s.requires != null) expect(skillById(s.requires!), isNotNull);
    }
  });

  test('kişisel program üretimi', () {
    final g = GameState();
    for (final i in [1, 2, 3]) {
      final p = Profile(focus: {Area.body, Area.mind, Area.rest}, intensity: i, sleepHours: 5.5);
      final plan = g.buildPlan(p, examName: 'Final', examDays: 14);
      expect(plan.quests, isNotEmpty);
      expect(plan.quests.where((q) => q.mandatory), isNotEmpty);
      expect(plan.bossName, 'Final');
    }
  });

  test('alan önerileri kütüphanede var', () {
    final p = Profile(enemies: {'telefon', 'erteleme', 'daginiklik'});
    for (final a in Area.values) {
      for (final t in areaPicks(a, p)) {
        expect(libByTitle(t), isNotNull, reason: t);
      }
      expect(goalTemplateByTitle(goalForArea(a, p)), isNotNull);
    }
  });
}
