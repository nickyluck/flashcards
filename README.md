# Cartes

Application Flutter pour réviser des paquets Anki sur Android et iPhone. Les cartes se créent dans Anki, puis le fichier `.apkg` ou `.colpkg` s'importe dans l'application. La révision utilise FSRS-7, et tout reste sur le téléphone.

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter test
flutter run
```

## Fichiers Android et iPhone

Avant chaque nouveau fichier, augmentez le nombre après `+` dans `version` de `pubspec.yaml` (par exemple `1.1.0+3`). Android refuse de remplacer l'application déjà installée si ce numéro n'a pas changé.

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
