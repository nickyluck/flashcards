import 'dart:convert';
import 'dart:math' as math;

import 'package:drift/drift.dart';
import 'package:flashcards/data/db/database.dart';
import 'package:flashcards/data/import/anki_schedule.dart';
import 'package:flashcards/data/import/anki_template.dart';
import 'package:fsrs_dart/fsrs_dart.dart';

class DeckSummary {
  const DeckSummary({
    required this.deck,
    required this.news,
    required this.learning,
    required this.reviews,
    required this.dueNews,
    required this.dueReviews,
  });

  final DeckRow deck;
  final int news;
  final int learning;
  final int reviews;

  /// Nouvelles cartes encore à voir, sans le plafond du jour.
  final int dueNews;

  /// Révisions échues avant la fin du jour, sans le plafond du jour.
  final int dueReviews;

  int get total => news + learning + reviews;

  int get dueToday => dueNews + dueReviews;
}

class DueCounts {
  const DueCounts({
    required this.news,
    required this.reviews,
    required this.learning,
  });

  final int news;
  final int reviews;
  final int learning;

  int get dueToday => news + reviews;

  static const empty = DueCounts(news: 0, reviews: 0, learning: 0);
}

class DayStat {
  const DayStat({
    required this.day,
    required this.again,
    required this.hard,
    required this.good,
    required this.easy,
    required this.introduced,
  });

  final DateTime day;
  final int again;
  final int hard;
  final int good;
  final int easy;
  final int introduced;

  int get reviews => again + hard + good + easy;
}

enum PracticeSource { extraNew, ahead, recentAgain, all }

class PracticeRequest {
  const PracticeRequest({
    required this.source,
    required this.limit,
    required this.persist,
  });

  final PracticeSource source;
  final int limit;
  final bool persist;
}

class DeckNote {
  const DeckNote({
    required this.noteId,
    required this.fieldNames,
    required this.fieldValues,
    required this.preview,
    required this.deckName,
  });

  final int noteId;
  final List<String> fieldNames;
  final List<String> fieldValues;
  final String preview;
  final String deckName;
}

/// Points earned by showing up. Derived from the review log, so it stays
/// consistent if the app was closed for several days.
class Regularity {
  const Regularity({
    required this.score,
    required this.streak,
    required this.bestStreak,
    required this.studiedToday,
    required this.workedDays,
  });

  /// +[regularityDailyGain] per studied day, +[regularityBonus] every
  /// [regularityBonusEvery] consecutive days, minus an increasing penalty
  /// for each missed day. Never negative.
  final int score;

  /// Consecutive studied days ending today, or yesterday if today is still open.
  final int streak;
  final int bestStreak;
  final bool studiedToday;
  final int workedDays;

  static const empty = Regularity(
    score: 0,
    streak: 0,
    bestStreak: 0,
    studiedToday: false,
    workedDays: 0,
  );
}

const regularityDailyGain = 1;
const regularityBonusEvery = 7;
const regularityBonus = 5;

bool repeatsInSession(FsrsRating rating) {
  return rating == FsrsRating.again || rating == FsrsRating.hard;
}

class StudyStats {
  const StudyStats({
    required this.reviewsToday,
    required this.again,
    required this.hard,
    required this.good,
    required this.easy,
    required this.ratedLast30Days,
    required this.rememberedLast30Days,
    required this.dueToday,
    required this.dueTomorrow,
    required this.days,
  });

  final int reviewsToday;
  final int again;
  final int hard;
  final int good;
  final int easy;
  final int ratedLast30Days;
  final int rememberedLast30Days;
  final int dueToday;
  final int dueTomorrow;
  final List<DayStat> days;

  double? get successRate =>
      ratedLast30Days == 0 ? null : rememberedLast30Days / ratedLast30Days;
}

class CardContent {
  const CardContent({
    required this.card,
    required this.deck,
    required this.rendered,
  });

  final CardRow card;
  final DeckRow deck;
  final RenderedCard rendered;
}

class StudyService {
  StudyService(this.db);

  final AppDatabase db;

  Future<List<DeckSummary>> home(DateTime now) async {
    final decks = await _decks();
    final cards = await db.select(db.cards).get();
    final usage = await _usageSince(startOfLocalDay(now));
    final summaries = [
      for (final deck in decks) _summarize(deck, decks, cards, usage, now),
    ];
    summaries.sort((a, b) => a.deck.name.compareTo(b.deck.name));
    return summaries;
  }

