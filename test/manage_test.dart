import 'package:drift/drift.dart' hide isNull;
import 'package:flashcards/data/db/database.dart';
import 'package:flashcards/review/study_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fsrs_dart/fsrs_dart.dart';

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

  Future<int> addCard(
    int deckId, {
    required String phase,
    required int dueMillis,
    int noteId = 0,
    int templateOrd = 0,
    bool suspended = false,
  }) {
    return db
        .into(db.cards)
        .insert(
          CardsCompanion.insert(
            noteId: noteId == 0 ? deckId : noteId,
            deckId: deckId,
            templateOrd: templateOrd,
            phase: phase,
            dueMillis: dueMillis,
            suspended: Value(suspended),
          ),
        );
  }

  Future<void> addLog({
    required int cardId,
    required int deckId,
    required int rating,
    required DateTime at,
    bool introducedNew = false,
  }) {
    return db
        .into(db.reviewLogs)
        .insert(
          ReviewLogsCompanion.insert(
            cardId: cardId,
            deckId: deckId,
            rating: rating,
            reviewedAtMillis: at.toUtc().millisecondsSinceEpoch,
            introducedNew: introducedNew,
            countedReview: !introducedNew,
            previousPhase: introducedNew ? 'new' : 'review',
            previousDueMillis: 0,
            previousStep: 0,
            previousReps: 0,
            previousLapses: 0,
            previousNewPosition: 0,
            previousSuspended: false,
          ),
        );
  }

  test(
    'désactiver un paquet désactive ses sous-paquets, le réactiver les rallume',
    () async {
      final parent = await addDeck('Langues');
      final child = await addDeck('Langues::Vocabulaire');
      final grand = await addDeck('Langues::Vocabulaire::Verbes');
      final other = await addDeck('Sciences');

      await study.setDeckEnabled(child, enabled: false);
      await study.setDeckEnabled(parent, enabled: false);
      expect((await study.findDeck(parent))!.enabled, isFalse);
      expect((await study.findDeck(child))!.enabled, isFalse);
      expect((await study.findDeck(grand))!.enabled, isFalse);
      expect((await study.findDeck(other))!.enabled, isTrue);

      await study.setDeckEnabled(parent, enabled: true);
      expect((await study.findDeck(child))!.enabled, isTrue);
      expect((await study.findDeck(grand))!.enabled, isTrue);
      expect((await study.findDeck(other))!.enabled, isTrue);
    },
  );

  test(
    'enregistrer les limites ne réactive pas un sous-paquet coupé',
    () async {
      final parent = await addDeck('Langues');
      final child = await addDeck('Langues::Vocabulaire');
      await study.setDeckEnabled(child, enabled: false);
      await study.saveDeckOptions(
        deckId: parent,
        enabled: true,
        newPerDay: 5,
        reviewsPerDay: 10,
        desiredRetention: 0.9,
        maxIntervalDays: 100,
        learningMinutes: const [1, 10],
        relearningMinutes: const [10],
      );
      expect((await study.findDeck(parent))!.newPerDay, 5);
      expect((await study.findDeck(child))!.enabled, isFalse);

      await study.saveDeckOptions(
        deckId: parent,
        enabled: false,
        newPerDay: 5,
        reviewsPerDay: 10,
        desiredRetention: 0.9,
        maxIntervalDays: 100,
        learningMinutes: const [1, 10],
        relearningMinutes: const [10],
      );
      expect((await study.findDeck(child))!.enabled, isFalse);
      await study.saveDeckOptions(
        deckId: parent,
        enabled: true,
        newPerDay: 5,
        reviewsPerDay: 10,
        desiredRetention: 0.9,
        maxIntervalDays: 100,
        learningMinutes: const [1, 10],
        relearningMinutes: const [10],
      );
      expect((await study.findDeck(child))!.enabled, isTrue);
    },
  );

  test('les dues du jour ignorent le plafond de la séance', () async {
    final deckId = await addDeck('Sciences', newPerDay: 1, reviewsPerDay: 1);
    final now = DateTime(2026, 6, 1, 12);
    final later = DateTime(2026, 6, 3, 12).millisecondsSinceEpoch;
    await addCard(deckId, phase: 'new', dueMillis: 1, templateOrd: 1);
    await addCard(deckId, phase: 'new', dueMillis: 2, templateOrd: 2);
    await addCard(
      deckId,
      phase: 'review',
      dueMillis: now.millisecondsSinceEpoch - 1000,
      templateOrd: 3,
    );
    await addCard(
      deckId,
      phase: 'review',
      dueMillis: now.millisecondsSinceEpoch - 500,
      templateOrd: 4,
    );
    await addCard(deckId, phase: 'review', dueMillis: later, templateOrd: 5);

    final summary = (await study.home(now)).single;
    expect(summary.news, 1);
    expect(summary.reviews, 1);
    expect(summary.dueNews, 2);
    expect(summary.dueReviews, 2);
    expect(summary.dueToday, 4);

    final due = await study.dueCounts(rootDeckId: deckId, now: now);
    expect(due.news, summary.dueNews);
    expect(due.reviews, summary.dueReviews);
  });

  test('supprimer un paquet retire ses sous-paquets et garde une note encore utilisée', () async {
    final parent = await addDeck('Langues');
    final child = await addDeck('Langues::Vocabulaire');
    final other = await addDeck('Sciences');
    final shared = await db
        .into(db.notes)
        .insert(
          NotesCompanion.insert(
            guid: 'shared',
            noteTypeId: 1,
            fieldsJson: '["a","b"]',
          ),
        );
    final only = await db
        .into(db.notes)
        .insert(
          NotesCompanion.insert(
            guid: 'only',
            noteTypeId: 1,
            fieldsJson: '["c","d"]',
          ),
        );
    await addCard(
      parent,
      phase: 'new',
      dueMillis: 0,
      noteId: shared,
      templateOrd: 0,
    );
    await addCard(
      other,
      phase: 'new',
      dueMillis: 0,
      noteId: shared,
      templateOrd: 1,
    );
    final onlyCard = await addCard(
      child,
      phase: 'review',
      dueMillis: 0,
      noteId: only,
      templateOrd: 0,
    );
    await addLog(
      cardId: onlyCard,
      deckId: child,
      rating: 3,
      at: DateTime(2026, 6, 1, 12),
    );

    await study.deleteDeck(parent);

    expect(await study.findDeck(parent), isNull);
    expect(await study.findDeck(child), isNull);
    expect((await study.findDeck(other))!.name, 'Sciences');
    final notes = await db.select(db.notes).get();
    expect(notes.map((note) => note.id), [shared]);
    final cards = await db.select(db.cards).get();
    expect(cards, hasLength(1));
    expect(cards.single.deckId, other);
    expect(await db.select(db.reviewLogs).get(), isEmpty);
  });

  test(
    'modifier puis supprimer une note conserve le html des images',
    () async {
      final deckId = await addDeck('Images');
      final noteId = await db
          .into(db.notes)
          .insert(
            NotesCompanion.insert(
              guid: 'img',
              noteTypeId: 1,
              fieldsJson: '["Question","<img src=\\"a.png\\">"]',
            ),
          );
      await addCard(deckId, phase: 'new', dueMillis: 0, noteId: noteId);

      await study.saveNoteFields(noteId, ['Question', '<img src="b.png">']);
      final note = await (db.select(
        db.notes,
      )..where((row) => row.id.equals(noteId))).getSingle();
      expect(note.fieldsJson, contains('<img src=\\"b.png\\">'));

      await study.deleteNote(noteId);
      expect(await db.select(db.notes).get(), isEmpty);
      expect(await db.select(db.cards).get(), isEmpty);
    },
  );

  test('une révision ciblée sans planning ne change pas l\'échéance', () async {
    final deckId = await addDeck('Sciences', newPerDay: 1);
    final now = DateTime(2026, 6, 1, 12);
    final later = DateTime(2026, 8, 1).millisecondsSinceEpoch;
    await addCard(deckId, phase: 'new', dueMillis: 1, templateOrd: 1);
    await addCard(deckId, phase: 'new', dueMillis: 2, templateOrd: 2);
    await addCard(deckId, phase: 'new', dueMillis: 3, templateOrd: 3);
    final aheadId = await addCard(
      deckId,
      phase: 'review',
      dueMillis: later,
      noteId: deckId + 50,
      templateOrd: 0,
    );
    final failedId = await addCard(
      deckId,
      phase: 'review',
      dueMillis: now.millisecondsSinceEpoch,
      noteId: deckId + 51,
      templateOrd: 0,
    );
    final fineId = await addCard(
      deckId,
      phase: 'review',
      dueMillis: now.millisecondsSinceEpoch - 10,
      noteId: deckId + 52,
      templateOrd: 0,
    );
    await addLog(cardId: failedId, deckId: deckId, rating: 1, at: now);
    await addLog(cardId: fineId, deckId: deckId, rating: 3, at: now);
    await addLog(
      cardId: aheadId,
      deckId: deckId,
      rating: 1,
      at: now.subtract(const Duration(days: 8)),
    );

    final extra = await study.practiceQueue(
      rootDeckId: deckId,
      now: now,
      source: PracticeSource.extraNew,
      limit: 10,
    );
    expect(extra, hasLength(2));
    expect(extra.every((card) => card.phase == 'new'), isTrue);

    final ahead = await study.practiceQueue(
      rootDeckId: deckId,
      now: now,
      source: PracticeSource.ahead,
      limit: 10,
    );
    expect(ahead.map((card) => card.id), [aheadId]);

    final recent = await study.practiceQueue(
      rootDeckId: deckId,
      now: now,
      source: PracticeSource.recentAgain,
      limit: 10,
    );
    expect(recent.map((card) => card.id), [failedId]);

    final before = (await (db.select(
      db.cards,
    )..where((row) => row.id.equals(aheadId))).getSingle()).dueMillis;
    await study.answerPractice(
      ahead.single,
      FsrsRating.good,
      now,
      persist: false,
    );
    final after = await (db.select(
      db.cards,
    )..where((row) => row.id.equals(aheadId))).getSingle();
    expect(after.dueMillis, before);
    expect(await db.select(db.reviewLogs).get(), hasLength(3));

    await study.answerPractice(
      ahead.single,
      FsrsRating.again,
      now,
      persist: true,
    );
    final changed = await (db.select(
      db.cards,
    )..where((row) => row.id.equals(aheadId))).getSingle();
    expect(changed.dueMillis, isNot(before));
    expect(await db.select(db.reviewLogs).get(), hasLength(4));
  });

  test('les cartes d\'un sous-paquet sont listées depuis le parent', () async {
    final parent = await addDeck('Langues');
    final child = await addDeck('Langues::Vocabulaire');
    final noteId = await db
        .into(db.notes)
        .insert(
          NotesCompanion.insert(
            guid: 'mot',
            noteTypeId: 1,
            fieldsJson: '["chat","cat"]',
          ),
        );
    await addCard(child, phase: 'new', dueMillis: 0, noteId: noteId);

    final fromParent = await study.notesForDeck(parent);
    expect(fromParent, hasLength(1));
    expect(fromParent.single.deckName, 'Langues::Vocabulaire');
    expect(fromParent.single.preview, 'Carte vide');
    expect(await study.notesForDeck(child), hasLength(1));
  });

  test('les statistiques comptent les résultats jour après jour', () async {
    final deckId = await addDeck('Sciences');
    final today = DateTime(2026, 6, 15, 12);
    final yesterday = DateTime(2026, 6, 14, 15);
    final cardId = await addCard(
      deckId,
      phase: 'review',
      dueMillis: 0,
      templateOrd: 1,
    );
    await addLog(
      cardId: cardId,
      deckId: deckId,
      rating: 1,
      at: today,
      introducedNew: true,
    );
    await addLog(cardId: cardId, deckId: deckId, rating: 3, at: yesterday);
    await addLog(
      cardId: cardId,
      deckId: deckId,
      rating: 4,
      at: DateTime(2026, 4, 1, 12),
    );

    final stats = await study.stats(now: today);
    expect(stats.days, hasLength(30));
    expect(stats.days.last.again, 1);
    expect(stats.days.last.introduced, 1);
    expect(stats.days[stats.days.length - 2].good, 1);
    expect(stats.days.first.reviews, 0);
    expect(stats.reviewsToday, 1);
    final shown = stats.days.fold<int>(0, (sum, day) => sum + day.reviews);
    expect(shown, 2);
  });
}
