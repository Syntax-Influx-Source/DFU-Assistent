# DFU Assistent

[English](../README.md) · [Nederlands](README.nl.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Français](README.fr.md) · [Licence MIT](../LICENSE)

**DFU Assistent vous aide à passer en mode DFU sur un iPhone 8 ou ultérieur.** Le Mac redémarre l’iPhone depuis le mode de récupération. L’app indique par des repères visuels et sonores quand appuyer sur le bouton latéral et celui de réduction du volume, puis quand les relâcher. Elle vérifie ensuite le résultat par USB.

[Compiler](#compiler-et-ouvrir-lapp) · [Utiliser l’app](#utiliser-lapp) · [Modèles compatibles](#modèles-compatibles) · [Aide](#aide)

> [!IMPORTANT]
> Sauvegardez d’abord votre iPhone. Les boutons doivent fonctionner. L’app n’efface aucune donnée et n’installe aucun programme interne. **L’option Restaurer du Finder efface l’iPhone.** Fermez cette alerte pendant la procédure. [Explications d’Apple](https://support.apple.com/fr-fr/118106).

## Matériel requis

Il vous faut macOS 14 ou une version ultérieure et un câble de données Lightning ou USB-C adapté à votre iPhone. La version précompilée `arm64` est destinée aux Mac avec puce Apple. Les Mac Intel n’ont pas été testés.

## Compiler et ouvrir l’app

1. Sur GitHub, cliquez sur **Code → Download ZIP**. Double-cliquez sur le fichier ZIP dans le Finder pour le décompresser. Si le projet est déjà dans GitHub Desktop, sélectionnez **DFU-Assistent** et ouvrez le dossier dans le Finder.
2. Ouvrez **Terminal** dans Spotlight. Si vous n’avez pas encore installé les [outils en ligne de commande d’Apple](https://developer.apple.com/documentation/xcode/installing-the-command-line-tools/) avec Swift 5.9 ou une version ultérieure, exécutez cette commande et terminez l’installation.

   ```bash
   xcode-select --install
   ```

3. Saisissez `cd` suivi d’une espace. Faites glisser le dossier décompressé contenant `build.sh` du Finder vers Terminal et appuyez sur Retour. Vérifiez avec `ls` que vous voyez `build.sh`, `Sources` et `Resources`.
4. Compilez l’app et attendez que `Ready at` s’affiche.

   ```bash
   bash build.sh
   ```

5. Ouvrez l’app dans la même fenêtre de Terminal.

   ```bash
   open "build/DFU Assistent.app"
   ```

Le script exécute les tests et signe l’app localement. Vous pouvez déplacer l’app du dossier **build** vers **Applications**. La compilation et la démo fonctionnent sans iPhone. La version précompilée n’est pas notariée par Apple. Si macOS la bloque, examinez le code source et compilez l’app sur votre Mac.

## Utiliser l’app

1. Choisissez **Français** dans le menu du globe. L’app mémorise ce choix. Cliquez sur **Voir la démo** sans toucher à l’iPhone. La démo n’envoie aucune commande.
2. Branchez un seul iPhone et laissez le câble branché. Attendez la fin de toute mise à jour ou restauration en cours.

   - **Mode normal** — Déverrouillez l’iPhone et confirmez la demande de confiance sur les deux appareils si nécessaire. Cliquez au besoin sur **Vérifier à nouveau**. Vérifiez le modèle et cliquez sur **Redémarrer en mode de récupération**. Ne touchez pas encore aux boutons.
   - **Mode de récupération** — Si vous voyez déjà un câble et un ordinateur, commencez ici. Fermez l’alerte du Finder sans restaurer et passez à l’étape 3.
   - **Mode DFU détecté** avec `0x1227` — Relâchez tous les boutons. Vous avez terminé.

3. Posez les doigts sur le bouton latéral et celui de réduction du volume. Sur l’iPhone Duo, c’est le bouton du dessus le plus éloigné du bouton latéral. Cliquez sur **Lancer le compte à rebours**. Attendez cinq secondes. Quand les deux boutons passent au vert, maintenez-les enfoncés pendant le redémarrage.
4. Au message **Relâchez le bouton latéral**, maintenez uniquement le bouton de réduction du volume jusqu’au signal de l’app. Si le logo Apple ou l’écran SOS apparaît, relâchez immédiatement les deux boutons.
5. **Mode DFU détecté** et le code `0x1227` confirment le résultat. L’écran reste noir. Le Finder peut aussi indiquer « mode de récupération ».

**Pour revenir à iOS**, appuyez brièvement sur le bouton pour augmenter le volume, puis sur celui pour le réduire. Maintenez ensuite le bouton latéral jusqu’au logo Apple. En mode de récupération, vous pouvez également choisir **Redémarrer normalement**. L’arrêt du guide n’annule pas une demande de redémarrage déjà envoyée.

![Démonstration avec les deux boutons à maintenir enfoncés](images/preview-fr.png)

## Modèles compatibles

La version **1.2.0** reconnaît les iPhone 8, 8 Plus, X, XR, XS, XS Max, SE (2020 et 2022), toutes les séries de 11 à 17, y compris les 16e et 17e, ainsi que les iPhone Air, 18 Pro, 18 Pro Max et Duo. Le bouton principal ne sert pas pour cette méthode. Le premier SE, l’iPhone 7 et les modèles antérieurs sont exclus.

Les tests simulent [45 variantes matérielles de 40 modèles](../Sources/IPhoneModel.swift). La procédure initiale a fonctionné sur un véritable iPhone 12. Les durées restent à vérifier sur les autres modèles.

## Aide

- Si Terminal ne trouve pas `build.sh`, vérifiez le dossier avec `ls`. Exécutez `bash build.sh --test` pour lancer uniquement les tests.
- Consultez le **Journal USB**. Les codes `0x1280` à `0x1283` indiquent le mode de récupération. Essayez un autre câble de données ou port USB. Sur un modèle Lightning, essayez un câble USB-A vers Lightning avec un adaptateur.
- Apple peut modifier le framework privé MobileDevice. La préparation du deuxième redémarrage active le démarrage automatique, même si vous annulez ensuite le compte à rebours. Consultez le [guide en anglais](../README.md) pour les détails techniques. Évitez de publier des numéros de série ou des identifiants uniques.

## Licence et limitation de responsabilité

[Licence MIT](../LICENSE) · Copyright (c) 2026 Syntax-Influx-Source

DFU Assistent est un projet indépendant. Apple Inc. ne participe pas au projet, ne cautionne pas l’app et ne fournit aucune assistance pour celle-ci.

Vous utilisez l’app à vos propres risques. Sauvegardez votre iPhone avant de commencer. L’app est fournie sans garantie. Le passage en mode DFU n’est pas garanti.

Dans les limites autorisées par la loi applicable, les auteurs et les titulaires des droits d’auteur déclinent toute responsabilité en cas de perte de données, de dommages à l’appareil, de problèmes de démarrage ou de tout autre préjudice lié à l’utilisation de l’app.

Le texte intégral de la licence figure dans le menu **DFU Assistent → Licence MIT**.
