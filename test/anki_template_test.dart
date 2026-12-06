import 'package:flashcards/data/import/anki_template.dart';
import 'package:flashcards/ui/card_surface.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  RenderedCard render({
    String question = '{{Front}}',
    String answer = '{{FrontSide}}<hr>{{Back}}',
    List<String> names = const ['Front', 'Back'],
    List<String> values = const ['Question', 'Réponse'],
    int ord = 0,
    String css = '.card { font-weight: bold; }',
  }) {
    return renderAnkiCard(
      questionTemplate: question,
      answerTemplate: answer,
      css: css,
      fieldNames: names,
      fieldValues: values,
      cardOrd: ord,
      deckName: 'Langues::Français',
      noteTypeName: 'Basic',
      templateName: 'Carte 1',
      tags: 'verbe',
    );
  }

  test('les champs et le recto réapparaissent au dos', () {
    final card = render();
    expect(card.question.plain, 'Question');
    expect(card.answer.html, contains('Question'));
    expect(card.answer.html, contains('Réponse'));
    expect(card.answer.plain, contains('Question'));
  });

  test('les sections conditionnelles suivent le contenu du champ', () {
    final present = render(
      question: '{{#Front}}oui{{/Front}}{{^Front}}non{{/Front}}',
    );
    final missing = render(
      question: '{{#Front}}oui{{/Front}}{{^Front}}non{{/Front}}',
      values: const ['', 'Réponse'],
    );
    expect(present.question.plain, 'oui');
    expect(missing.question.plain, 'non');
  });

  test('le texte à trous masque puis révèle le trou courant', () {
    final card = render(
      question: '{{cloze:Text}}',
      answer: '{{cloze:Text}}',
      names: const ['Text'],
      values: const ['{{c1::Paris::ville}} est en {{c2::France}}'],
    );
    expect(card.question.html, contains('[ville]'));
    expect(card.question.html, contains('France'));
    expect(card.question.html, isNot(contains('>Paris<')));
    expect(card.answer.html, contains('<span class="cloze">Paris</span>'));
  });

  test('le son est extrait et les scripts sont retirés', () {
    final card = render(
      values: const [
        'Bonjour [sound:hi.mp3]',
        '<script>alert(1)</script><img src="pic.png" onerror="alert(1)" href="javascript:alert(1)">',
      ],
    );
    expect(card.question.sounds, ['hi.mp3']);
    expect(card.question.html, isNot(contains('[sound:')));
    expect(card.answer.html, isNot(contains('<script')));
    expect(card.answer.html, isNot(contains('onerror')));
    expect(card.answer.html, isNot(contains('javascript:')));
    expect(card.answer.html, contains('src="pic.png"'));
  });

  test('text, hint et type affichent le champ sans saisie notée', () {
    final card = render(
      question: '{{text:Front}} {{hint:Back}} {{type:Back}}',
      values: const ['<b>Gras</b>', 'Indice secret'],
    );
    expect(card.question.plain, contains('Gras'));
    expect(card.question.html, isNot(contains('<b>')));
    expect(card.question.html, contains('<details class="hint">'));
    expect(card.question.html, contains('Indice secret'));
  });

  test('le css externe et les urls réseau sont neutralisés', () {
    final card = render(
      css: '@import url(https://example.com/a.css); .card { color: red; }',
    );
    expect(card.css, isNot(contains('@import')));
    expect(card.css, contains('color: red'));
    expect(
      rewriteLocalUrls('<img src="pic.png">'),
      '<img src="media/pic.png">',
    );
    expect(
      rewriteLocalUrls('<img src="https://example.com/a.png">'),
      '<img src="">',
    );
  });

  test('une image ou un son seuls comptent comme un champ rempli', () {
    final card = render(
      question: '{{#Front}}{{Front}}{{/Front}}',
      answer: '{{#Back}}{{Back}}{{/Back}}',
      values: const ['<img src="q.png">', '<img src="a.png">'],
    );
    expect(card.question.html, contains('q.png'));
    expect(card.answer.html, contains('a.png'));

    final sound = render(
      question: '{{#Front}}{{Front}}{{/Front}}{{^Front}}vide{{/Front}}',
      values: const ['[sound:hi.mp3]', ''],
    );
    expect(sound.question.sounds, ['hi.mp3']);
    expect(sound.question.plain, isNot(contains('vide')));

    final video = render(
      question: '{{#Front}}{{Front}}{{/Front}}',
      values: const ['<video src="clip.mp4"></video>', ''],
    );
    expect(video.question.html, contains('clip.mp4'));
  });

  test(
    'le document de carte reste clair et chaque affichage a sa propre url',
    () {
      final document = cardDocument(
        css: '.card { color: red; }',
        body: '<img src="media/a.png">',
      );
      expect(document, contains('color-scheme: only light'));
      expect(document, isNot(contains('#121212')));
      expect(
        document.indexOf('color-scheme: only light'),
        lessThan(document.indexOf('color: red')),
      );
      expect(document, contains('id="user-css"'));
      expect(document, contains('id="qa"'));
      expect(cardHtmlFileName(1), 'card-1.html');
      expect(cardHtmlFileName(1), isNot(cardHtmlFileName(2)));
      final script = cardSwapScript(
        css: '.card { color: red; }',
        body: '<b>Bonjour</b><script>alert(1)</script>',
      );
      expect(script, contains('user-css'));
      expect(script, contains('innerHTML'));
      expect(script, contains('<b>Bonjour</b>'));
      expect(script, contains('alert(1)'));
      expect(script, isNot(contains('location.reload')));
    },
  );
}
