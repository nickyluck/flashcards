import 'dart:convert';

import 'package:sqlite3/sqlite3.dart';

class AnkiTemplateData {
  const AnkiTemplateData({
    required this.name,
    required this.ord,
    required this.questionFormat,
    required this.answerFormat,
  });

  final String name;
  final int ord;
  final String questionFormat;
  final String answerFormat;
}

class AnkiNoteTypeData {
  const AnkiNoteTypeData({
    required this.id,
    required this.name,
    required this.css,
    required this.fields,
    required this.templates,
  });

  final int id;
  final String name;
  final String css;
  final List<String> fields;
  final List<AnkiTemplateData> templates;
}

class AnkiDeckData {
  const AnkiDeckData({
    required this.id,
    required this.name,
    required this.dynamicDeck,
    required this.desiredRetention,
    required this.weights,
    required this.newPerDay,
    required this.reviewsPerDay,
    required this.maxIntervalDays,
    required this.learningMinutes,
    required this.relearningMinutes,
  });

  final int id;
  final String name;
  final bool dynamicDeck;
  final double desiredRetention;
  final List<double>? weights;
  final int newPerDay;
  final int reviewsPerDay;
  final int maxIntervalDays;
  final List<double> learningMinutes;
  final List<double> relearningMinutes;
}

class AnkiNoteData {
  const AnkiNoteData({
    required this.id,
    required this.guid,
    required this.noteTypeId,
    required this.fields,
    required this.tags,
  });

  final int id;
  final String guid;
  final int noteTypeId;
  final List<String> fields;
  final String tags;
}

class AnkiRevlogData {
  const AnkiRevlogData({
    required this.idMillis,
    required this.cardId,
    required this.ease,
    required this.type,
  });

  final int idMillis;
  final int cardId;
  final int ease;
  final int type;
}

class AnkiCardData {
  const AnkiCardData({
    required this.id,
    required this.noteId,
    required this.deckId,
    required this.ord,
    required this.type,
    required this.queue,
    required this.due,
    required this.ivl,
    required this.reps,
    required this.lapses,
    required this.left,
    required this.data,
  });

  final int id;
  final int noteId;
  final int deckId;
  final int ord;
  final int type;
  final int queue;
  final int due;
  final int ivl;
  final int reps;
  final int lapses;
  final int left;
  final String data;
}

class AnkiCollectionData {
  const AnkiCollectionData({
    required this.crtSeconds,
    required this.decks,
    required this.noteTypes,
    required this.notes,
    required this.cards,
    required this.revlog,
  });

  final int crtSeconds;
  final List<AnkiDeckData> decks;
  final List<AnkiNoteTypeData> noteTypes;
  final List<AnkiNoteData> notes;
  final List<AnkiCardData> cards;
  final List<AnkiRevlogData> revlog;
}

class AnkiCollectionReader {
  const AnkiCollectionReader();

  AnkiCollectionData read(String sqlitePath) {
    final database = sqlite3.open(sqlitePath, mode: OpenMode.readOnly);
    try {
      final tables = {
        for (final row in database.select(
          "SELECT name FROM sqlite_master WHERE type = 'table'",
        ))
          row['name'] as String,
      };
      for (final required in ['col', 'notes', 'cards']) {
        if (!tables.contains(required)) {
          throw const FormatException('missing table');
        }
      }
      final columns = _columnsOf(database);
      final col = database.select('SELECT * FROM col LIMIT 1').single;
      final crt = _asInt(col['crt']);
      final models = _asMap(col['models']);
      final decks = _asMap(col['decks']);
      final deckConfig = _asMap(col['dconf']);
      final conf = _asMap(col['conf']);
      final collectionWeights = _weightsFrom(conf);

      return AnkiCollectionData(
        crtSeconds: crt,
        decks: _decks(decks, deckConfig, collectionWeights),
        noteTypes: _noteTypes(models),
        notes: _notes(database),
        cards: _cards(database, columns, decks),
        revlog: tables.contains('revlog') ? _revlog(database) : const [],
      );
    } finally {
      database.close();
    }
  }

