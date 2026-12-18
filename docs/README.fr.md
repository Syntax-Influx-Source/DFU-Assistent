# DFU Assistent

[English](../README.md) · [Nederlands](README.nl.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Français](README.fr.md) · [Licence MIT](../LICENSE)

DFU Assistent vous aide à passer en mode DFU sur un iPhone 12. Le Mac redémarre d’abord l’iPhone en mode de récupération. Au second redémarrage, l’app indique par des repères visuels et sonores quand appuyer sur le bouton latéral et celui de réduction du volume, puis quand les relâcher. Elle vérifie ensuite le résultat par USB.

![Démonstration avec les deux boutons à maintenir enfoncés](images/preview-fr.png)

> [!IMPORTANT]
> Les boutons doivent fonctionner. L’app n’efface aucune donnée et n’installe aucun programme interne. **L’option Restaurer du Finder efface l’iPhone.** Fermez cette alerte pendant la procédure. [Explications d’Apple](https://support.apple.com/fr-fr/118106).

## Matériel requis

Il vous faut macOS 14 ou une version ultérieure, un iPhone 12 et un câble Lightning permettant le transfert de données. La version précompilée `arm64` est destinée aux Mac avec puce Apple. La procédure initiale a fonctionné sur un iPhone 12. L’app reconnaît aussi les 12 mini, 12 Pro et 12 Pro Max. Ces variantes et les Mac Intel n’ont pas été testés séparément.

## Compiler et ouvrir l’app

1. Sur GitHub, cliquez sur **Code → Download ZIP**. Double-cliquez sur l’archive pour la décompresser. Vous pouvez aussi cloner le dépôt avec GitHub Desktop.
2. Ouvrez **Terminal** dans Spotlight. Si vous n’avez pas encore installé les [outils en ligne de commande d’Apple](https://developer.apple.com/documentation/xcode/installing-the-command-line-tools/) avec Swift 5.9 ou une version ultérieure, exécutez cette commande et terminez l’installation.

   ```bash
   xcode-select --install
   ```

3. Saisissez `cd` suivi d’une espace. Faites glisser le dossier décompressé contenant `build.sh` du Finder vers Terminal et appuyez sur Retour.
4. Exécutez les deux lignes dans l’ordre. Attendez que la première affiche `Ready at` avant de lancer la seconde.

   ```bash
   bash build.sh
   open "build/DFU Assistent.app"
   ```

Le script exécute les tests et signe l’app localement. Vous pouvez déplacer l’app du dossier **build** vers **Applications**. La compilation et la démo fonctionnent sans iPhone. La version précompilée n’est pas notariée par Apple. Si macOS la bloque, examinez le code source et compilez l’app sur votre Mac.

## Passer du mode de récupération au mode DFU

1. Choisissez **Français** dans le menu du globe. L’app mémorise ce choix. Cliquez sur **Voir la démo** sans toucher à l’iPhone. La démo n’envoie aucune commande.
2. Branchez uniquement l’iPhone concerné et déverrouillez-le. Confirmez la demande de confiance sur les deux appareils si nécessaire. Attendez la fin de toute mise à jour ou restauration en cours.
3. Cliquez sur **Redémarrer en mode de récupération**. Laissez le câble branché et fermez l’alerte du Finder sans restaurer. Si l’iPhone est déjà en mode de récupération, passez à l’étape 4.
4. Posez les doigts sur le bouton latéral à droite et le bouton de volume du bas à gauche. Cliquez sur **Lancer le compte à rebours**. Quand les deux boutons passent au vert, maintenez-les enfoncés. Le Mac demande alors le redémarrage.
5. Au message **Relâchez le bouton latéral**, maintenez uniquement le bouton de réduction du volume jusqu’au signal de l’app. Si le logo Apple ou l’écran SOS apparaît, relâchez immédiatement les deux boutons.
6. **Mode DFU détecté** et le code `0x1227` confirment le résultat. L’écran reste noir. Le Finder peut aussi indiquer « mode de récupération ».

**Pour revenir à iOS**, appuyez brièvement sur le bouton pour augmenter le volume, puis sur celui pour le réduire. Maintenez ensuite le bouton latéral jusqu’au logo Apple. En mode de récupération, vous pouvez également choisir **Redémarrer normalement**. L’arrêt du guide n’annule pas une demande de redémarrage déjà envoyée.

## Aide

- Si Terminal ne trouve pas `build.sh`, vérifiez le dossier avec `ls`. Exécutez `bash build.sh --test` pour lancer uniquement les tests.
- Consultez le **Journal USB**. Les codes `0x1280` à `0x1283` indiquent le mode de récupération. Essayez au besoin un câble de données USB-A vers Lightning avec un adaptateur.
- Apple peut modifier le framework privé MobileDevice. La préparation du deuxième redémarrage active le démarrage automatique, même si vous annulez ensuite le compte à rebours. Consultez le [guide en anglais](../README.md) pour les détails techniques. Évitez de publier des numéros de série ou des identifiants uniques.

## Licence et limitation de responsabilité

[Licence MIT](../LICENSE) · Copyright (c) 2026 Syntax-Influx-Source

DFU Assistent est un projet indépendant. Apple Inc. ne participe pas au projet, ne cautionne pas l’app et ne fournit aucune assistance pour celle-ci.

Vous utilisez l’app à vos propres risques. Sauvegardez votre iPhone avant de commencer. L’app est fournie sans garantie. Le passage en mode DFU n’est pas garanti.

Dans les limites autorisées par la loi applicable, les auteurs et les titulaires des droits d’auteur déclinent toute responsabilité en cas de perte de données, de dommages à l’appareil, de problèmes de démarrage ou de tout autre préjudice lié à l’utilisation de l’app.

Le texte intégral de la licence figure dans le menu **DFU Assistent → Licence MIT**.
