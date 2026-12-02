import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:sqlite3/sqlite3.dart';

Uint8List buildSampleApkg({bool compressed = false}) {
  final database = _collection(
    decks: {
      '1': {
        'id': 1,
        'name': 'Démo',
        'conf': 1,
        'dyn': 0,
      },
    },
    models: {
      '100': _basicModel(),
      '200': _clozeModel(),
    },
    dconf: {
      '1': _config(),
    },
    notes: [
      _note(1, 'basic-guid', 100, ['Bonjour', '<script>alert(1)</script><b>Hello</b> [sound:hi.mp3]<img src="pic.png"> \\(a^2\\)']),
      _note(2, 'cloze-guid', 200, ['{{c1::Paris}} est la capitale', 'France']),
      _note(3, 'fsrs-guid', 100, ['Stable', 'Oui']),
      _note(4, 'revlog-guid', 100, ['Historique', 'Oui']),
      _note(5, 'suspended-guid', 100, ['Suspendue', 'Oui']),
      _note(6, 'buried-guid', 100, ['Enterrée', 'Oui']),
    ],
    cards: [
      _card(id: 10, noteId: 1, due: 1),
      _card(id: 20, noteId: 2, due: 2),
      _card(
        id: 30,
        noteId: 3,
        type: 2,
        queue: 2,
        due: 5,
        ivl: 5,
        reps: 3,
        data: '{"s":12.5,"d":4.2,"lrt":1700001000}',
      ),
      _card(id: 40, noteId: 4, type: 2, queue: 2, due: 1, reps: 2),
      _card(
        id: 50,
        noteId: 5,
        type: 2,
        queue: -1,
        due: 3,
        data: '{"s":4,"d":6}',
      ),
      _card(
        id: 60,
        noteId: 6,
        type: 2,
        queue: -2,
        due: 2,
        data: '{"s":8,"d":3}',
      ),
    ],
    revlog: [
      [1700000001000, 40, 3, 1],
      [1700001001000, 40, 4, 1],
    ],
  );
  return _zip(database, compressed: compressed);
}

Uint8List buildSimpleApkg() {
  final database = _collection(
    decks: {
      '1': {'id': 1, 'name': 'Démo', 'conf': 1, 'dyn': 0},
    },
    models: {
      '100': _basicModel(),
    },
    dconf: {
      '1': _config(weights: const []),
    },
    notes: [
      _note(1, 'bonjour-guid', 100, ['Bonjour', 'Hello']),
    ],
    cards: [
      _card(id: 10, noteId: 1, due: 1),
    ],
    revlog: const [],
  );
  return _zip(database, compressed: false);
}

Map<String, Object?> _basicModel() => {
  'id': 100,
  'name': 'Basic',
  'css': '.card { color: red; } @import url(https://example.com/x.css);',
  'flds': [
    {'name': 'Front', 'ord': 0},
    {'name': 'Back', 'ord': 1},
  ],
  'tmpls': [
    {
      'name': 'Card 1',
      'ord': 0,
      'qfmt': '{{#Front}}{{Front}}{{/Front}}{{^Front}}Vide{{/Front}}',
      'afmt': '{{FrontSide}}<hr id=answer>{{Back}}',
    },
  ],
};

Map<String, Object?> _clozeModel() => {
  'id': 200,
  'name': 'Cloze',
  'css': '.cloze { color: blue; }',
  'flds': [
    {'name': 'Text', 'ord': 0},
    {'name': 'Extra', 'ord': 1},
  ],
  'tmpls': [
    {
      'name': 'Cloze',
      'ord': 0,
      'qfmt': '{{cloze:Text}}',
      'afmt': '{{cloze:Text}}<br>{{Extra}}',
    },
  ],
};

Map<String, Object?> _config({List<double>? weights}) => {
  'id': 1,
  'name': 'Default',
  'new': {
    'perDay': 20,
    'delays': [1, 10],
  },
  'rev': {'perDay': 200, 'maxIvl': 36500},
  'lapse': {
    'delays': [10],
  },
  'desiredRetention': 0.9,
  'fsrsWeights': weights ?? List<double>.filled(21, 0.2),
};

Map<String, Object?> _note(int id, String guid, int modelId, List<String> fields) => {
  'id': id,
  'guid': guid,
  'mid': modelId,
  'tags': ' exemple ',
  'flds': fields.join('\u001f'),
};

Map<String, Object?> _card({
  required int id,
  required int noteId,
  int type = 0,
  int queue = 0,
  int due = 0,
  int ivl = 0,
  int reps = 0,
  int lapses = 0,
  int left = 0,
  String data = '',
}) => {
  'id': id,
  'nid': noteId,
  'did': 1,
  'ord': 0,
  'type': type,
  'queue': queue,
  'due': due,
  'ivl': ivl,
  'reps': reps,
  'lapses': lapses,
  'left': left,
  'data': data,
};

