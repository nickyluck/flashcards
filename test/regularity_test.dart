import 'package:flashcards/review/study_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fsrs_dart/fsrs_dart.dart';

void main() {
  DateTime day(int offset) => DateTime(2026, 6, 1 + offset);

  Set<DateTime> days(List<int> offsets) => {
    for (final offset in offsets) day(offset),
  };

  test('un jour travaillé ajoute un point et lance la série', () {
    final result = regularityFromDays(days([0]), day(0));
    expect(result.score, 1);
    expect(result.streak, 1);
    expect(result.bestStreak, 1);
    expect(result.studiedToday, isTrue);
    expect(result.workedDays, 1);
  });

  test('sept jours d\'affilée ajoutent le bonus', () {
    final result = regularityFromDays(days([0, 1, 2, 3, 4, 5, 6]), day(6));
    expect(result.score, 7 + regularityBonus);
    expect(result.streak, 7);
    expect(result.bestStreak, 7);
    expect(result.studiedToday, isTrue);
  });

  test('la série reste vivante tant que la journée n\'est pas manquée', () {
    final result = regularityFromDays(days([0, 1, 2]), day(3));
    expect(result.studiedToday, isFalse);
    expect(result.streak, 3);
    expect(result.score, 3);
  });

  test('les jours manqués retirent de plus en plus, sans passer sous zéro', () {
    final kept = regularityFromDays(days([0, 1]), day(3));
    expect(kept.score, 1);
    expect(kept.streak, 0);

    final wiped = regularityFromDays(days([0]), day(6));
    expect(wiped.score, 0);
    expect(wiped.streak, 0);
    expect(wiped.bestStreak, 1);
    expect(wiped.studiedToday, isFalse);
  });

  test('une reprise après une coupure relance la série sans bonus', () {
    final result = regularityFromDays(days([0, 1, 2, 3, 4, 5, 7]), day(7));
    expect(result.streak, 1);
    expect(result.bestStreak, 6);
    expect(result.score, 6);
    expect(result.studiedToday, isTrue);
  });

  test('plusieurs révisions le même jour ne comptent qu\'une fois', () {
    final result = regularityFromDays({
      DateTime(2026, 6, 2, 8),
      DateTime(2026, 6, 2, 21),
    }, DateTime(2026, 6, 2, 22));
    expect(result.workedDays, 1);
    expect(result.score, regularityDailyGain);
    expect(result.streak, 1);
  });

  test(
    'Encore et Difficile restent dans la session, Bien et Facile sortent',
    () {
      expect(repeatsInSession(FsrsRating.again), isTrue);
      expect(repeatsInSession(FsrsRating.hard), isTrue);
      expect(repeatsInSession(FsrsRating.good), isFalse);
      expect(repeatsInSession(FsrsRating.easy), isFalse);

      final queue = appendSessionRepeats<int>(
        scheduled: [2, 3],
        repeatIds: [1, 3],
        idOf: (item) => item,
        available: {1: 1},
      );
      expect(queue, [2, 3, 1]);
    },
  );
}
