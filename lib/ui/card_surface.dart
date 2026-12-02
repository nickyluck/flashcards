import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flashcards/data/import/anki_template.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:webview_flutter/webview_flutter.dart';

class CardSurface extends StatelessWidget {
  const CardSurface({
    required this.html,
    required this.plain,
    required this.sounds,
    required this.css,
    required this.webDir,
    required this.mediaDir,
    required this.dark,
    super.key,
  });

  final String html;
  final String plain;
  final List<String> sounds;
  final String css;
  final Directory webDir;
  final Directory mediaDir;
  final bool dark;

  static bool get usesWebView {
    if (Platform.isAndroid || Platform.isIOS) return true;
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final body = rewriteLocalUrls(html);
    final document = cardDocument(css: rewriteLocalUrls(css), body: body, dark: dark);
    return Column(
      children: [
        Expanded(
          child: Semantics(
            label: plain,
            child: usesWebView
                ? _CardWebView(document: document, webDir: webDir)
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: SelectableText(
                      plain.isEmpty ? 'Carte vide' : plain,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
          ),
        ),
        if (sounds.isNotEmpty)
          _SoundBar(sounds: sounds, mediaDir: mediaDir),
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
  const _CardWebView({required this.document, required this.webDir});

  final String document;
  final Directory webDir;

  @override
  State<_CardWebView> createState() => _CardWebViewState();
}

class _CardWebViewState extends State<_CardWebView> {
  WebViewController? _controller;
  var _ready = false;

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  @override
  void didUpdateWidget(_CardWebView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.document != widget.document && _ready) {
      _publish();
    }
  }

  Future<void> _prepare() async {
    await _ensureMathJax(widget.webDir);
    final controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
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

  Future<void> _publish() async {
    final file = File(p.join(widget.webDir.path, 'card.html'));
    await file.writeAsString(widget.document, flush: true);
    await _controller?.loadFile(file.path);
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (!_ready || controller == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return WebViewWidget(controller: controller);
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