Uint8List _collection({
  required Map<String, Object?> decks,
  required Map<String, Object?> models,
  required Map<String, Object?> dconf,
  required List<Map<String, Object?>> notes,
  required List<Map<String, Object?>> cards,
  required List<List<Object?>> revlog,
}) {
  final file = File(
    '${Directory.systemTemp.path}/anki-fixture-${DateTime.now().microsecondsSinceEpoch}.sqlite',
  );
  if (file.existsSync()) file.deleteSync();
  final db = sqlite3.open(file.path);
  try {
    db.execute('''
      CREATE TABLE col (
        id integer PRIMARY KEY,
        crt integer NOT NULL,
        mod integer NOT NULL,
        scm integer NOT NULL,
        ver integer NOT NULL,
        dty integer NOT NULL,
        usn integer NOT NULL,
        ls integer NOT NULL,
        conf text NOT NULL,
        models text NOT NULL,
        decks text NOT NULL,
        dconf text NOT NULL,
        tags text NOT NULL
      )
    ''');
    db.execute('''
      CREATE TABLE notes (
        id integer PRIMARY KEY,
        guid text NOT NULL,
        mid integer NOT NULL,
        mod integer NOT NULL,
        usn integer NOT NULL,
        tags text NOT NULL,
        flds text NOT NULL,
        sfld integer NOT NULL,
        csum integer NOT NULL,
        flags integer NOT NULL,
        data text NOT NULL
      )
    ''');
    db.execute('''
      CREATE TABLE cards (
        id integer PRIMARY KEY,
        nid integer NOT NULL,
        did integer NOT NULL,
        ord integer NOT NULL,
        mod integer NOT NULL,
        usn integer NOT NULL,
        type integer NOT NULL,
        queue integer NOT NULL,
        due integer NOT NULL,
        ivl integer NOT NULL,
        factor integer NOT NULL,
        reps integer NOT NULL,
        lapses integer NOT NULL,
        "left" integer NOT NULL,
        odue integer NOT NULL,
        odid integer NOT NULL,
        flags integer NOT NULL,
        data text NOT NULL
      )
    ''');
    db.execute('''
      CREATE TABLE revlog (
        id integer PRIMARY KEY,
        cid integer NOT NULL,
        usn integer NOT NULL,
        ease integer NOT NULL,
        ivl integer NOT NULL,
        lastIvl integer NOT NULL,
        factor integer NOT NULL,
        time integer NOT NULL,
        type integer NOT NULL
      )
    ''');
    db.execute(
      'INSERT INTO col VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
      [
        1,
        1700000000,
        1700000000,
        1700000000,
        11,
        0,
        0,
        0,
        '{}',
        jsonEncode(models),
        jsonEncode(decks),
        jsonEncode(dconf),
        '{}',
      ],
    );
    for (final note in notes) {
      db.execute(
        'INSERT INTO notes VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
        [
          note['id'],
          note['guid'],
          note['mid'],
          1700000000,
          -1,
          note['tags'],
          note['flds'],
          0,
          0,
          0,
          '',
        ],
      );
    }
    for (final card in cards) {
      db.execute(
        'INSERT INTO cards VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
        [
          card['id'],
          card['nid'],
          card['did'],
          card['ord'],
          1700000000,
          -1,
          card['type'],
          card['queue'],
          card['due'],
          card['ivl'],
          2500,
          card['reps'],
          card['lapses'],
          card['left'],
          0,
          0,
          0,
          card['data'],
        ],
      );
    }
    for (final entry in revlog) {
      db.execute(
        'INSERT INTO revlog VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
        [entry[0], entry[1], -1, entry[2], 1, 0, 2500, 1000, entry[3]],
      );
    }
    return file.readAsBytesSync();
  } finally {
    db.close();
    if (file.existsSync()) file.deleteSync();
  }
}

Uint8List _zip(Uint8List database, {required bool compressed}) {
  final archive = Archive();
  if (compressed) {
    archive.addFile(
      ArchiveFile.bytes('collection.anki21b', ZstdEncoder().encodeBytes(database)),
    );
    archive.addFile(
      ArchiveFile.string('collection.anki2', 'please update'),
    );
  } else {
    archive.addFile(ArchiveFile.bytes('collection.anki21', database));
  }
  archive.addFile(ArchiveFile.string('media', jsonEncode({'0': 'pic.png'})));
  archive.addFile(ArchiveFile.bytes('0', Uint8List.fromList([1, 2, 3, 4])));
  return ZipEncoder().encodeBytes(archive);
}
