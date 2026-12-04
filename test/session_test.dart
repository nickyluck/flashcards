import 'package:flashcards/data/db/database.dart';
import 'package:flashcards/data/import/apkg_importer.dart';
import 'package:flashcards/review/study_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fsrs_dart/fsrs_dart.dart';

import 'support/apkg_fixture.dart';

import 'dart:io';

void main() {
  test('une carte nouvelle notée Bien reçoit une échéance future', () async {
    final root = await Directory.systemTemp.createTemp('flashcards-session');
    final db = AppDatabase.memory();
    addTearDown(() async {
      await db.close();
      if (root.existsSync()) root.deleteSync(recursive: true);
    });
    final file = File('${root.path}/simple.apkg');
    await file.writeAsBytes(buildSimpleApkg());
    await ApkgImporter(
      db: db,
      mediaDir: Directory('${root.path}/media')..createSync(),
    ).importFile(file, now: DateTime.utc(2026, 1, 1, 12));

    final study = StudyService(db);
    final now = DateTime.utc(2026, 1, 1, 12);
    final queue = await study.queue(
      rootDeckId: (await db.select(db.decks).get()).single.id,
      now: now,
    );
    expect(queue, hasLength(1));
    expect(queue.single.phase, 'new');

    final preview = await study.preview(queue.single, now);
    expect(preview.good.card.due.isAfter(now), isTrue);

    await study.answer(queue.single, FsrsRating.good, now);
    final updated = (await db.select(db.cards).get()).single;
    final due = DateTime.fromMillisecondsSinceEpoch(
      updated.dueMillis,
      isUtc: true,
    );
    expect(due.isAfter(now), isTrue);
    expect(updated.scheduleLocked, isTrue);

    final stats = await study.stats(now: now);
    expect(stats.reviewsToday, 1);
    expect(stats.good, 1);
    expect(stats.days, hasLength(30));
    expect(stats.days.last.good, 1);
    expect(stats.days.last.introduced, 1);

    expect(await study.undo(), isTrue);
    final restored = (await db.select(db.cards).get()).single;
    expect(restored.phase, 'new');
    expect(restored.scheduleLocked, isFalse);
    expect(await db.select(db.reviewLogs).get(), isEmpty);
  });
}
