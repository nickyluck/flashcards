import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flashcards/data/import/anki_template.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:webview_flutter/webview_flutter.dart';

/// Nom de fichier unique pour chaque affichage, afin que la WebView ne réutilise
/// pas la question mise en cache au moment d'afficher la réponse.
String cardHtmlFileName(int stamp) => 'card-$stamp.html';

/// Remplace le contenu déjà affiché sans recharger la page.
///
/// Un nouveau chargement de fichier efface la carte et montre le fond blanc
/// le temps que MathJax redémarre. Ce script garde la même page.
String cardSwapScript({required String css, required String body}) {
  final cssLiteral = jsonEncode(css);
  final bodyLiteral = jsonEncode(body);
  return '''
(function() {
  var style = document.getElementById('user-css');
  if (style) style.textContent = $cssLiteral;
  var qa = document.getElementById('qa');
  if (!qa) return;
  qa.innerHTML = $bodyLiteral;
  var scripts = qa.querySelectorAll('script');
  for (var i = 0; i < scripts.length; i++) {
    var old = scripts[i];
    var created = document.createElement('script');
    for (var j = 0; j < old.attributes.length; j++) {
      created.setAttribute(old.attributes[j].name, old.attributes[j].value);
    }
    created.text = old.text;
    old.parentNode.replaceChild(created, old);
  }
  window.scrollTo(0, 0);
  try {
    if (window.MathJax && MathJax.typesetPromise) {
      if (MathJax.typesetClear) MathJax.typesetClear([qa]);
      MathJax.typesetPromise([qa]);
    }
  } catch (error) {}
})();
''';
}

class CardSurface extends StatelessWidget {
  const CardSurface({
    required this.html,
    required this.plain,
    required this.sounds,
    required this.css,
    required this.webDir,
    required this.mediaDir,
    super.key,
  });

  final String html;
  final String plain;
  final List<String> sounds;
  final String css;
  final Directory webDir;
  final Directory mediaDir;

  static bool get usesWebView {
    if (Platform.isAndroid || Platform.isIOS) return true;
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final body = rewriteLocalUrls(html);
    final cardCss = rewriteLocalUrls(css);
    return Column(
      children: [
        Expanded(
          child: Semantics(
            label: plain,
            child: usesWebView
                ? _CardWebView(css: cardCss, body: body, webDir: webDir)
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: SelectableText(
                      plain.isEmpty ? 'Carte vide' : plain,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
          ),
        ),
        if (sounds.isNotEmpty) _SoundBar(sounds: sounds, mediaDir: mediaDir),
      ],
    );
  }
}

class _SoundBar extends StatefulWidget {
  const _SoundBar({required this.sounds, required this.mediaDir});

  final List<String> sounds;
  final Directory mediaDir;

  @override
  State<_SoundBar> createState() => _SoundBarState();
}

class _SoundBarState extends State<_SoundBar> {
  AudioPlayer? _player;
  var _playedKey = '';

  @override
  void initState() {
    super.initState();
    _playedKey = widget.sounds.join('\u0000');
    _play();
  }

  @override
  void didUpdateWidget(_SoundBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final key = widget.sounds.join('\u0000');
    if (key != _playedKey) {
      _playedKey = key;
      _play();
    }
  }

  Future<void> _play() async {
    final paths = <String>[
      for (final sound in widget.sounds) ?_existing(sound),
    ];
    if (paths.isEmpty) return;
    try {
      final player = _player ??= AudioPlayer();
      await player.setAudioSources([
        for (final path in paths) AudioSource.file(path),
      ]);
      await player.play();
    } on Object {
      // Le bureau Linux n'a pas toujours de moteur audio. Le téléphone, si.
    }
  }

  String? _existing(String sound) {
    final name = p.basename(sound.replaceAll('\\', '/'));
    final file = File(p.join(widget.mediaDir.path, name));
    return file.existsSync() ? file.path : null;
  }

