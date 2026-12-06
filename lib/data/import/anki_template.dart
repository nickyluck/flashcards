/// Renders an Anki card template to HTML without executing card scripts.
class RenderedSide {
  const RenderedSide({required this.html, required this.sounds});

  final String html;
  final List<String> sounds;

  String get plain => plainTextFromHtml(html);
}

class RenderedCard {
  const RenderedCard({
    required this.question,
    required this.answer,
    required this.css,
  });

  final RenderedSide question;
  final RenderedSide answer;
  final String css;
}

const frontSidePlaceholder = '\u0000FRONTSIDE\u0000';

final _clozePattern = RegExp(
  r'\{\{c(\d+)::(.*?)(?:::(.*?))?\}\}',
  dotAll: true,
);
final _soundPattern = RegExp(r'\[sound:([^\]]+)\]');
final _fieldPattern = RegExp(r'\{\{([^{}]+)\}\}');
final _tagPattern = RegExp(r'<[^>]*>');

RenderedCard renderAnkiCard({
  required String questionTemplate,
  required String answerTemplate,
  required String css,
  required List<String> fieldNames,
  required List<String> fieldValues,
  required int cardOrd,
  required String deckName,
  required String noteTypeName,
  required String templateName,
  required String tags,
}) {
  final values = <String, String>{
    for (var i = 0; i < fieldNames.length && i < fieldValues.length; i++)
      fieldNames[i]: fieldValues[i],
    'Tags': tags,
    'Type': noteTypeName,
    'Deck': deckName,
    'Card': templateName,
    'Subdeck': deckName.split('::').last,
  };
  for (final value in fieldValues) {
    for (final match in _clozePattern.allMatches(value)) {
      values.putIfAbsent('c${match.group(1)}', () => '1');
    }
  }

  final question = _renderSide(
    questionTemplate,
    values: values,
    cardOrd: cardOrd,
    reveal: false,
  );
  final answer = _renderSide(
    answerTemplate.replaceAll('{{FrontSide}}', frontSidePlaceholder),
    values: values,
    cardOrd: cardOrd,
    reveal: true,
  );
  final answerHtml = answer.html.replaceAll(
    frontSidePlaceholder,
    question.html,
  );

  return RenderedCard(
    question: question,
    answer: RenderedSide(html: answerHtml, sounds: answer.sounds),
    css: sanitizeCss(css),
  );
}

RenderedSide _renderSide(
  String template, {
  required Map<String, String> values,
  required int cardOrd,
  required bool reveal,
}) {
  final sections = _renderSections(template, (name) => _nonEmpty(values, name));
  final filled = sections.replaceAllMapped(_fieldPattern, (match) {
    final tag = match.group(1)!.trim();
    if (tag == 'FrontSide') return frontSidePlaceholder;
    return _renderTag(tag, values, cardOrd: cardOrd, reveal: reveal);
  });
  final sounds = <String>[];
  final withoutSounds = filled.replaceAllMapped(_soundPattern, (match) {
    sounds.add(match.group(1)!.trim());
    return '';
  });
  return RenderedSide(html: sanitizeHtml(withoutSounds), sounds: sounds);
}

final _mediaFieldPattern = RegExp(
  r'''<(img|svg|video)\b|\[sound:''',
  caseSensitive: false,
);

bool _nonEmpty(Map<String, String> values, String name) {
  final value = values[name];
  if (value == null) return false;
  if (_mediaFieldPattern.hasMatch(value)) return true;
  final stripped = stripTags(value)
      .replaceAll('&nbsp;', ' ')
      .replaceAll('\u00a0', ' ')
      .trim();
  return stripped.isNotEmpty;
}