  Future<List<CardRow>> queue({
    required int rootDeckId,
    required DateTime now,
  }) async {
    final decks = await _decks();
    final root = decks.where((deck) => deck.id == rootDeckId).firstOrNull;
    if (root == null) return const [];
    final family = _activeFamily(decks, root);
    if (family.isEmpty) return const [];
    final ids = family.map((deck) => deck.id).toSet();
    final cards = await (db.select(
      db.cards,
    )..where((row) => row.deckId.isIn(ids))).get();
    final usage = await _usageSince(startOfLocalDay(now));
    return _buildQueue(root, family, cards, usage, now, decks);
  }

  Future<CardContent?> contentFor(CardRow card) async {
    final note = await (db.select(
      db.notes,
    )..where((row) => row.id.equals(card.noteId))).getSingleOrNull();
    if (note == null) return null;
    final type = await (db.select(
      db.noteTypes,
    )..where((row) => row.id.equals(note.noteTypeId))).getSingleOrNull();
    final deck = await (db.select(
      db.decks,
    )..where((row) => row.id.equals(card.deckId))).getSingleOrNull();
    if (type == null || deck == null) return null;
    final template = _template(type.templatesJson, card.templateOrd);
    final rendered = renderAnkiCard(
      questionTemplate: template?['qfmt'] as String? ?? '',
      answerTemplate: template?['afmt'] as String? ?? '',
      css: type.css,
      fieldNames: _strings(type.fieldsJson),
      fieldValues: _strings(note.fieldsJson),
      cardOrd: card.templateOrd,
      deckName: deck.name,
      noteTypeName: type.name,
      templateName: template?['name'] as String? ?? 'Carte',
      tags: note.tags,
    );
    return CardContent(card: card, deck: deck, rendered: rendered);
  }

  Future<CardContent?> contentById(int cardId) async {
    final card = await (db.select(
      db.cards,
    )..where((row) => row.id.equals(cardId))).getSingleOrNull();
    if (card == null) return null;
    return contentFor(card);
  }

  Future<FsrsPreview> preview(CardRow card, DateTime now) async {
    final deck = await _deck(card.deckId);
    return schedulerFor(deck).preview(_toFsrs(card), now: now.toUtc());
  }

  Future<void> answer(CardRow card, FsrsRating rating, DateTime now) async {
    final deck = await _deck(card.deckId);
    final result = schedulerFor(deck)
        .review(_toFsrs(card), rating, now: now.toUtc());
    await db.transaction(() async {
      await _saveReviewedCard(card.id, result.card);
      await db
          .into(db.reviewLogs)
          .insert(
            ReviewLogsCompanion.insert(
              cardId: card.id,
              deckId: card.deckId,
              rating: rating.value,
              reviewedAtMillis: now.toUtc().millisecondsSinceEpoch,
              introducedNew: card.phase == 'new',
              countedReview: card.phase == 'review',
              previousPhase: card.phase,
              previousStability: Value(card.stability),
              previousDifficulty: Value(card.difficulty),
              previousDueMillis: card.dueMillis,
              previousLastReviewMillis: Value(card.lastReviewMillis),
              previousStep: card.step,
              previousReps: card.reps,
              previousLapses: card.lapses,
              previousNewPosition: card.newPosition,
              previousSuspended: card.suspended,
              previousBuriedUntilMillis: Value(card.buriedUntilMillis),
            ),
          );
    });
  }

  Future<bool> undo() async {
    final log =
        await (db.select(db.reviewLogs)
              ..orderBy([(row) => OrderingTerm.desc(row.id)])
              ..limit(1))
            .getSingleOrNull();
    if (log == null) return false;
    final card = await (db.select(
      db.cards,
    )..where((row) => row.id.equals(log.cardId))).getSingleOrNull();
    if (card == null) return false;
    final earlier =
        await (db.select(db.reviewLogs)..where(
              (row) =>
                  row.cardId.equals(card.id) &
                  row.id.isSmallerThanValue(log.id),
            ))
            .get();
    await db.transaction(() async {
      await (db.update(db.cards)..where((row) => row.id.equals(card.id))).write(
        CardsCompanion(
          phase: Value(log.previousPhase),
          stability: Value(log.previousStability),
          difficulty: Value(log.previousDifficulty),
          dueMillis: Value(log.previousDueMillis),
          lastReviewMillis: Value(log.previousLastReviewMillis),
          step: Value(log.previousStep),
          reps: Value(log.previousReps),
          lapses: Value(log.previousLapses),
          newPosition: Value(log.previousNewPosition),
          suspended: Value(log.previousSuspended),
          buriedUntilMillis: Value(log.previousBuriedUntilMillis),
          scheduleLocked: Value(earlier.isNotEmpty),
        ),
      );
      await (db.delete(
        db.reviewLogs,
      )..where((row) => row.id.equals(log.id))).go();
    });
    return true;
  }