  Map<String, Set<String>> _columnsOf(Database database) {
    final columns = <String, Set<String>>{};
    for (final table in ['notes', 'cards', 'revlog', 'col']) {
      columns[table] = {
        for (final row in database.select('PRAGMA table_info($table)'))
          row['name'] as String,
      };
    }
    return columns;
  }

  List<AnkiDeckData> _decks(
    Map<String, dynamic> decks,
    Map<String, dynamic> deckConfig,
    List<double>? collectionWeights,
  ) {
    final parsed = <AnkiDeckData>[];
    for (final entry in decks.values) {
      if (entry is! Map) continue;
      final configId = entry['conf']?.toString();
      final config = configId == null ? null : deckConfig[configId];
      final configMap = config is Map
          ? config.cast<String, dynamic>()
          : const <String, dynamic>{};
      final learning = configMap['new'] is Map
          ? (configMap['new'] as Map).cast<String, dynamic>()
          : const <String, dynamic>{};
      final reviews = configMap['rev'] is Map
          ? (configMap['rev'] as Map).cast<String, dynamic>()
          : const <String, dynamic>{};
      final lapses = configMap['lapse'] is Map
          ? (configMap['lapse'] as Map).cast<String, dynamic>()
          : const <String, dynamic>{};
      final weights =
          _weightsFrom(configMap) ??
          _weightsFrom(learning) ??
          collectionWeights;
      parsed.add(
        AnkiDeckData(
          id: _asInt(entry['id']),
          name: (entry['name'] as String?)?.trim().isNotEmpty == true
              ? (entry['name'] as String).trim()
              : 'Paquet',
          dynamicDeck: _asInt(entry['dyn']) == 1,
          desiredRetention: _retention(configMap),
          weights: weights,
          newPerDay: _positive(_asInt(learning['perDay'], 20), 20),
          reviewsPerDay: _positive(_asInt(reviews['perDay'], 200), 200),
          maxIntervalDays: _positive(_asInt(reviews['maxIvl'], 36500), 36500),
          learningMinutes: _delays(learning['delays'], const [1, 10]),
          relearningMinutes: _delays(lapses['delays'], const [10]),
        ),
      );
    }
    return parsed;
  }

  List<AnkiNoteTypeData> _noteTypes(Map<String, dynamic> models) {
    final types = <AnkiNoteTypeData>[];
    for (final entry in models.values) {
      if (entry is! Map) continue;
      final map = entry.cast<String, dynamic>();
      final fields = <({int ord, String name})>[];
      final rawFields = map['flds'];
      if (rawFields is List) {
        for (final field in rawFields) {
          if (field is! Map) continue;
          final name = field['name'];
          if (name is! String || name.isEmpty) continue;
          fields.add((ord: _asInt(field['ord']), name: name));
        }
      }
      fields.sort((a, b) => a.ord.compareTo(b.ord));
      final templates = <AnkiTemplateData>[];
      final rawTemplates = map['tmpls'];
      if (rawTemplates is List) {
        for (final template in rawTemplates) {
          if (template is! Map) continue;
          templates.add(
            AnkiTemplateData(
              name: template['name'] as String? ?? 'Carte',
              ord: _asInt(template['ord']),
              questionFormat: template['qfmt'] as String? ?? '',
              answerFormat: template['afmt'] as String? ?? '',
            ),
          );
        }
      }
      templates.sort((a, b) => a.ord.compareTo(b.ord));
      types.add(
        AnkiNoteTypeData(
          id: _asInt(map['id']),
          name: map['name'] as String? ?? 'Type',
          css: map['css'] as String? ?? '',
          fields: [for (final field in fields) field.name],
          templates: templates,
        ),
      );
    }
    return types;
  }

