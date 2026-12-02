import 'package:flashcards/library.dart';
import 'package:material_ui/material_ui.dart';

class LibraryScope extends InheritedWidget {
  const LibraryScope({required this.library, required super.child, super.key});

  final Library library;

  static Library of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<LibraryScope>();
    assert(scope != null, 'LibraryScope est absent');
    return scope!.library;
  }

  @override
  bool updateShouldNotify(LibraryScope oldWidget) => oldWidget.library != library;
}
