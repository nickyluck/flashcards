import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart';
import 'package:flashcards/data/db/database.dart';
import 'package:flashcards/data/import/anki_collection.dart';
import 'package:flashcards/data/import/anki_schedule.dart';
import 'package:fsrs_dart/fsrs_dart.dart';
import 'package:path/path.dart' as p;

class ImportException implements Exception {
  ImportException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ImportSummary {
  const ImportSummary({
    required this.decks,
    required this.notes,
    required this.cards,
  });

  final int decks;
  final int notes;
  final int cards;
}

class ApkgImporter {
  ApkgImporter({required this.db, required this.mediaDir});

  final AppDatabase db;
  final Directory mediaDir;
  final AnkiCollectionReader reader = const AnkiCollectionReader();

  Future<ImportSummary> importFile(File file, {DateTime? now}) async {
    final bytes = await file.readAsBytes();
    Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(bytes);
    } on Object {
      throw ImportException('Ce fichier n\'est pas un paquet Anki lisible.');
    }
    final databaseBytes = _databaseBytes(archive);
    final temp = File(
      p.join(
        Directory.systemTemp.path,
        'anki-import-${DateTime.now().microsecondsSinceEpoch}.sqlite',
      ),
    );
    await temp.writeAsBytes(databaseBytes, flush: true);
    late AnkiCollectionData collection;
    try {
      collection = reader.read(temp.path);
    } on ImportException {
      rethrow;
    } on Object {
      throw ImportException('Ce fichier n\'est pas un paquet Anki lisible.');
    } finally {
      if (await temp.exists()) await temp.delete();
    }
    await mediaDir.create(recursive: true);
    await _copyMedia(archive);
    return _store(collection, now ?? DateTime.now().toUtc());
  }

  Uint8List _databaseBytes(Archive archive) {
    final entry = [
      _entry(archive, 'collection.anki21b'),
      _entry(archive, 'collection.anki21'),
      _entry(archive, 'collection.anki2'),
    ].whereType<ArchiveFile>().firstOrNull;
    if (entry == null) {
      throw ImportException('Ce fichier n\'est pas un paquet Anki lisible.');
    }
    final raw = entry.readBytes();
    if (raw == null || raw.isEmpty) {
      throw ImportException('Ce fichier n\'est pas un paquet Anki lisible.');
    }
    if (_isSqlite(raw)) return raw;
    try {
      final decoded = ZstdDecoder().decodeBytes(raw);
      if (!_isSqlite(decoded)) {
        throw ImportException('Ce fichier n\'est pas un paquet Anki lisible.');
      }
      return decoded;
    } on ImportException {
      rethrow;
    } on Object {
      throw ImportException('Impossible de décompresser la base Anki.');
    }
  }