String _renderTag(
  String tag,
  Map<String, String> values, {
  required int cardOrd,
  required bool reveal,
}) {
  if (tag.startsWith('type:cloze:')) {
    return _renderCloze(
      _field(values, tag.substring('type:cloze:'.length)),
      cardOrd: cardOrd,
      reveal: reveal,
    );
  }
  if (tag.startsWith('cloze:')) {
    return _renderCloze(
      _field(values, tag.substring('cloze:'.length)),
      cardOrd: cardOrd,
      reveal: reveal,
    );
  }
  if (tag.startsWith('type:')) {
    return _htmlBreaks(_field(values, tag.substring('type:'.length)));
  }
  if (tag.startsWith('hint:')) {
    final content = _htmlBreaks(_field(values, tag.substring('hint:'.length)));
    if (stripTags(content).trim().isEmpty) return '';
    return '<details class="hint"><summary>Indice</summary>$content</details>';
  }
  if (tag.startsWith('text:')) {
    return escapeHtml(stripTags(_field(values, tag.substring('text:'.length))));
  }
  return _htmlBreaks(_field(values, tag));
}

String _field(Map<String, String> values, String name) =>
    values[name.trim()] ?? '';

String _renderCloze(
  String field, {
  required int cardOrd,
  required bool reveal,
}) {
  final current = cardOrd + 1;
  return _htmlBreaks(field).replaceAllMapped(_clozePattern, (match) {
    final number = int.tryParse(match.group(1)!) ?? 0;
    final text = match.group(2) ?? '';
    final hint = match.group(3);
    if (number != current) return text;
    if (!reveal) {
      final shown = (hint == null || hint.isEmpty) ? '...' : hint;
      return '<span class="cloze">[$shown]</span>';
    }
    return '<span class="cloze">$text</span>';
  });
}

String _htmlBreaks(String value) => value.replaceAll('\n', '<br>');

class _Frame {
  _Frame(this.name, this.kept);

  final String name;
  final bool kept;
  final buf = StringBuffer();
}

String _renderSections(String source, bool Function(String name) nonEmpty) {
  final root = _Frame('', true);
  final stack = <_Frame>[root];
  var index = 0;
  while (index < source.length) {
    final open = source.indexOf('{{', index);
    if (open < 0) {
      stack.last.buf.write(source.substring(index));
      break;
    }
    stack.last.buf.write(source.substring(index, open));
    final close = source.indexOf('}}', open + 2);
    if (close < 0) {
      stack.last.buf.write(source.substring(open));
      break;
    }
    final tag = source.substring(open + 2, close).trim();
    index = close + 2;
    if (tag.startsWith('#') || tag.startsWith('^')) {
      final name = tag.substring(1).trim();
      final present = nonEmpty(name);
      final include = tag.startsWith('^') ? !present : present;
      stack.add(_Frame(name, stack.last.kept && include));
    } else if (tag.startsWith('/')) {
      final name = tag.substring(1).trim();
      if (stack.length > 1 && stack.last.name == name) {
        final frame = stack.removeLast();
        if (frame.kept) stack.last.buf.write(frame.buf);
      }
    } else {
      stack.last.buf.write('{{$tag}}');
    }
  }
  while (stack.length > 1) {
    final frame = stack.removeLast();
    if (frame.kept) stack.last.buf.write(frame.buf);
  }
  return root.buf.toString();
}

String stripTags(String html) => html.replaceAll(_tagPattern, '');

String escapeHtml(String value) => value
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');

String plainTextFromHtml(String html) =>
    stripTags(html)
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

String sanitizeHtml(String html) {
  var output = html.replaceAll(
    RegExp(r'<script\b[^>]*>.*?</script>', caseSensitive: false, dotAll: true),
    '',
  );
  output = output.replaceAll(
    RegExp(r'<script\b[^>]*/?>', caseSensitive: false),
    '',
  );
  output = output.replaceAll(
    RegExp(
      r'<(iframe|object|embed|link)\b[^>]*>.*?</\1>',
      caseSensitive: false,
      dotAll: true,
    ),
    '',
  );
  output = output.replaceAll(
    RegExp(r'<(iframe|object|embed|link)\b[^>]*/?>', caseSensitive: false),
    '',
  );
  output = output.replaceAll(
    RegExp(
      r'''\s+on\w+\s*=\s*("[^"]*"|'[^']*'|[^\s>]+)''',
      caseSensitive: false,
    ),
    '',
  );
  output = output.replaceAll(
    RegExp(r'javascript\s*:', caseSensitive: false),
    '',
  );
  return output;
}

