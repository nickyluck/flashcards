# Cartes

Application Flutter pour réviser des paquets Anki sur Android et iPhone. Les cartes se créent dans Anki, puis le fichier `.apkg` ou `.colpkg` s'importe dans l'application. La révision utilise FSRS-7, et tout reste sur le téléphone.

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter test
flutter run
```

## Fichiers Android et iPhone

Récupérez d'abord le code à jour avec `git pull`. Le numéro d'installation est la ligne `version:` de `pubspec.yaml`, à la racine du projet. Aujourd'hui elle vaut `1.1.0+3` : `1.1.0` est le nom affiché, `3` est le nombre après `+`. Android ne remplace l'application déjà installée que si ce nombre est plus grand que celui du téléphone. S'il refuse le fichier, passez à `1.1.0+4`, puis `+5`, et ainsi de suite.

Android, depuis la racine du projet :

```bash
flutter pub get
flutter build apk --release
```

Le fichier est `build/app/outputs/flutter-apk/app-release.apk`. Il est signé avec la clé de débogage du projet, ce qui suffit pour l'installer sur un téléphone.

iPhone, sur un Mac avec Xcode :

```bash
flutter pub get
flutter build ipa --release
```

Le fichier `.ipa` est dans `build/ios/ipa/`. Xcode demande la signature Apple du projet (`com.flashcards.flashcards`) à la première construction.