  Future<StudyStats> stats({int? rootDeckId, required DateTime now}) async {
    final decks = await _decks();
    final ids = _scopeIds(decks, rootDeckId);
    final start = startOfLocalDay(now);
    final tomorrow = start.add(const Duration(days: 1));
    final dayAfter = start.add(const Duration(days: 2));
    final monthAgo = now.toUtc().subtract(const Duration(days: 30));
    final logs = await (db.select(
      db.reviewLogs,
    )..where((row) => row.deckId.isIn(ids))).get();
    final byName = {for (final deck in decks) deck.name: deck};
    final activeIds = ids.where((id) {
      final deck = decks.where((item) => item.id == id).firstOrNull;
      return deck != null && _branchEnabled(deck, byName);
    }).toSet();
    final cards =
        await (db.select(db.cards)..where(
              (row) => row.deckId.isIn(activeIds.isEmpty ? {-1} : activeIds),
            ))
            .get();
    var reviewsToday = 0;
    var again = 0;
    var hard = 0;
    var good = 0;
    var easy = 0;
    var rated = 0;
    var remembered = 0;
    final buckets = _dayBuckets(now);
    for (final log in logs) {
      if (log.reviewedAtMillis >= start.millisecondsSinceEpoch) {
        reviewsToday++;
        switch (log.rating) {
          case 1:
            again++;
          case 2:
            hard++;
          case 3:
            good++;
          case 4:
            easy++;
        }
      }
      final index = _dayIndex(now, log.reviewedAtMillis);
      if (index != null) {
        final bucket = buckets[index];
        switch (log.rating) {
          case 1:
            bucket.again++;
          case 2:
            bucket.hard++;
          case 3:
            bucket.good++;
          case 4:
            bucket.easy++;
        }
        if (log.introducedNew) bucket.introduced++;
      }
      if (log.reviewedAtMillis >= monthAgo.millisecondsSinceEpoch) {
        rated++;
        if (log.rating != 1) remembered++;
      }
    }
    var dueToday = 0;
    var dueTomorrow = 0;
    for (final card in cards) {
      if (card.suspended || card.phase == 'new' || _buried(card, now)) continue;
      if (card.dueMillis < tomorrow.millisecondsSinceEpoch) {
        dueToday++;
      } else if (card.dueMillis < dayAfter.millisecondsSinceEpoch) {
        dueTomorrow++;
      }
    }
    return StudyStats(
      reviewsToday: reviewsToday,
      again: again,
      hard: hard,
      good: good,
      easy: easy,
      ratedLast30Days: rated,
      rememberedLast30Days: remembered,
      dueToday: dueToday,
      dueTomorrow: dueTomorrow,
      days: [for (final bucket in buckets) bucket.toStat()],
    );
  }

  Future<Regularity> regularity({required DateTime now}) async {
    final logs = await db.select(db.reviewLogs).get();
    return regularityFromDays({
      for (final log in logs) _localDate(log.reviewedAtMillis),
    }, now);
  }

  Future<DueCounts> dueCounts({
    required int rootDeckId,
    required DateTime now,
  }) async {
    final decks = await _decks();
    final root = decks.where((deck) => deck.id == rootDeckId).firstOrNull;
    if (root == null) return DueCounts.empty;
    final family = _activeFamily(decks, root);
    if (family.isEmpty) return DueCounts.empty;
    final ids = family.map((deck) => deck.id).toSet();
    final cards = await (db.select(
      db.cards,
    )..where((row) => row.deckId.isIn(ids))).get();
    return _countDue(cards, now);
  }

  Future<DeckRow?> findDeck(int deckId) {
    return (db.select(
      db.decks,
    )..where((row) => row.id.equals(deckId))).getSingleOrNull();
  }

  Future<void> setDeckEnabled(int deckId, {required bool enabled}) async {
    final decks = await _decks();
    final root = decks.where((deck) => deck.id == deckId).firstOrNull;
    if (root == null) return;
    final ids = _family(decks, root).map((deck) => deck.id).toList();
    await (db.update(db.decks)..where((row) => row.id.isIn(ids))).write(
      DecksCompanion(enabled: Value(enabled)),
    );
  }

