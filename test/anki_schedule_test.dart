import 'package:flashcards/data/import/anki_schedule.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fsrs_dart/fsrs_dart.dart';

void main() {
  const crt = 1700000000;
  final now = DateTime.utc(2026, 1, 1);

  FsrsScheduler scheduler() => buildScheduler(
    desiredRetention: 0.9,
    weights: null,
    learningSteps: minutesToSteps(const [1, 10]),
    relearningSteps: minutesToSteps(const [10]),
    maxIntervalDays: 36500,
    enableFuzz: false,
  );

  test('une carte en révision convertit les jours depuis la création', () {
    final due = ankiDueDate(type: 2, queue: 2, due: 10, crtSeconds: crt);
    expect(
      due,
      DateTime.fromMillisecondsSinceEpoch((crt + 10 * 86400) * 1000, isUtc: true),
    );
  });

  test('une carte en apprentissage utilise un horodatage en secondes', () {
    final due = ankiDueDate(type: 1, queue: 1, due: 1700001111, crtSeconds: crt);
    expect(
      due,
      DateTime.fromMillisecondsSinceEpoch(1700001111 * 1000, isUtc: true),
    );
  });

  test('l\'état FSRS déjà enregistré est repris', () {
    final mapped = mapAnkiCard(
      card: const AnkiCardInput(
        id: 30,
        type: 2,
        queue: 2,
        due: 5,
        ivl: 4,
        reps: 3,
        lapses: 1,
        left: 0,
        data: '{"s":12.5,"d":4.2,"lrt":1700001000}',
        revlog: [],
      ),
      crtSeconds: crt,
      now: now,
      scheduler: scheduler(),
      learningSteps: minutesToSteps(const [1, 10]),
      relearningSteps: minutesToSteps(const [10]),
    );
    expect(mapped.phase, 'review');
    expect(mapped.stability, 12.5);
    expect(mapped.difficulty, 4.2);
    expect(mapped.reps, 3);
    expect(mapped.lapses, 1);
    expect(
      mapped.due,
      DateTime.fromMillisecondsSinceEpoch((crt + 5 * 86400) * 1000, isUtc: true),
    );
    expect(
      mapped.lastReview,
      DateTime.fromMillisecondsSinceEpoch(1700001000 * 1000, isUtc: true),
    );
  });

  test('une carte suspendue ou enterrée reste hors de la file', () {
    final suspended = mapAnkiCard(
      card: const AnkiCardInput(
        id: 50,
        type: 2,
        queue: -1,
        due: 3,
        ivl: 1,
        reps: 1,
        lapses: 0,
        left: 0,
        data: '{"s":4,"d":6}',
        revlog: [],
      ),
      crtSeconds: crt,
      now: now,
      scheduler: scheduler(),
      learningSteps: const [],
      relearningSteps: const [],
    );
    final buried = mapAnkiCard(
      card: const AnkiCardInput(
        id: 60,
        type: 0,
        queue: -2,
        due: 1,
        ivl: 0,
        reps: 0,
        lapses: 0,
        left: 0,
        data: '',
        revlog: [],
      ),
      crtSeconds: crt,
      now: now,
      scheduler: scheduler(),
      learningSteps: const [],
      relearningSteps: const [],
    );
    expect(suspended.suspended, isTrue);
    expect(suspended.stability, 4);
    expect(buried.buriedUntil, isNotNull);
    expect(buried.phase, 'new');
  });

  test('sans état ni historique, la carte démarre comme nouvelle', () {
    final mapped = mapAnkiCard(
      card: const AnkiCardInput(
        id: 1,
        type: 0,
        queue: 0,
        due: 4,
        ivl: 0,
        reps: 0,
        lapses: 0,
        left: 0,
        data: '',
        revlog: [],
      ),
      crtSeconds: crt,
      now: now,
      scheduler: scheduler(),
      learningSteps: const [],
      relearningSteps: const [],
    );
    expect(mapped.phase, 'new');
    expect(mapped.stability, isNull);
    expect(mapped.newPosition, 4);
  });

  test('l\'historique de révisions reconstruit un état FSRS', () {
    final mapped = mapAnkiCard(
      card: const AnkiCardInput(
        id: 40,
        type: 2,
        queue: 2,
        due: 1,
        ivl: 1,
        reps: 2,
        lapses: 0,
        left: 0,
        data: '',
        revlog: [
          AnkiRevlogInput(idMillis: 1700000001000, ease: 3, type: 1),
          AnkiRevlogInput(idMillis: 1700001001000, ease: 4, type: 1),
        ],
      ),
      crtSeconds: crt,
      now: now,
      scheduler: scheduler(),
      learningSteps: minutesToSteps(const [1, 10]),
      relearningSteps: minutesToSteps(const [10]),
    );
    expect(mapped.phase, isNot('new'));
    expect(mapped.stability, isNotNull);
    expect(mapped.difficulty, isNotNull);
  });

  test('les intervalles courts sont en français', () {
    expect(formatInterval(const Duration(seconds: 30)), 'moins d’1 min');
    expect(formatInterval(const Duration(minutes: 8)), '8 min');
    expect(formatInterval(const Duration(hours: 5)), '5 h');
    expect(formatInterval(const Duration(days: 3)), '3 j');
  });
}
