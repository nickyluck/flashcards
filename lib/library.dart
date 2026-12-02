import 'dart:io';

import 'package:drift/native.dart';
import 'package:flashcards/data/db/database.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class Library {
  Library({required this.db, required this.mediaDir, required this.webDir});

  final AppDatabase db;
  final Directory mediaDir;
  final Directory webDir;

  static Future<Library> open() async {
    final support = await getApplicationSupportDirectory();
    final web = Directory(p.join(support.path, 'web'));
    final media = Directory(p.join(web.path, 'media'));
    await media.create(recursive: true);
    final db = AppDatabase(
      NativeDatabase(File(p.join(support.path, 'flashcards.sqlite'))),
    );
    return Library(db: db, mediaDir: media, webDir: web);
  }
}