  Future<void> saveDeckOptions({
    required int deckId,
    required bool enabled,
    required int newPerDay,
    required int reviewsPerDay,
    required double desiredRetention,
    required int maxIntervalDays,
    required List<double> learningMinutes,
    required List<double> relearningMinutes,
    bool resetWeights = false,
  }) async {
    final current = await findDeck(deckId);
    final retention = desiredRetention.clamp(0.7, 0.99).toDouble();
    await (db.update(db.decks)..where((row) => row.id.equals(deckId))).write(
      DecksCompanion(
        enabled: Value(enabled),
        newPerDay: Value(newPerDay.clamp(0, 9999)),
        reviewsPerDay: Value(reviewsPerDay.clamp(0, 9999)),
        desiredRetention: Value(retention),
        maxIntervalDays: Value(maxIntervalDays.clamp(1, 36500)),
        learningStepsMinutes: Value(jsonEncode(learningMinutes)),
        relearningStepsMinutes: Value(jsonEncode(relearningMinutes)),
        fsrsWeights: resetWeights ? const Value(null) : const Value.absent(),
      ),
    );
    if (current != null && current.enabled != enabled) {
      await setDeckEnabled(deckId, enabled: enabled);
    }
  }

  Future<void> deleteDeck(int deckId) async {
    final decks = await _decks();
    final root = decks.where((deck) => deck.id == deckId).firstOrNull;
    if (root == null) return;
    final ids = _family(decks, root).map((deck) => deck.id).toList();
    await db.transaction(() async {
      final cards = await (db.select(
        db.cards,
      )..where((row) => row.deckId.isIn(ids))).get();
      final cardIds = cards.map((card) => card.id).toList();
      final noteIds = cards.map((card) => card.noteId).toSet();
      if (cardIds.isNotEmpty) {
        await (db.delete(
          db.reviewLogs,
        )..where((row) => row.cardId.isIn(cardIds))).go();
        await (db.delete(db.cards)..where((row) => row.id.isIn(cardIds))).go();
      }
      await (db.delete(
        db.reviewLogs,
      )..where((row) => row.deckId.isIn(ids))).go();
      for (final noteId in noteIds) {
        final left = await (db.select(
          db.cards,
        )..where((row) => row.noteId.equals(noteId))).get();
        if (left.isEmpty) {
          await (db.delete(
            db.notes,
          )..where((row) => row.id.equals(noteId))).go();
        }
      }
      await (db.delete(db.decks)..where((row) => row.id.isIn(ids))).go();
    });
  }

  Future<List<DeckNote>> notesForDeck(int deckId) async {
    final decks = await _decks();
    final root = decks.where((deck) => deck.id == deckId).firstOrNull;
    if (root == null) return const [];
    final family = _family(decks, root);
    final ids = family.map((deck) => deck.id).toSet();
    if (ids.isEmpty) return const [];
    final deckNames = {for (final deck in family) deck.id: deck.name};
    final cards = await (db.select(
      db.cards,
    )..where((row) => row.deckId.isIn(ids))).get();
    final byNote = <int, List<CardRow>>{};
    for (final card in cards) {
      byNote.putIfAbsent(card.noteId, () => []).add(card);
    }
    final notes = <DeckNote>[];
    for (final entry in byNote.entries) {
      final note = await (db.select(
        db.notes,
      )..where((row) => row.id.equals(entry.key))).getSingleOrNull();
      if (note == null) continue;
      final type = await (db.select(
        db.noteTypes,
      )..where((row) => row.id.equals(note.noteTypeId))).getSingleOrNull();
      final names = type == null ? const <String>[] : _strings(type.fieldsJson);
      final values = _strings(note.fieldsJson);
      final count = math.max(names.length, values.length);
      final fieldNames = [
        for (var i = 0; i < count; i++)
          i < names.length && names[i].trim().isNotEmpty
              ? names[i]
              : 'Champ ${i + 1}',
      ];
      final fieldValues = [
        for (var i = 0; i < count; i++) i < values.length ? values[i] : '',
      ];
      final sample = entry.value.reduce(
        (a, b) => a.templateOrd <= b.templateOrd ? a : b,
      );
      final content = await contentFor(sample);
      final preview = content?.rendered.question.plain ?? '';
      notes.add(
        DeckNote(
          noteId: note.id,
          fieldNames: fieldNames,
          fieldValues: fieldValues,
          preview: preview.isEmpty ? 'Carte vide' : preview,
          deckName: deckNames[sample.deckId] ?? root.name,
        ),
      );
    }
    notes.sort((a, b) {
      final deck = a.deckName.compareTo(b.deckName);
      return deck != 0 ? deck : a.preview.compareTo(b.preview);
    });
    return notes;
  }

  Future<void> saveNoteFields(int noteId, List<String> fields) {
    return (db.update(db.notes)..where((row) => row.id.equals(noteId))).write(
      NotesCompanion(fieldsJson: Value(jsonEncode(fields))),
    );
  }