  List<AnkiNoteData> _notes(Database database) {
    final rows = database.select('SELECT id, guid, mid, tags, flds FROM notes');
    return [
      for (final row in rows)
        AnkiNoteData(
          id: _asInt(row['id']),
          guid: row['guid'] as String? ?? '',
          noteTypeId: _asInt(row['mid']),
          fields: ((row['flds'] as String?) ?? '').split('\u001f'),
          tags: ((row['tags'] as String?) ?? '').trim(),
        ),
    ];
  }

  List<AnkiCardData> _cards(
    Database database,
    Map<String, Set<String>> columns,
    Map<String, dynamic> decks,
  ) {
    final cardColumns = columns['cards'] ?? const {};
    final dataColumn = cardColumns.contains('data') ? 'data' : "''";
    final leftColumn = cardColumns.contains('left') ? '"left"' : '0';
    final odidColumn = cardColumns.contains('odid') ? 'odid' : '0';
    final rows = database.select('''
      SELECT id, nid, did, ord, type, queue, due, ivl, reps, lapses,
             $leftColumn AS left_steps, $odidColumn AS original_did,
             $dataColumn AS card_data
      FROM cards
    ''');
    final dynamicIds = <int>{
      for (final entry in decks.values)
        if (entry is Map && _asInt(entry['dyn']) == 1) _asInt(entry['id']),
    };
    final cards = <AnkiCardData>[];
    for (final row in rows) {
      var deckId = _asInt(row['did']);
      if (dynamicIds.contains(deckId)) {
        final original = _asInt(row['original_did']);
        if (original == 0) continue;
        deckId = original;
      }
      cards.add(
        AnkiCardData(
          id: _asInt(row['id']),
          noteId: _asInt(row['nid']),
          deckId: deckId,
          ord: _asInt(row['ord']),
          type: _asInt(row['type']),
          queue: _asInt(row['queue']),
          due: _asInt(row['due']),
          ivl: _asInt(row['ivl']),
          reps: _asInt(row['reps']),
          lapses: _asInt(row['lapses']),
          left: _asInt(row['left_steps']),
          data: row['card_data'] as String? ?? '',
        ),
      );
    }
    return cards;
  }

  List<AnkiRevlogData> _revlog(Database database) {
    final rows = database.select('SELECT id, cid, ease, type FROM revlog');
    return [
      for (final row in rows)
        AnkiRevlogData(
          idMillis: _asInt(row['id']),
          cardId: _asInt(row['cid']),
          ease: _asInt(row['ease']),
          type: _asInt(row['type']),
        ),
    ];
  }
}

Map<String, dynamic> _asMap(Object? raw) {
  if (raw is Map) return raw.cast<String, dynamic>();
  if (raw is! String || raw.isEmpty) return {};
  try {
    final decoded = jsonDecode(raw);
    if (decoded is Map) return decoded.cast<String, dynamic>();
  } on FormatException {
    return {};
  }
  return {};
}

List<double>? _weightsFrom(Map<String, dynamic> json) {
  for (final key in ['fsrsWeights', 'fsrs_weights', 'fsrsParams6', 'weights']) {
    final weights = _weightList(json[key]);
    if (weights != null) return weights;
  }
  return null;
}

List<double>? _weightList(Object? raw) {
  if (raw is! List || raw.isEmpty) return null;
  final weights = <double>[];
  for (final item in raw) {
    if (item is! num || !item.isFinite) return null;
    weights.add(item.toDouble());
  }
  const accepted = {17, 19, 21, 34};
  if (!accepted.contains(weights.length)) return null;
  return weights;
}

double _retention(Map<String, dynamic> config) {
  final raw = config['desiredRetention'] ?? config['desired_retention'];
  if (raw is num && raw > 0 && raw < 1) return raw.toDouble();
  return 0.9;
}

List<double> _delays(Object? raw, List<double> fallback) {
  if (raw is! List || raw.isEmpty) return fallback;
  final delays = <double>[
    for (final item in raw)
      if (item is num && item > 0) item.toDouble(),
  ];
  return delays.isEmpty ? fallback : delays;
}

int _asInt(Object? value, [int fallback = 0]) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

int _positive(int value, int fallback) => value > 0 ? value : fallback;