String sanitizeCss(String css) {
  var output = css.replaceAll(RegExp(r'</style', caseSensitive: false), '');
  output = output.replaceAll(RegExp(r'<script', caseSensitive: false), '');
  output = output.replaceAll(
    RegExp(r'@import[^;]*;', caseSensitive: false),
    '',
  );
  output = output.replaceAll(
    RegExp(r'expression\s*\(', caseSensitive: false),
    '',
  );
  output = output.replaceAll(
    RegExp(r'javascript\s*:', caseSensitive: false),
    '',
  );
  output = output.replaceAll(
    RegExp(r'''url\(\s*(['"]?)https?:[^)'"]+\1\s*\)''', caseSensitive: false),
    'none',
  );
  return output;
}

/// Rewrites local image and stylesheet URLs onto the media folder and drops
/// network URLs so the card document stays on disk.
String rewriteLocalUrls(String input) {
  final attributes = RegExp(
    r'''\b(src|href)\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s>]+))''',
    caseSensitive: false,
  );
  final withAttributes = input.replaceAllMapped(attributes, (match) {
    final name = match.group(1)!;
    final raw = match.group(2) ?? match.group(3) ?? match.group(4) ?? '';
    final quote = match.group(2) != null
        ? '"'
        : match.group(3) != null
        ? "'"
        : '';
    final rewritten = localMediaUrl(raw);
    if (rewritten == null) return '$name=""';
    if (quote.isEmpty) return '$name="$rewritten"';
    return '$name=$quote$rewritten$quote';
  });
  final cssUrls = RegExp(r'''url\(\s*(['"]?)([^'")]+)\1\s*\)''');
  return withAttributes.replaceAllMapped(cssUrls, (match) {
    final quote = match.group(1)!.isEmpty ? '"' : match.group(1)!;
    final rewritten = localMediaUrl(match.group(2)!);
    if (rewritten == null) return 'none';
    return 'url($quote$rewritten$quote)';
  });
}

String? localMediaUrl(String raw) {
  final url = raw.trim();
  if (url.isEmpty || url.startsWith('#')) return url;
  final lower = url.toLowerCase();
  if (lower.startsWith('data:')) return url;
  if (lower.startsWith('javascript:') ||
      lower.startsWith('http:') ||
      lower.startsWith('https:') ||
      lower.startsWith('//') ||
      lower.startsWith('file:')) {
    return null;
  }
  if (lower.startsWith('media/') || lower.startsWith('mathjax/')) return url;
  final slash = url.replaceAll('\\', '/');
  final base = slash.split('/').last;
  if (base.isEmpty || base == '.' || base == '..') return null;
  String decoded;
  try {
    decoded = Uri.decodeComponent(base);
  } on ArgumentError {
    decoded = base;
  }
  return 'media/${Uri.encodeComponent(decoded)}';
}

String cardDocument({required String css, required String body}) {
  return '''
<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8">
<meta name="color-scheme" content="light">
<meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1">
<style>
html { color-scheme: only light; }
html, body { margin: 0; background: #ffffff; color: #1a1a1a; }
body.card { padding: 16px; font-size: 22px; line-height: 1.45; }
.cloze { font-weight: bold; color: #1a5fb4; }
img, svg, video { max-width: 100%; height: auto; }
</style>
<style id="user-css">
$css
</style>
<script>
window.MathJax = {
  tex: {
    inlineMath: [['\\\\(', '\\\\)']],
    displayMath: [['\\\\[', '\\\\]']]
  },
  options: { enableMenu: false },
  startup: { typeset: true }
};
</script>
<script src="mathjax/tex-svg.js"></script>
</head>
<body class="card">
<div id="qa">$body</div>
</body>
</html>
''';
}