  Future<void> deleteNote(int noteId) async {
    await db.transaction(() async {
      final cards = await (db.select(
        db.cards,
      )..where((row) => row.noteId.equals(noteId))).get();
      final cardIds = cards.map((card) => card.id).toList();
      if (cardIds.isNotEmpty) {
        await (db.delete(
          db.reviewLogs,
        )..where((row) => row.cardId.isIn(cardIds))).go();
        await (db.delete(db.cards)..where((row) => row.id.isIn(cardIds))).go();
      }
      await (db.delete(db.notes)..where((row) => row.id.equals(noteId))).go();
    });
  }

  Future<List<CardRow>> practiceQueue({
    required int rootDeckId,
    required DateTime now,
    required PracticeSource source,
    required int limit,
  }) async {
    if (limit <= 0) return const [];
    final decks = await _decks();
    final root = decks.where((deck) => deck.id == rootDeckId).firstOrNull;
    if (root == null) return const [];
    final family = _activeFamily(decks, root);
    if (family.isEmpty) return const [];
    final ids = family.map((deck) => deck.id).toSet();
    final cards = await (db.select(
      db.cards,
    )..where((row) => row.deckId.isIn(ids))).get();
    final tomorrow = startOfLocalDay(now)
        .add(const Duration(days: 1))
        .millisecondsSinceEpoch;
    final allowBuried = source == PracticeSource.all;

    bool keep(CardRow card) {
      if (card.suspended) return false;
      if (!allowBuried && _buried(card, now)) return false;
      return true;
    }

    int byDue(CardRow a, CardRow b) {
      final due = a.dueMillis.compareTo(b.dueMillis);
      return due != 0 ? due : a.id.compareTo(b.id);
    }

    final eligible = cards.where(keep).toList();
    late final List<CardRow> ordered;
    switch (source) {
      case PracticeSource.extraNew:
        final scheduled = await queue(rootDeckId: rootDeckId, now: now);
        final queuedNew = scheduled
            .where((card) => card.phase == 'new')
            .map((card) => card.id)
            .toSet();
        ordered =
            eligible
                .where(
                  (card) => card.phase == 'new' && !queuedNew.contains(card.id),
                )
                .toList()
              ..sort((a, b) {
                final position = a.newPosition.compareTo(b.newPosition);
                return position != 0 ? position : a.id.compareTo(b.id);
              });
      case PracticeSource.ahead:
        ordered =
            eligible
                .where(
                  (card) =>
                      card.phase == 'review' && card.dueMillis >= tomorrow,
                )
                .toList()
              ..sort(byDue);
      case PracticeSource.recentAgain:
        final since = now
            .toUtc()
            .subtract(const Duration(days: 7))
            .millisecondsSinceEpoch;
        final logs =
            await (db.select(db.reviewLogs)..where(
                  (row) =>
                      row.deckId.isIn(ids) &
                      row.rating.equals(1) &
                      row.reviewedAtMillis.isBiggerOrEqualValue(since),
                ))
                .get();
        final latest = <int, int>{};
        for (final log in logs) {
          final previous = latest[log.cardId];
          if (previous == null || log.reviewedAtMillis > previous) {
            latest[log.cardId] = log.reviewedAtMillis;
          }
        }
        ordered = eligible.where((card) => latest.containsKey(card.id)).toList()
          ..sort((a, b) => latest[b.id]!.compareTo(latest[a.id]!));
      case PracticeSource.all:
        ordered = eligible..sort(byDue);
    }
    if (ordered.length <= limit) return ordered;
    return ordered.sublist(0, limit);
  }

  Future<void> answerPractice(
    CardRow card,
    FsrsRating rating,
    DateTime now, {
    required bool persist,
  }) async {
    if (!persist) return;
    await answer(card, rating, now);
  }

  FsrsScheduler schedulerFor(DeckRow deck) {
    List<double>? weights;
    final raw = deck.fsrsWeights;
    if (raw != null && raw.isNotEmpty) {
      try {
        weights = normalizeFsrsWeights(jsonDecode(raw));
      } on FormatException {
        weights = null;
      }
    }
    return buildScheduler(
      desiredRetention: deck.desiredRetention,
      weights: weights,
      learningSteps: minutesToSteps(_doubles(deck.learningStepsMinutes)),
      relearningSteps: minutesToSteps(_doubles(deck.relearningStepsMinutes)),
      maxIntervalDays: deck.maxIntervalDays,
    );
  }

  Future<List<DeckRow>> _decks() async {
    final decks = await db.select(db.decks).get();
    decks.sort((a, b) => a.name.compareTo(b.name));
    return decks;
  }

  Future<DeckRow> _deck(int id) async {
    return (db.select(db.decks)..where((row) => row.id.equals(id))).getSingle();
  }

