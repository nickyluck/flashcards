import 'dart:convert';
import 'dart:io';

import 'package:flashcards/data/db/database.dart';
import 'package:flashcards/data/import/anki_template.dart';
import 'package:flashcards/data/import/apkg_importer.dart';
import 'package:flashcards/review/study_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fsrs_dart/fsrs_dart.dart';

import 'support/apkg_fixture.dart';

void main() {
  late Directory root;
  late AppDatabase db;
  late ApkgImporter importer;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('flashcards-import');
    final media = Directory('${root.path}/media')..createSync();
    db = AppDatabase.memory();
    importer = ApkgImporter(db: db, mediaDir: media);
  });

  tearDown(() async {
    await db.close();
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

  Future<void> importBytes(List<int> bytes) async {
    final file = File('${root.path}/sample.apkg');
    await file.writeAsBytes(bytes);
    await importer.importFile(file, now: DateTime.utc(2026, 1, 1));
  }

  test('un paquet .apkg reprend les cartes, les médias et l\'état FSRS', () async {
    await importBytes(buildSampleApkg());
    final notes = await db.select(db.notes).get();
    final cards = await db.select(db.cards).get();
    final decks = await db.select(db.decks).get();
    expect(notes.map((note) => note.guid), containsAll(['basic-guid', 'cloze-guid', 'fsrs-guid']));
    expect(decks.single.name, 'Démo');
    expect(jsonDecode(decks.single.fsrsWeights!), hasLength(21));

    final stable = cards.singleWhere((card) => card.reps == 3);
    expect(stable.phase, 'review');
    expect(stable.stability, 12.5);
    expect(stable.difficulty, 4.2);

    final suspended = cards.where((card) => card.suspended);
    expect(suspended, hasLength(1));
    expect(cards.where((card) => card.buriedUntilMillis != null), hasLength(1));

    final media = File('${root.path}/media/pic.png');
    expect(media.readAsBytesSync(), [1, 2, 3, 4]);

    final basic = notes.singleWhere((note) => note.guid == 'basic-guid');
    final type = await (db.select(db.noteTypes)
          ..where((row) => row.id.equals(basic.noteTypeId)))
        .getSingle();
    final rendered = renderAnkiCard(
      questionTemplate: '{{Front}}',
      answerTemplate: '{{Back}}',
      css: type.css,
      fieldNames: const ['Front', 'Back'],
      fieldValues: (jsonDecode(basic.fieldsJson) as List).cast<String>(),
      cardOrd: 0,
      deckName: 'Démo',
      noteTypeName: type.name,
      templateName: 'Carte 1',
      tags: basic.tags,
    );
    expect(rendered.answer.html, isNot(contains('<script')));
    expect(rendered.answer.sounds, ['hi.mp3']);
    expect(rendered.css, isNot(contains('@import')));
  });

  test('un paquet compressé en zstd est lu de préférence à l\'ancienne base', () async {
    await importBytes(buildSampleApkg(compressed: true));
    final notes = await db.select(db.notes).get();
    expect(notes, isNotEmpty);
    expect(notes.map((note) => note.guid), isNot(contains('please update')));
  });

  test('un réimport conserve la planification déjà faite dans l\'application', () async {
    final bytes = buildSimpleApkg();
    await importBytes(bytes);
    final study = StudyService(db);
    final before = (await db.select(db.cards).get()).single;
    await study.answer(before, FsrsRating.good, DateTime.utc(2026, 1, 2));
    final reviewed = (await db.select(db.cards).get()).single;
    await importBytes(bytes);
    final after = (await db.select(db.cards).get()).single;
    expect(after.scheduleLocked, isTrue);
    expect(after.dueMillis, reviewed.dueMillis);
    expect(after.phase, reviewed.phase);
    expect(after.stability, reviewed.stability);

    final deck = (await db.select(db.decks).get()).single;
    await study.saveDeckOptions(
      deckId: deck.id,
      enabled: false,
      newPerDay: 3,
      reviewsPerDay: 15,
      desiredRetention: 0.85,
      maxIntervalDays: 120,
      learningMinutes: const [2, 15],
      relearningMinutes: const [20],
      randomOrder: true,
    );
    await importBytes(bytes);
    final kept = (await db.select(db.decks).get()).single;
    expect(kept.enabled, isFalse);
    expect(kept.newPerDay, 3);
    expect(kept.reviewsPerDay, 15);
    expect(kept.desiredRetention, 0.85);
    expect(kept.maxIntervalDays, 120);
    expect(kept.randomOrder, isTrue);
  });
}
