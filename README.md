# Cartes

Application Flutter pour réviser des paquets Anki sur Android et iPhone. Les cartes se créent dans Anki, puis le fichier `.apkg` ou `.colpkg` s'importe dans l'application. La révision utilise FSRS-7, et tout reste sur le téléphone.

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter test
flutter run
```

## Fichiers Android et iPhone

La bonne application affiche **Paquets · 1.1.0+5** en haut de l'écran d'accueil. **Paquets · 1.1.0+4** est une version précédente.

Sur le téléphone, désinstallez Cartes avant d'installer le nouveau fichier. Android refuse souvent de remplacer l'application, parce que le fichier est signé avec la clé de l'ordinateur qui l'a construit.

Depuis la racine du projet, après `git pull` :

```bash
flutter clean
flutter pub get
flutter build apk --release
```

Le fichier à installer est `build/app/outputs/flutter-apk/app-release.apk`. Le dépôt publie aussi ce fichier dans l'onglet Actions, sous le nom `cartes-android`, à chaque envoi sur `main`.

iPhone, sur un Mac avec Xcode :

```bash
flutter pub get
flutter build ipa --release
```

Le fichier `.ipa` est dans `build/ios/ipa/`. Xcode demande la signature Apple du projet (`com.flashcards.flashcards`) à la première construction.
