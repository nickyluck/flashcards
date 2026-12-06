import 'dart:io';

import 'package:flashcards/app.dart';
import 'package:flashcards/ui/deck_options_page.dart';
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
      await ApkgImporter(
        db: db,
        mediaDir: media,
      ).importFile(file, now: DateTime.now());
    });
    addTearDown(() async {
      await db.close();
      if (root.existsSync()) root.deleteSync(recursive: true);
    });

    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      FlashcardsApp(
        library: Library(db: db, mediaDir: media, webDir: web),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Paquets · 1.1.0+4'), findsOneWidget);
    expect(find.text('Démo'), findsOneWidget);
    expect(find.textContaining('1 carte à étudier'), findsOneWidget);
    expect(find.textContaining('1 nouvelle'), findsWidgets);
    expect(find.text('Série en cours'), findsOneWidget);

    await tester.tap(find.byTooltip('Actions du paquet'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Cartes'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Aucune carte dans ce paquet.'), findsNothing);
    expect(find.textContaining('Bonjour'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ListTile, 'Démo'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Bonjour'), findsOneWidget);
    expect(find.textContaining('Hello'), findsNothing);
    await tester.tap(find.text('Afficher la réponse'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.textContaining('Hello'), findsOneWidget);
    await tester.tap(find.text('Encore'));
    await tester.pumpAndSettle();

    expect(find.text('Session terminée'), findsNothing);
    expect(find.text('Bonjour'), findsOneWidget);
    await tester.tap(find.text('Afficher la réponse'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.textContaining('Hello'), findsOneWidget);
    await tester.tap(find.text('Difficile'));
    await tester.pumpAndSettle();
    expect(find.text('Session terminée'), findsNothing);
    expect(find.text('Bonjour'), findsOneWidget);

    await tester.tap(find.text('Afficher la réponse'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.text('Bien'));
    await tester.pumpAndSettle();

    expect(find.text('Session terminée'), findsOneWidget);
    expect(find.text('3 cartes notées'), findsOneWidget);
    expect(find.textContaining('1 Encore'), findsOneWidget);
    expect(find.textContaining('1 Difficile'), findsOneWidget);
    expect(find.textContaining('1 Bien'), findsOneWidget);
    expect(find.textContaining('0 Facile'), findsOneWidget);
    expect(find.textContaining('Série lancée'), findsOneWidget);

    await tester.tap(find.text('Revenir aux paquets'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byIcon(Icons.bar_chart));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Révisions aujourd\'hui'), findsOneWidget);
    expect(find.text('1'), findsWidgets);
  });

  testWidgets('les réglages du paquet enregistrent la limite du jour', (
    tester,
  ) async {
    late Directory root;
    late AppDatabase db;
    late Directory web;
    late Directory media;
    await tester.runAsync(() async {
      root = await Directory.systemTemp.createTemp('flashcards-options');
      db = AppDatabase.memory();
      web = Directory('${root.path}/web')..createSync();
      media = Directory('${web.path}/media')..createSync();
      final file = File('${root.path}/simple.apkg');
      await file.writeAsBytes(buildSimpleApkg());
      await ApkgImporter(
        db: db,
        mediaDir: media,
      ).importFile(file, now: DateTime.now());
    });
    addTearDown(() async {
      await db.close();
      if (root.existsSync()) root.deleteSync(recursive: true);
    });

    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      FlashcardsApp(
        library: Library(db: db, mediaDir: media, webDir: web),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    await tester.tap(find.byTooltip('Actions du paquet'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Réglages'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Nouvelles cartes par jour'), findsOneWidget);
    expect(find.text('Ordre aléatoire'), findsOneWidget);
    await tester.tap(find.text('Ordre aléatoire'));
    await tester.pump();
    await tester.enterText(find.widgetWithText(TextFormField, '20'), '5');
    await tester.drag(
      find.descendant(
        of: find.byType(DeckOptionsPage),
        matching: find.byType(ListView),
      ),
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Rétention souhaitée'), findsOneWidget);
    await tester.tap(find.text('Enregistrer'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.textContaining('5 nouv./jour'), findsOneWidget);

    await tester.tap(find.byTooltip('Actions du paquet'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Réglages'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final randomOrder = tester.widget<SwitchListTile>(
      find.widgetWithText(SwitchListTile, 'Ordre aléatoire'),
    );
    expect(randomOrder.value, isTrue);
  });
}