  Future<Map<int, _Usage>> _usageSince(DateTime start) async {
    final logs =
        await (db.select(db.reviewLogs)..where(
              (row) => row.reviewedAtMillis.isBiggerOrEqualValue(
                start.millisecondsSinceEpoch,
              ),
            ))
            .get();
    final usage = <int, _Usage>{};
    for (final log in logs) {
      final bucket = usage.putIfAbsent(log.deckId, _Usage.new);
      if (log.introducedNew) bucket.introduced++;
      if (log.countedReview) bucket.reviews++;
    }
    return usage;
  }

  DeckSummary _summarize(
    DeckRow root,
    List<DeckRow> decks,
    List<CardRow> cards,
    Map<int, _Usage> usage,
    DateTime now,
  ) {
    final family = _activeFamily(decks, root);
    final ids = family.map((deck) => deck.id).toSet();
    final owned = cards.where((card) => ids.contains(card.deckId)).toList();
    final queue = _buildQueue(root, family, owned, usage, now, decks);
    final due = _countDue(owned, now);
    return DeckSummary(
      deck: root,
      news: queue.where((card) => card.phase == 'new').length,
      learning: queue
          .where(
            (card) => card.phase == 'learning' || card.phase == 'relearning',
          )
          .length,
      reviews: queue.where((card) => card.phase == 'review').length,
      dueNews: due.news,
      dueReviews: due.reviews,
    );
  }

  DueCounts _countDue(Iterable<CardRow> cards, DateTime now) {
    final tomorrow = startOfLocalDay(now)
        .add(const Duration(days: 1))
        .millisecondsSinceEpoch;
    final instant = now.millisecondsSinceEpoch;
    var news = 0;
    var reviews = 0;
    var learning = 0;
    for (final card in cards) {
      if (card.suspended || _buried(card, now)) continue;
      if (card.phase == 'new') {
        news++;
      } else if (card.phase == 'review' && card.dueMillis < tomorrow) {
        reviews++;
      } else if ((card.phase == 'learning' || card.phase == 'relearning') &&
          card.dueMillis <= instant) {
        learning++;
      }
    }
    return DueCounts(news: news, reviews: reviews, learning: learning);
  }

  List<CardRow> _buildQueue(
    DeckRow root,
    List<DeckRow> family,
    List<CardRow> cards,
    Map<int, _Usage> usage,
    DateTime now,
    List<DeckRow> allDecks,
  ) {
    final tomorrow = startOfLocalDay(now).add(const Duration(days: 1));
    final byName = {for (final deck in family) deck.name: deck};

    int consumed(DeckRow deck, {required bool news}) {
      var total = 0;
      for (final member in _family(allDecks, deck)) {
        final bucket = usage[member.id];
        if (bucket == null) continue;
        total += news ? bucket.introduced : bucket.reviews;
      }
      return total;
    }

    final quotas = {
      for (final deck in family)
        deck.id: _Quota(
          news: math.max(0, deck.newPerDay - consumed(deck, news: true)),
          reviews: math.max(
            0,
            deck.reviewsPerDay - consumed(deck, news: false),
          ),
        ),
    };
    final overdueLearning = <CardRow>[];
    final reviews = <CardRow>[];
    final fresh = <CardRow>[];
    for (final card in cards) {
      if (card.suspended || _buried(card, now)) continue;
      final learning = card.phase == 'learning' || card.phase == 'relearning';
      if (learning && card.dueMillis <= now.millisecondsSinceEpoch) {
        overdueLearning.add(card);
      } else if (card.phase == 'review' &&
          card.dueMillis < tomorrow.millisecondsSinceEpoch) {
        reviews.add(card);
      } else if (card.phase == 'new') {
        fresh.add(card);
      }
    }
    int byDue(CardRow a, CardRow b) {
      final due = a.dueMillis.compareTo(b.dueMillis);
      return due != 0 ? due : a.id.compareTo(b.id);
    }

    overdueLearning.sort(byDue);
    reviews.sort(byDue);
    fresh.sort((a, b) {
      final position = a.newPosition.compareTo(b.newPosition);
      return position != 0 ? position : a.id.compareTo(b.id);
    });

    List<int> chain(int deckId) {
      final deck = byName.values.where((item) => item.id == deckId).firstOrNull;
      if (deck == null) return const [];
      final ids = <int>[];
      var name = deck.name;
      while (true) {
        final current = byName[name];
        if (current == null) return const [];
        ids.add(current.id);
        if (current.id == root.id) return ids;
        final parts = name.split('::');
        if (parts.length <= 1) return const [];
        name = parts.sublist(0, parts.length - 1).join('::');
      }
    }

    bool take(CardRow card, String kind) {
      final ids = chain(card.deckId);
      if (ids.isEmpty) return false;
      if (kind == 'learning') return true;
      for (final id in ids) {
        final quota = quotas[id];
        if (quota == null) return false;
        final left = kind == 'new' ? quota.news : quota.reviews;
        if (left <= 0) return false;
      }
      for (final id in ids) {
        final quota = quotas[id]!;
        if (kind == 'new') {
          quota.news--;
        } else {
          quota.reviews--;
        }
      }
      return true;
    }

    return [
      ...overdueLearning.where((card) => take(card, 'learning')),
      ...reviews.where((card) => take(card, 'review')),
      ...fresh.where((card) => take(card, 'new')),
    ];
  }

