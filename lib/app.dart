import 'package:flashcards/library.dart';
import 'package:flashcards/ui/home_page.dart';
import 'package:flashcards/ui/library_scope.dart';
import 'package:material_ui/material_ui.dart';

class FlashcardsApp extends StatefulWidget {
  const FlashcardsApp({super.key, this.library});

  final Library? library;

  @override
  State<FlashcardsApp> createState() => _FlashcardsAppState();
}

class _FlashcardsAppState extends State<FlashcardsApp> {
  Library? _library;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _library = widget.library;
    if (_library == null) {
      _open();
    }
  }

  Future<void> _open() async {
    try {
      final library = await Library.open();
      if (mounted) setState(() => _library = library);
    } on Object catch (error) {
      if (mounted) setState(() => _error = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final library = _library;
    return MaterialApp(
      title: 'Cartes',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1F6B5A)),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1F6B5A),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      builder: library == null
          ? null
          : (context, child) => LibraryScope(
              library: library,
              child: child ?? const SizedBox.shrink(),
            ),
      home: library == null
          ? Scaffold(
              body: Center(
                child: _error == null
                    ? const CircularProgressIndicator()
                    : Text('Impossible d\'ouvrir la bibliothèque.\n$_error'),
              ),
            )
          : const HomePage(),
    );
  }
}