  @override
  void dispose() {
    _player?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        onPressed: _play,
        icon: const Icon(Icons.volume_up),
        label: const Text('Réécouter'),
      ),
    );
  }
}

class _CardWebView extends StatefulWidget {
  const _CardWebView({
    required this.css,
    required this.body,
    required this.webDir,
  });

  final String css;
  final String body;
  final Directory webDir;

  @override
  State<_CardWebView> createState() => _CardWebViewState();
}

class _CardWebViewState extends State<_CardWebView> {
  WebViewController? _controller;
  var _ready = false;
  var _pageReady = false;
  var _publishSerial = 0;
  String? _publishedPath;

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  @override
  void didUpdateWidget(_CardWebView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.body != widget.body || oldWidget.css != widget.css) {
      unawaited(_publish());
    }
  }

  Future<void> _prepare() async {
    _sweepStalePages();
    await _ensureMathJax(widget.webDir);
    final controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFFFFFFFF))
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            final url = request.url;
            if (url.startsWith('file:') || url.startsWith('about:')) {
              return NavigationDecision.navigate;
            }
            return NavigationDecision.prevent;
          },
        ),
      );
    _controller = controller;
    await _publish();
    if (mounted) setState(() => _ready = true);
  }

  void _sweepStalePages() {
    if (!widget.webDir.existsSync()) return;
    for (final entity in widget.webDir.listSync()) {
      if (entity is! File) continue;
      final name = p.basename(entity.path);
      if (name.startsWith('card-') && name.endsWith('.html')) {
        entity.deleteSync();
      }
    }
  }

  Future<void> _publish() async {
    final serial = ++_publishSerial;
    final css = widget.css;
    final body = widget.body;
    final controller = _controller;
    if (controller == null) return;
    if (_pageReady) {
      try {
        await controller.runJavaScript(cardSwapScript(css: css, body: body));
        if (!mounted || serial != _publishSerial) return;
        return;
      } on Object {
        if (!mounted || serial != _publishSerial) return;
      }
    }
    await _loadDocument(controller, serial, css, body);
  }

  Future<void> _loadDocument(
    WebViewController controller,
    int serial,
    String css,
    String body,
  ) async {
    final name = cardHtmlFileName(
      DateTime.now().microsecondsSinceEpoch + serial,
    );
    final file = File(p.join(widget.webDir.path, name));
    await file.writeAsString(cardDocument(css: css, body: body), flush: true);
    if (!mounted || serial != _publishSerial) {
      if (await file.exists()) await file.delete();
      return;
    }
    final previous = _publishedPath;
    _publishedPath = file.path;
    await controller.loadFile(file.path);
    if (!mounted || serial != _publishSerial) return;
    _pageReady = true;
    if (previous != null && previous != file.path) {
      final old = File(previous);
      if (await old.exists()) await old.delete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (!_ready || controller == null) {
      return const ColoredBox(
        color: Color(0xFFFFFFFF),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return ColoredBox(
      color: const Color(0xFFFFFFFF),
      child: WebViewWidget(controller: controller),
    );
  }
}

Future<void> _ensureMathJax(Directory webDir) async {
  final marker = File(p.join(webDir.path, 'mathjax', 'tex-svg.js'));
  if (await marker.exists()) return;
  final data = await rootBundle.load('assets/mathjax.zip');
  final archive = ZipDecoder().decodeBytes(
    data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
  );
  final root = p.normalize(p.join(webDir.path, 'mathjax'));
  for (final entry in archive) {
    if (!entry.isFile) continue;
    final relative = entry.name.replaceAll('\\', '/');
    if (relative.split('/').contains('..')) continue;
    final outPath = p.normalize(p.join(root, relative));
    if (!outPath.startsWith(root)) continue;
    final content = entry.readBytes();
    if (content == null) continue;
    final file = File(outPath);
    await file.parent.create(recursive: true);
    await file.writeAsBytes(content, flush: true);
  }
}