  Future<void> _saveReviewedCard(int id, FsrsCard card) async {
    final companion = switch (card) {
      FsrsActiveCard active => CardsCompanion(
        phase: Value(active.phase.name),
        stability: Value(active.memory.stability),
        difficulty: Value(active.memory.difficulty),
        dueMillis: Value(active.due.millisecondsSinceEpoch),
        lastReviewMillis: Value(active.lastReview.millisecondsSinceEpoch),
        step: Value(active.step),
        reps: Value(active.reps),
        lapses: Value(active.lapses),
        scheduleLocked: const Value(true),
      ),
      FsrsNewCard fresh => CardsCompanion(
        phase: const Value('new'),
        stability: const Value(null),
        difficulty: const Value(null),
        dueMillis: Value(fresh.due.millisecondsSinceEpoch),
        lastReviewMillis: const Value(null),
        step: const Value(0),
        reps: Value(fresh.reps),
        lapses: Value(fresh.lapses),
        scheduleLocked: const Value(true),
      ),
    };
    await (db.update(
      db.cards,
    )..where((row) => row.id.equals(id))).write(companion);
  }

  FsrsCard _toFsrs(CardRow card) {
    return cardToFsrs(
      MappedSchedule(
        phase: card.phase,
        stability: card.stability,
        difficulty: card.difficulty,
        due: DateTime.fromMillisecondsSinceEpoch(card.dueMillis, isUtc: true),
        lastReview: card.lastReviewMillis == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(
                card.lastReviewMillis!,
                isUtc: true,
              ),
        step: card.step,
        reps: card.reps,
        lapses: card.lapses,
        suspended: card.suspended,
        buriedUntil: card.buriedUntilMillis == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(
                card.buriedUntilMillis!,
                isUtc: true,
              ),
        newPosition: card.newPosition,
      ),
      id: card.id,
    );
  }
}

class _Usage {
  int introduced = 0;
  int reviews = 0;
}

class _DayBucket {
  _DayBucket(this.day);

  final DateTime day;
  int again = 0;
  int hard = 0;
  int good = 0;
  int easy = 0;
  int introduced = 0;

  DayStat toStat() {
    return DayStat(
      day: day,
      again: again,
      hard: hard,
      good: good,
      easy: easy,
      introduced: introduced,
    );
  }
}

List<_DayBucket> _dayBuckets(DateTime now) {
  final start = startOfLocalDay(now);
  return [
    for (var offset = 29; offset >= 0; offset--)
      _DayBucket(start.subtract(Duration(days: offset))),
  ];
}

int? _dayIndex(DateTime now, int millis) {
  final local = DateTime.fromMillisecondsSinceEpoch(
    millis,
    isUtc: true,
  ).toLocal();
  final day = DateTime(local.year, local.month, local.day);
  final start = startOfLocalDay(now);
  final diff = DateTime(
    start.year,
    start.month,
    start.day,
  ).difference(day).inDays;
  if (diff < 0 || diff > 29) return null;
  return 29 - diff;
}

class _Quota {
  _Quota({required this.news, required this.reviews});

  int news;
  int reviews;
}

DateTime startOfLocalDay(DateTime instant) {
  final local = instant.toLocal();
  return DateTime(local.year, local.month, local.day);
}

DateTime _localDate(int millis) {
  return startOfLocalDay(
    DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true),
  );
}

DateTime _nextDate(DateTime day) {
  return DateTime(day.year, day.month, day.day + 1);
}

