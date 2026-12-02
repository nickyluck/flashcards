import 'dart:io';

import 'package:flashcards/app.dart';
import 'package:flashcards/data/db/database.dart';
import 'package:flashcards/data/import/apkg_importer.dart';
import 'package:flashcards/library.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/apkg_fixture.dart';

void main() {
  testWidgets('importer un paquet puis réviser une carte', (tester) async {
    late Directory root;
    late AppDatabase db;
    late Directory web;
    late Directory media;
    await tester.runAsync(() async {
      root = await Directory.systemTemp.createTemp('flashcards-widget');
      db = AppDatabase.memory();
      web = Directory('${root.path}/web')..createSync();
      media = Directory('${web.path}/media')..createSync();
      final file = File('${root.path}/simple.apkg');
      await file.writeAsBytes(buildSimpleApkg());
      await ApkgImporter(db: db, mediaDir: media).importFile(
        file,
        now: DateTime.now(),
      );
    });
    addTearDown(() async {
      await db.close();
      if (root.existsSync()) root.deleteSync(recursive: true);
    });

    await tester.pumpWidget(
      FlashcardsApp(library: Library(db: db, mediaDir: media, webDir: web)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Démo'), findsOneWidget);
    expect(find.textContaining('1 nouvelles'), findsOneWidget);
    await tester.tap(find.text('Démo'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Bonjour'), findsOneWidget);
    expect(find.textContaining('Hello'), findsNothing);
    await tester.tap(find.text('Afficher la réponse'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.textContaining('Hello'), findsOneWidget);
    await tester.tap(find.text('Bien'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Session terminée'), findsOneWidget);

    await tester.tap(find.text('Revenir aux paquets'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byIcon(Icons.bar_chart));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Révisions aujourd\'hui'), findsOneWidget);
    expect(find.text('1'), findsWidgets);
  });
}
