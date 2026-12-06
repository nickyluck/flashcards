import 'package:drift/drift.dart';
import 'package:drift/native.dart';

part 'database.g.dart';

@DataClassName('DeckRow')
class Decks extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get ankiId => integer()();

  TextColumn get name => text().unique()();

  RealColumn get desiredRetention => real().withDefault(const Constant(0.9))();

  TextColumn get fsrsWeights => text().nullable()();

  IntColumn get newPerDay => integer().withDefault(const Constant(20))();

  IntColumn get reviewsPerDay => integer().withDefault(const Constant(200))();

  IntColumn get maxIntervalDays =>
      integer().withDefault(const Constant(36500))();

  TextColumn get learningStepsMinutes =>
      text().withDefault(const Constant('[1.0,10.0]'))();

  TextColumn get relearningStepsMinutes =>
      text().withDefault(const Constant('[10.0]'))();

  BoolColumn get enabled => boolean().withDefault(const Constant(true))();

  BoolColumn get randomOrder => boolean().withDefault(const Constant(false))();
}

@DataClassName('NoteTypeRow')
class NoteTypes extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get ankiId => integer().unique()();

  TextColumn get name => text()();

  TextColumn get css => text().withDefault(const Constant(''))();

  TextColumn get fieldsJson => text()();

  TextColumn get templatesJson => text()();
}

@DataClassName('NoteRow')
class Notes extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get guid => text().unique()();

  IntColumn get noteTypeId => integer()();

  TextColumn get fieldsJson => text()();

  TextColumn get tags => text().withDefault(const Constant(''))();
}

@TableIndex(name: 'cards_deck_due', columns: {#deckId, #dueMillis})
@DataClassName('CardRow')
class Cards extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get noteId => integer()();

  IntColumn get deckId => integer()();

  IntColumn get templateOrd => integer()();

  TextColumn get phase => text()();

  RealColumn get stability => real().nullable()();

  RealColumn get difficulty => real().nullable()();

  IntColumn get dueMillis => integer()();

  IntColumn get lastReviewMillis => integer().nullable()();

  IntColumn get step => integer().withDefault(const Constant(0))();

  IntColumn get reps => integer().withDefault(const Constant(0))();

  IntColumn get lapses => integer().withDefault(const Constant(0))();

  IntColumn get newPosition => integer().withDefault(const Constant(0))();

  BoolColumn get suspended => boolean().withDefault(const Constant(false))();

  IntColumn get buriedUntilMillis => integer().nullable()();

  BoolColumn get scheduleLocked =>
      boolean().withDefault(const Constant(false))();

  @override
  List<Set<Column>> get uniqueKeys => [
    {noteId, templateOrd},
  ];
}

@TableIndex(
  name: 'review_logs_reviewed_deck',
  columns: {#reviewedAtMillis, #deckId},
)
@DataClassName('ReviewLogRow')
class ReviewLogs extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get cardId => integer()();

  IntColumn get deckId => integer()();

  IntColumn get rating => integer()();

  IntColumn get reviewedAtMillis => integer()();

  BoolColumn get introducedNew => boolean()();

  BoolColumn get countedReview => boolean()();

  TextColumn get previousPhase => text()();

  RealColumn get previousStability => real().nullable()();

  RealColumn get previousDifficulty => real().nullable()();

  IntColumn get previousDueMillis => integer()();

  IntColumn get previousLastReviewMillis => integer().nullable()();

  IntColumn get previousStep => integer()();

  IntColumn get previousReps => integer()();

  IntColumn get previousLapses => integer()();

  IntColumn get previousNewPosition => integer()();

  BoolColumn get previousSuspended => boolean()();

  IntColumn get previousBuriedUntilMillis => integer().nullable()();
}

@DriftDatabase(tables: [Decks, NoteTypes, Notes, Cards, ReviewLogs])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  AppDatabase.memory() : super(NativeDatabase.memory());

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.addColumn(decks, decks.enabled);
      }
      if (from < 3) {
        await migrator.addColumn(decks, decks.randomOrder);
        await customStatement(
          'CREATE INDEX IF NOT EXISTS cards_deck_due ON cards (deck_id, due_millis)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS review_logs_reviewed_deck ON review_logs (reviewed_at_millis, deck_id)',
        );
      }
    },
  );
}