/// [studiedDays] are the local dates that contain at least one review.
/// Today is never treated as a missed day: the penalty starts tomorrow.
Regularity regularityFromDays(Set<DateTime> studiedDays, DateTime now) {
  if (studiedDays.isEmpty) return Regularity.empty;
  final days = studiedDays.map(startOfLocalDay).toSet();
  final today = startOfLocalDay(now);
  final sorted = days.toList()..sort();
  var score = 0;
  var streak = 0;
  var best = 0;
  var missStreak = 0;
  for (var day = sorted.first; !day.isAfter(today); day = _nextDate(day)) {
    if (days.contains(day)) {
      missStreak = 0;
      streak += 1;
      if (streak > best) best = streak;
      score += regularityDailyGain;
      if (streak % regularityBonusEvery == 0) score += regularityBonus;
    } else if (day != today) {
      streak = 0;
      missStreak += 1;
      score -= missStreak;
      if (score < 0) score = 0;
    }
  }
  final studiedToday = days.contains(today);
  final yesterday = DateTime(today.year, today.month, today.day - 1);
  final alive = studiedToday || days.contains(yesterday);
  return Regularity(
    score: score,
    streak: alive ? streak : 0,
    bestStreak: best,
    studiedToday: studiedToday,
    workedDays: days.length,
  );
}

List<T> appendSessionRepeats<T>({
  required List<T> scheduled,
  required List<int> repeatIds,
  required int Function(T item) idOf,
  required Map<int, T> available,
}) {
  final present = scheduled.map(idOf).toSet();
  final extra = <T>[];
  for (final id in repeatIds) {
    if (present.contains(id)) continue;
    final item = available[id];
    if (item != null) extra.add(item);
  }
  return [...scheduled, ...extra];
}

bool _buried(CardRow card, DateTime now) {
  final until = card.buriedUntilMillis;
  return until != null && until > now.millisecondsSinceEpoch;
}

List<DeckRow> _family(List<DeckRow> decks, DeckRow root) {
  return [
    for (final deck in decks)
      if (deck.name == root.name || deck.name.startsWith('${root.name}::'))
        deck,
  ];
}

/// Decks that contribute cards when [root] is studied: [root] itself and the
/// descendants that stay enabled all the way down from [root].
List<DeckRow> _activeFamily(List<DeckRow> decks, DeckRow root) {
  if (!root.enabled) return const [];
  final byName = {for (final deck in decks) deck.name: deck};
  return [
    for (final deck in _family(decks, root))
      if (_enabledFrom(root, deck, byName)) deck,
  ];
}

bool _enabledFrom(DeckRow root, DeckRow deck, Map<String, DeckRow> byName) {
  var name = deck.name;
  while (true) {
    final current = byName[name];
    if (current == null || !current.enabled) return false;
    if (current.name == root.name) return true;
    final parts = name.split('::');
    if (parts.length <= 1) return false;
    name = parts.sublist(0, parts.length - 1).join('::');
  }
}

bool _branchEnabled(DeckRow deck, Map<String, DeckRow> byName) {
  var name = deck.name;
  while (true) {
    final current = byName[name];
    if (current == null || !current.enabled) return false;
    final parts = name.split('::');
    if (parts.length <= 1) return true;
    name = parts.sublist(0, parts.length - 1).join('::');
  }
}

List<double>? parseStepMinutes(String raw) {
  final parts = raw.split(RegExp(r'[\s,;]+')).where((part) => part.isNotEmpty);
  final values = <double>[];
  for (final part in parts) {
    final value = double.tryParse(part.replaceAll(',', '.'));
    if (value == null || value <= 0 || !value.isFinite) return null;
    values.add(value);
  }
  if (values.isEmpty) return null;
  return values;
}

String formatStepMinutes(String raw) {
  final values = _doubles(raw);
  if (values.isEmpty) return '';
  return values
      .map(
        (value) =>
            value == value.roundToDouble() ? '${value.round()}' : '$value',
      )
      .join(' ');
}

Set<int> _scopeIds(List<DeckRow> decks, int? rootDeckId) {
  if (rootDeckId == null) return decks.map((deck) => deck.id).toSet();
  final root = decks.where((deck) => deck.id == rootDeckId).firstOrNull;
  if (root == null) return {};
  return _family(decks, root).map((deck) => deck.id).toSet();
}

List<String> _strings(String raw) {
  final decoded = jsonDecode(raw);
  if (decoded is! List) return const [];
  return [for (final item in decoded) item.toString()];
}

List<double> _doubles(String raw) {
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! List) return const [1, 10];
    return [
      for (final item in decoded)
        if (item is num && item > 0) item.toDouble(),
    ];
  } on FormatException {
    return const [1, 10];
  }
}

Map<String, dynamic>? _template(String raw, int ord) {
  final decoded = jsonDecode(raw);
  if (decoded is! List) return null;
  Map<String, dynamic>? first;
  for (final item in decoded) {
    if (item is! Map) continue;
    final map = item.cast<String, dynamic>();
    first ??= map;
    if (map['ord'] == ord) return map;
  }
  return first;
}
