import 'package:flashcards/data/db/database.dart';
import 'package:flashcards/review/study_service.dart';
import 'package:flashcards/ui/due_label.dart';
import 'package:flashcards/ui/home_page.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DeckSummary summary(int id, String name) {
    return DeckSummary(
      deck: DeckRow(
        id: id,
        ankiId: id,
        name: name,
        desiredRetention: 0.9,
        newPerDay: 20,
        reviewsPerDay: 200,
        maxIntervalDays: 36500,
        learningStepsMinutes: '[1.0,10.0]',
        relearningStepsMinutes: '[10.0]',
        enabled: true,
        randomOrder: false,
      ),
      news: 0,
      learning: 0,
      reviews: 0,
      dueNews: 0,
      dueReviews: 0,
    );
  }

  test('les paquets sont repliés tant qu\'un ancêtre n\'est pas déplié', () {
    final decks = [
      summary(1, 'Langues'),
      summary(2, 'Langues::Vocabulaire'),
      summary(3, 'Langues::Vocabulaire::Verbes'),
      summary(4, 'Sciences'),
    ];
    expect(visibleDecks(decks, {}), [decks[0], decks[3]]);
    expect(deckHasChildren(decks, 'Langues'), isTrue);
    expect(deckHasChildren(decks, 'Sciences'), isFalse);

    final parentOpen = visibleDecks(decks, {1});
    expect(parentOpen.map((item) => item.deck.name), [
      'Langues',
      'Langues::Vocabulaire',
      'Sciences',
    ]);

    final bothOpen = visibleDecks(decks, {1, 2});
    expect(bothOpen, hasLength(4));
  });

  test('le libellé des dues additionne nouvelles et révisions', () {
    expect(
      dueTodayLabel(news: 4, reviews: 8),
      '12 dues aujourd\'hui · 4 nouvelles · 8 révisions',
    );
    expect(
      dueTodayLabel(news: 1, reviews: 0),
      '1 due aujourd\'hui · 1 nouvelle · 0 révisions',
    );
  });

  test('le libellé de session distingue la limite du jour du reste', () {
    expect(
      studySessionLabel(news: 2, reviews: 1, learning: 0),
      '3 cartes à étudier · 2 nouvelles · 1 révision',
    );
    expect(
      waitingLabel(news: 4, reviews: 0),
      'Hors limite du jour : 4 nouvelles · 0 révisions',
    );
  });
}
