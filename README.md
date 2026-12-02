# Cartes

Application Flutter pour réviser des paquets Anki sur Android et iPhone. Les cartes se créent dans Anki, puis le fichier `.apkg` ou `.colpkg` s'importe dans l'application. La révision utilise FSRS-7, et tout reste sur le téléphone.

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter test
flutter run
```
