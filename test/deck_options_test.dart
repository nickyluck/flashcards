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

  Future<int> addDeck(String name, {int newPerDay = 20, int reviewsPerDay = 200}) {
    return db.into(db.decks).insert(
      DecksCompanion.insert(
        ankiId: name.hashCode,
        name: name,
        newPerDay: Value(newPerDay),
        reviewsPerDay: Value(reviewsPerDay),
      ),
    );
  }

  Future<void> addCard(int deckId, {required String phase, int dueMillis = 0}) {
    return db.into(db.cards).insert(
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

  test('les limites du jour plafonnent les nouvelles cartes et les révisions', () async {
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
  });
}
