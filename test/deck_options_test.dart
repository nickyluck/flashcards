import 'dart:math' as math;

import 'package:drift/drift.dart' hide isNull;
import 'package:flashcards/data/db/database.dart';
import 'package:flashcards/review/study_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late StudyService study;

  setUp(() {
    db = AppDatabase.memory();
    study = StudyService(db);
  });

  tearDown(() => db.close());

  Future<int> addDeck(
    String name, {
    int newPerDay = 20,
    int reviewsPerDay = 200,
  }) {
    return db
        .into(db.decks)
        .insert(
          DecksCompanion.insert(
            ankiId: name.hashCode,
            name: name,
            newPerDay: Value(newPerDay),
            reviewsPerDay: Value(reviewsPerDay),
          ),
        );
  }

  Future<int> addCard(int deckId, {required String phase, int dueMillis = 0}) {
    return db
        .into(db.cards)
        .insert(
          CardsCompanion.insert(
            noteId: deckId,
            deckId: deckId,
            templateOrd: dueMillis,
            phase: phase,
            dueMillis: dueMillis,
          ),
        );
  }

  test('un sous-paquet désactivé sort de la file du parent', () async {
    final parent = await addDeck('Langues');
    final child = await addDeck('Langues::Vocabulaire', newPerDay: 10);
    await addCard(parent, phase: 'new');
    await addCard(child, phase: 'new');
    final now = DateTime.utc(2026, 6, 1, 12);

    expect(await study.queue(rootDeckId: parent, now: now), hasLength(2));

    await study.setDeckEnabled(child, enabled: false);
    final queue = await study.queue(rootDeckId: parent, now: now);
    expect(queue, hasLength(1));
    expect(queue.single.deckId, parent);

    final home = await study.home(now);
    final parentSummary = home.singleWhere((item) => item.deck.id == parent);
    final childSummary = home.singleWhere((item) => item.deck.id == child);
    expect(parentSummary.news, 1);
    expect(childSummary.news, 0);
    expect(childSummary.deck.enabled, isFalse);

    expect(await study.queue(rootDeckId: child, now: now), isEmpty);
  });

  test(
    'les limites du jour plafonnent les nouvelles cartes et les révisions',
    () async {
      final deckId = await addDeck('Sciences', newPerDay: 1, reviewsPerDay: 1);
      await addCard(deckId, phase: 'new', dueMillis: 1);
      await addCard(deckId, phase: 'new', dueMillis: 2);
      await addCard(deckId, phase: 'review', dueMillis: 3);
      await addCard(deckId, phase: 'review', dueMillis: 4);
      final now = DateTime.utc(2026, 6, 1, 12);

      final queue = await study.queue(rootDeckId: deckId, now: now);
      expect(queue.where((card) => card.phase == 'new'), hasLength(1));
      expect(queue.where((card) => card.phase == 'review'), hasLength(1));

      await study.saveDeckOptions(
        deckId: deckId,
        enabled: true,
        newPerDay: 0,
        reviewsPerDay: 0,
        desiredRetention: 0.8,
        maxIntervalDays: 30,
        learningMinutes: const [1, 10],
        relearningMinutes: const [10],
        resetWeights: true,
      );
      expect(await study.queue(rootDeckId: deckId, now: now), isEmpty);
      final deck = await study.findDeck(deckId);
      expect(deck!.desiredRetention, 0.8);
      expect(deck.maxIntervalDays, 30);
      expect(deck.fsrsWeights, isNull);
      expect(parseStepMinutes('1 10'), [1, 10]);
      expect(parseStepMinutes(''), isNull);
    },
  );

  test('la limite du paquet étudié plafonne aussi ses sous-paquets', () async {
    final parent = await addDeck('Langues', newPerDay: 2, reviewsPerDay: 1);
    final child = await addDeck(
      'Langues::Vocabulaire',
      newPerDay: 20,
      reviewsPerDay: 20,
    );
    final now = DateTime.utc(2026, 6, 1, 12);
    for (final due in [1, 2, 3]) {
      await addCard(child, phase: 'new', dueMillis: due);
    }
    for (final due in [4, 5]) {
      await addCard(child, phase: 'review', dueMillis: due);
    }

    final fromParent = await study.queue(rootDeckId: parent, now: now);
    expect(fromParent.where((card) => card.phase == 'new'), hasLength(2));
    expect(fromParent.where((card) => card.phase == 'review'), hasLength(1));

    final fromChild = await study.queue(rootDeckId: child, now: now);
    expect(fromChild.where((card) => card.phase == 'new'), hasLength(3));
    expect(fromChild.where((card) => card.phase == 'review'), hasLength(2));

    final home = await study.home(now);
    final parentSummary = home.singleWhere((item) => item.deck.id == parent);
    expect(parentSummary.news, 2);
    expect(parentSummary.reviews, 1);
    expect(parentSummary.dueNews, 3);
    expect(parentSummary.dueReviews, 2);
  });

  test(
    'un sous-paquet peut imposer un plafond plus bas que son parent',
    () async {
      final parent = await addDeck('Langues', newPerDay: 20, reviewsPerDay: 20);
      final child = await addDeck(
        'Langues::Vocabulaire',
        newPerDay: 1,
        reviewsPerDay: 1,
      );
      final now = DateTime.utc(2026, 6, 1, 12);
      await addCard(child, phase: 'new', dueMillis: 1);
      await addCard(child, phase: 'new', dueMillis: 2);
      await addCard(child, phase: 'review', dueMillis: 3);
      await addCard(child, phase: 'review', dueMillis: 4);

      final queue = await study.queue(rootDeckId: parent, now: now);
      expect(queue.where((card) => card.phase == 'new'), hasLength(1));
      expect(queue.where((card) => card.phase == 'review'), hasLength(1));
    },
  );

  test(
    'les cartes déjà vues aujourd\'hui comptent dans le plafond du parent',
    () async {
      final parent = await addDeck('Langues', newPerDay: 2);
      final child = await addDeck('Langues::Vocabulaire', newPerDay: 20);
      final now = DateTime.utc(2026, 6, 1, 12);
      final seen = await addCard(child, phase: 'learning', dueMillis: 1);
      await addCard(child, phase: 'new', dueMillis: 2);
      await addCard(child, phase: 'new', dueMillis: 3);
      await db
          .into(db.reviewLogs)
          .insert(
            ReviewLogsCompanion.insert(
              cardId: seen,
              deckId: child,
              rating: 1,
              reviewedAtMillis: now.millisecondsSinceEpoch,
              introducedNew: true,
              countedReview: false,
              previousPhase: 'new',
              previousDueMillis: 0,
              previousStep: 0,
              previousReps: 0,
              previousLapses: 0,
              previousNewPosition: 0,
              previousSuspended: false,
            ),
          );

      final queue = await study.queue(rootDeckId: parent, now: now);
      expect(queue.where((card) => card.phase == 'new'), hasLength(1));
    },
  );

  test('une carte en apprentissage attend son délai hors session', () async {
    final deckId = await addDeck('Sciences');
    final now = DateTime.utc(2026, 6, 1, 12);
    final soon = now.add(const Duration(minutes: 10)).millisecondsSinceEpoch;
    final overdue = now
        .subtract(const Duration(minutes: 1))
        .millisecondsSinceEpoch;
    await addCard(deckId, phase: 'learning', dueMillis: soon);
    await addCard(deckId, phase: 'relearning', dueMillis: overdue);

    final queue = await study.queue(rootDeckId: deckId, now: now);
    expect(queue.map((card) => card.dueMillis), [overdue]);
  });

  test('l\'ordre aléatoire mélange chaque groupe avant le plafond', () async {
    final deckId = await addDeck('Sciences', newPerDay: 20, reviewsPerDay: 20);
    final now = DateTime.utc(2026, 6, 1, 12);
    final overdue = now
        .subtract(const Duration(minutes: 1))
        .millisecondsSinceEpoch;
    await db
        .into(db.cards)
        .insert(
          CardsCompanion.insert(
            noteId: 1,
            deckId: deckId,
            templateOrd: 0,
            phase: 'learning',
            dueMillis: overdue,
          ),
        );
    await db
        .into(db.cards)
        .insert(
          CardsCompanion.insert(
            noteId: 2,
            deckId: deckId,
            templateOrd: 0,
            phase: 'review',
            dueMillis: 20,
          ),
        );
    await db
        .into(db.cards)
        .insert(
          CardsCompanion.insert(
            noteId: 3,
            deckId: deckId,
            templateOrd: 0,
            phase: 'review',
            dueMillis: 10,
          ),
        );
    for (final position in [1, 2, 3]) {
      await db
          .into(db.cards)
          .insert(
            CardsCompanion.insert(
              noteId: 10 + position,
              deckId: deckId,
              templateOrd: 0,
              phase: 'new',
              dueMillis: 0,
              newPosition: Value(position),
            ),
          );
    }

    final steady = await study.queue(
      rootDeckId: deckId,
      now: now,
      random: math.Random(1),
    );
    expect(steady.map((card) => card.phase), [
      'learning',
      'review',
      'review',
      'new',
      'new',
      'new',
    ]);
    expect(
      steady
          .where((card) => card.phase == 'review')
          .map((card) => card.dueMillis),
      [10, 20],
    );
    expect(
      steady
          .where((card) => card.phase == 'new')
          .map((card) => card.newPosition),
      [1, 2, 3],
    );

    await study.saveDeckOptions(
      deckId: deckId,
      enabled: true,
      newPerDay: 20,
      reviewsPerDay: 20,
      desiredRetention: 0.9,
      maxIntervalDays: 36500,
      learningMinutes: const [1, 10],
      relearningMinutes: const [10],
      randomOrder: true,
    );

    final shuffled = await study.queue(
      rootDeckId: deckId,
      now: now,
      random: math.Random(1),
    );
    expect(shuffled.map((card) => card.phase), [
      'learning',
      'review',
      'review',
      'new',
      'new',
      'new',
    ]);
    expect(
      shuffled
          .where((card) => card.phase == 'new')
          .map((card) => card.newPosition),
      isNot([1, 2, 3]),
    );

    await study.saveDeckOptions(
      deckId: deckId,
      enabled: true,
      newPerDay: 1,
      reviewsPerDay: 20,
      desiredRetention: 0.9,
      maxIntervalDays: 36500,
      learningMinutes: const [1, 10],
      relearningMinutes: const [10],
      randomOrder: true,
    );
    final capped = await study.queue(
      rootDeckId: deckId,
      now: now,
      random: math.Random(1),
    );
    final cappedNew = capped.where((card) => card.phase == 'new').toList();
    expect(cappedNew, hasLength(1));
    expect(cappedNew.single.newPosition, isNot(1));
  });
}