  Future<void> _copyMedia(Archive archive) async {
    final mapEntry = _entry(archive, 'media');
    if (mapEntry == null) return;
    final raw = mapEntry.readBytes();
    if (raw == null || raw.isEmpty) return;
    Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(raw));
    } on FormatException {
      return;
    }
    if (decoded is! Map) return;
    for (final entry in decoded.entries) {
      final archived = _entry(archive, entry.key.toString());
      final name = entry.value;
      if (archived == null || name is! String) continue;
      final safe = _safeName(name);
      if (safe == null) continue;
      final bytes = archived.readBytes();
      if (bytes == null) continue;
      final target = File(p.join(mediaDir.path, safe));
      await target.writeAsBytes(bytes, flush: true);
    }
  }

  Future<ImportSummary> _store(AnkiCollectionData collection, DateTime now) async {
    final activeDecks = [
      for (final deck in collection.decks)
        if (!deck.dynamicDeck) deck,
    ];
    final decksByAnkiId = {for (final deck in activeDecks) deck.id: deck};
    final typesByAnkiId = {for (final type in collection.noteTypes) type.id: type};
    final notesById = {for (final note in collection.notes) note.id: note};
    final revlogByCard = <int, List<AnkiRevlogInput>>{};
    for (final entry in collection.revlog) {
      revlogByCard.putIfAbsent(entry.cardId, () => []).add(
        AnkiRevlogInput(idMillis: entry.idMillis, ease: entry.ease, type: entry.type),
      );
    }
    final schedulers = <int, FsrsScheduler>{
      for (final deck in activeDecks)
        deck.id: buildScheduler(
          desiredRetention: deck.desiredRetention,
          weights: deck.weights,
          learningSteps: minutesToSteps(deck.learningMinutes),
          relearningSteps: minutesToSteps(deck.relearningMinutes),
          maxIntervalDays: deck.maxIntervalDays,
        ),
    };

    var deckCount = 0;
    var noteCount = 0;
    var cardCount = 0;

    await db.transaction(() async {
      final deckIds = <int, int>{};
      for (final deck in activeDecks) {
        deckIds[deck.id] = await _upsertDeck(deck);
        deckCount++;
      }
      final typeIds = <int, int>{};
      for (final type in collection.noteTypes) {
        typeIds[type.id] = await _upsertNoteType(type);
      }

      final cardsByNote = <int, List<AnkiCardData>>{};
      for (final card in collection.cards) {
        cardsByNote.putIfAbsent(card.noteId, () => []).add(card);
      }

      for (final noteEntry in cardsByNote.entries) {
        final note = notesById[noteEntry.key];
        if (note == null || note.guid.isEmpty) continue;
        final type = typesByAnkiId[note.noteTypeId];
        final localTypeId = typeIds[note.noteTypeId];
        if (type == null || localTypeId == null) continue;
        final noteId = await _upsertNote(note, localTypeId);
        noteCount++;
        final keptOrds = <int>{};
        for (final card in noteEntry.value) {
          final deck = decksByAnkiId[card.deckId];
          final localDeckId = deckIds[card.deckId];
          if (deck == null || localDeckId == null) continue;
          final schedule = mapAnkiCard(
            card: AnkiCardInput(
              id: card.id,
              type: card.type,
              queue: card.queue,
              due: card.due,
              ivl: card.ivl,
              reps: card.reps,
              lapses: card.lapses,
              left: card.left,
              data: card.data,
              revlog: revlogByCard[card.id] ?? const [],
            ),
            crtSeconds: collection.crtSeconds,
            now: now,
            scheduler: schedulers[deck.id]!,
            learningSteps: minutesToSteps(deck.learningMinutes),
            relearningSteps: minutesToSteps(deck.relearningMinutes),
          );
          await _upsertCard(
            noteId: noteId,
            deckId: localDeckId,
            ord: card.ord,
            schedule: schedule,
          );
          keptOrds.add(card.ord);
          cardCount++;
        }
        await _dropMissingCards(noteId, keptOrds);
      }
      await _dropEmptyDecks();
    });

    return ImportSummary(decks: deckCount, notes: noteCount, cards: cardCount);
  }

  Future<int> _upsertDeck(AnkiDeckData deck) async {
    final existing = await (db.select(db.decks)
          ..where((row) => row.name.equals(deck.name)))
        .getSingleOrNull();
    final weights = deck.weights == null ? null : jsonEncode(deck.weights);
    if (existing == null) {
      return db.into(db.decks).insert(
        DecksCompanion.insert(
          ankiId: deck.id,
          name: deck.name,
          desiredRetention: Value(deck.desiredRetention),
          fsrsWeights: Value(weights),
          newPerDay: Value(deck.newPerDay),
          reviewsPerDay: Value(deck.reviewsPerDay),
          maxIntervalDays: Value(deck.maxIntervalDays),
          learningStepsMinutes: Value(jsonEncode(deck.learningMinutes)),
          relearningStepsMinutes: Value(jsonEncode(deck.relearningMinutes)),
        ),
      );
    }
    await (db.update(db.decks)..where((row) => row.id.equals(existing.id))).write(
      DecksCompanion(
        ankiId: Value(deck.id),
        desiredRetention: Value(deck.desiredRetention),
        fsrsWeights: Value(weights),
        newPerDay: Value(deck.newPerDay),
        reviewsPerDay: Value(deck.reviewsPerDay),
        maxIntervalDays: Value(deck.maxIntervalDays),
        learningStepsMinutes: Value(jsonEncode(deck.learningMinutes)),
        relearningStepsMinutes: Value(jsonEncode(deck.relearningMinutes)),
      ),
    );
    return existing.id;
  }

  Future<int> _upsertNoteType(AnkiNoteTypeData type) async {
    final existing = await (db.select(db.noteTypes)
          ..where((row) => row.ankiId.equals(type.id)))
        .getSingleOrNull();
    final companion = NoteTypesCompanion(
      ankiId: Value(type.id),
      name: Value(type.name),
      css: Value(type.css),
      fieldsJson: Value(jsonEncode(type.fields)),
      templatesJson: Value(
        jsonEncode([
          for (final template in type.templates)
            {
              'name': template.name,
              'ord': template.ord,
              'qfmt': template.questionFormat,
              'afmt': template.answerFormat,
            },
        ]),
      ),
    );
    if (existing == null) {
      return db.into(db.noteTypes).insert(
        NoteTypesCompanion.insert(
          ankiId: type.id,
          name: type.name,
          css: Value(type.css),
          fieldsJson: jsonEncode(type.fields),
          templatesJson: jsonEncode([
            for (final template in type.templates)
              {
                'name': template.name,
                'ord': template.ord,
                'qfmt': template.questionFormat,
                'afmt': template.answerFormat,
              },
          ]),
        ),
      );
    }
    await (db.update(db.noteTypes)..where((row) => row.id.equals(existing.id)))
        .write(companion);
    return existing.id;
  }

  Future<int> _upsertNote(AnkiNoteData note, int noteTypeId) async {
    final existing = await (db.select(db.notes)
          ..where((row) => row.guid.equals(note.guid)))
        .getSingleOrNull();
    if (existing == null) {
      return db.into(db.notes).insert(
        NotesCompanion.insert(
          guid: note.guid,
          noteTypeId: noteTypeId,
          fieldsJson: jsonEncode(note.fields),
          tags: Value(note.tags),
        ),
      );
    }
    await (db.update(db.notes)..where((row) => row.id.equals(existing.id))).write(
      NotesCompanion(
        noteTypeId: Value(noteTypeId),
        fieldsJson: Value(jsonEncode(note.fields)),
        tags: Value(note.tags),
      ),
    );
    return existing.id;
  }

  Future<void> _upsertCard({
    required int noteId,
    required int deckId,
    required int ord,
    required MappedSchedule schedule,
  }) async {
    final existing =
        await (db.select(db.cards)..where(
              (row) => row.noteId.equals(noteId) & row.templateOrd.equals(ord),
            ))
            .getSingleOrNull();
    final scheduleCompanion = CardsCompanion(
      deckId: Value(deckId),
      phase: Value(schedule.phase),
      stability: Value(schedule.stability),
      difficulty: Value(schedule.difficulty),
      dueMillis: Value(schedule.due.toUtc().millisecondsSinceEpoch),
      lastReviewMillis: Value(schedule.lastReview?.toUtc().millisecondsSinceEpoch),
      step: Value(schedule.step),
      reps: Value(schedule.reps),
      lapses: Value(schedule.lapses),
      newPosition: Value(schedule.newPosition),
      suspended: Value(schedule.suspended),
      buriedUntilMillis: Value(schedule.buriedUntil?.toUtc().millisecondsSinceEpoch),
    );
    if (existing == null) {
      await db.into(db.cards).insert(
        CardsCompanion.insert(
          noteId: noteId,
          deckId: deckId,
          templateOrd: ord,
          phase: schedule.phase,
          dueMillis: schedule.due.toUtc().millisecondsSinceEpoch,
          stability: Value(schedule.stability),
          difficulty: Value(schedule.difficulty),
          lastReviewMillis: Value(
            schedule.lastReview?.toUtc().millisecondsSinceEpoch,
          ),
          step: Value(schedule.step),
          reps: Value(schedule.reps),
          lapses: Value(schedule.lapses),
          newPosition: Value(schedule.newPosition),
          suspended: Value(schedule.suspended),
          buriedUntilMillis: Value(
            schedule.buriedUntil?.toUtc().millisecondsSinceEpoch,
          ),
        ),
      );
      return;
    }
    final kept = existing.scheduleLocked
        ? CardsCompanion(
            deckId: Value(deckId),
            suspended: Value(schedule.suspended),
            buriedUntilMillis: Value(
              schedule.buriedUntil?.toUtc().millisecondsSinceEpoch,
            ),
          )
        : scheduleCompanion;
    await (db.update(db.cards)..where((row) => row.id.equals(existing.id))).write(
      kept,
    );
  }

  Future<void> _dropMissingCards(int noteId, Set<int> keptOrds) async {
    final existing = await (db.select(db.cards)
          ..where((row) => row.noteId.equals(noteId)))
        .get();
    for (final card in existing) {
      if (keptOrds.contains(card.templateOrd) || card.scheduleLocked) continue;
      await (db.delete(db.reviewLogs)
            ..where((row) => row.cardId.equals(card.id)))
          .go();
      await (db.delete(db.cards)..where((row) => row.id.equals(card.id))).go();
    }
  }

  Future<void> _dropEmptyDecks() async {
    final decks = await db.select(db.decks).get();
    final cards = await db.select(db.cards).get();
    final used = cards.map((card) => card.deckId).toSet();
    final names = decks.map((deck) => deck.name).toList();
    for (final deck in decks) {
      if (used.contains(deck.id)) continue;
      final isParent = names.any((name) => name.startsWith('${deck.name}::'));
      if (isParent) continue;
      await (db.delete(db.decks)..where((row) => row.id.equals(deck.id))).go();
    }
  }
}

ArchiveFile? _entry(Archive archive, String name) {
  ArchiveFile? found;
  for (final file in archive) {
    if (!file.isFile) continue;
    if (p.basename(file.name) != name) continue;
    if (found == null || file.name.length < found.name.length) found = file;
  }
  return found;
}

bool _isSqlite(Uint8List bytes) {
  const header = 'SQLite format 3';
  if (bytes.length < header.length) return false;
  return utf8.decode(bytes.sublist(0, header.length), allowMalformed: true) ==
      header;
}

String? _safeName(String raw) {
  final base = p.basename(raw.replaceAll('\\', '/')).trim();
  if (base.isEmpty || base == '.' || base == '..') return null;
  return base;
}
