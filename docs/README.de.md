# DFU Assistent

[English](../README.md) · [Nederlands](README.nl.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Français](README.fr.md) · [MIT-Lizenz](../LICENSE)

**DFU Assistent hilft dir, ein iPhone 8 oder neuer in den DFU-Modus zu versetzen.** Der Mac startet das iPhone aus dem Wiederherstellungsmodus neu. Die App zeigt dir mit Licht- und Tonsignalen, wann du die Seitentaste und die Leisertaste drücken und loslassen musst. Danach prüft sie den USB-Status.

[Kompilieren](#app-selbst-kompilieren) · [App verwenden](#app-verwenden) · [Unterstützte iPhones](#unterstützte-iphones) · [Hilfe](#hilfe)

> [!IMPORTANT]
> Erstelle zuerst ein Backup. Die Tasten müssen funktionieren. Die App löscht keine Daten und installiert keine Firmware. **„Wiederherstellen“ im Finder löscht das iPhone.** Schließe den Dialog während der Anleitung. [Hinweise von Apple](https://support.apple.com/de-de/118106).

## Voraussetzungen

Du brauchst macOS 14 oder neuer und ein passendes Lightning- oder USB-C-Datenkabel. Die fertige App für `arm64` läuft auf Macs mit Apple-Chip. Intel-Macs wurden nicht getestet.

## App selbst kompilieren

1. Wähle auf GitHub **Code → Download ZIP** und entpacke die Datei per Doppelklick. Falls du das Projekt bereits in GitHub Desktop hast, wähle **DFU-Assistent** und öffne den Projektordner im Finder.
2. Öffne **Terminal** über Spotlight. Installiere bei Bedarf die [Command Line Tools von Apple](https://developer.apple.com/documentation/xcode/installing-the-command-line-tools/) mit Swift 5.9 oder neuer. Warte, bis die Installation abgeschlossen ist.

   ```bash
   xcode-select --install
   ```

3. Tippe `cd` und ein Leerzeichen. Ziehe den entpackten Ordner mit `build.sh` aus dem Finder ins Terminal und drücke die Eingabetaste. Prüfe mit `ls`, ob du `build.sh`, `Sources` und `Resources` siehst.
4. Kompiliere die App und warte auf `Ready at`.

   ```bash
   bash build.sh
   ```

5. Öffne die App im selben Terminalfenster.

   ```bash
   open "build/DFU Assistent.app"
   ```

Das Skript führt die Tests aus und signiert die App lokal. Du kannst sie aus **build** nach **Programme** ziehen. Für die Tests und die Vorschau brauchst du kein iPhone. Die fertige App ist nicht von Apple notarisiert. Wenn macOS sie blockiert, prüfe den Quellcode und kompiliere die App selbst.

## App verwenden

1. Wähle am Globussymbol **Deutsch**. Die App speichert die Auswahl. Mit **Vorschau** siehst du die Signale, ohne dass Befehle gesendet werden. Lass das iPhone dabei liegen.
2. Schließe nur ein iPhone an. Lass das Kabel angeschlossen und warte, bis laufende Updates oder Wiederherstellungen abgeschlossen sind.

   - **Normalbetrieb** — Entsperre das iPhone und bestätige bei Bedarf **Vertrauen** auf beiden Geräten. Klicke gegebenenfalls auf **Erneut prüfen**. Prüfe das Modell und klicke auf **Im Wiederherstellungsmodus neu starten**. Drücke noch keine Tasten.
   - **Wiederherstellungsmodus** — Zeigt das iPhone bereits ein Kabel und einen Computer, kannst du hier beginnen. Schließe den Finder-Dialog ohne Wiederherstellung und gehe zu Schritt 3.
   - **DFU-Modus erkannt** mit `0x1227` — Lass die Tasten los. Du bist schon fertig.

3. Lege die Finger auf die Seitentaste und die Leisertaste. Beim iPhone Duo ist die Leisertaste oben am weitesten von der Seitentaste entfernt. Klicke auf **Countdown starten**. Warte fünf Sekunden und halte beide Tasten beim Neustart gedrückt, sobald sie grün aufleuchten.
4. Bei **Seitentaste loslassen** hältst du nur die Leisertaste weiter gedrückt, bis die App zum Loslassen auffordert. Beim Apple-Logo oder SOS-Bildschirm sofort alle Tasten loslassen.
5. **DFU-Modus erkannt** und `0x1227` bestätigen DFU. Das Display bleibt schwarz. Der Finder kann trotzdem „Wiederherstellungsmodus“ anzeigen.

**Zurück zu iOS** kommst du, indem du kurz die Lautertaste und dann kurz die Leisertaste drückst. Halte anschließend die Seitentaste bis zum Apple-Logo gedrückt. Im Wiederherstellungsmodus kannst du auch **Normal neu starten** wählen. Ein bereits angeforderter Neustart lässt sich nicht zurücknehmen.

![Vorschau mit hervorgehobener Seiten- und Leisertaste](images/preview-de.png)

## Unterstützte iPhones

Version **1.2.0** erkennt iPhone 8, 8 Plus, X, XR, XS, XS Max, SE (2020 und 2022), alle Modelle der Serien 11 bis 17 einschließlich 16e und 17e sowie iPhone Air, 18 Pro, 18 Pro Max und Duo. Die Home-Taste wird nicht benötigt. Das erste SE, das iPhone 7 und ältere Modelle werden nicht unterstützt.

Die Tests simulieren [45 Hardwarevarianten von 40 Modellen](../Sources/IPhoneModel.swift). Der ursprüngliche Ablauf war auf einem echten iPhone 12 erfolgreich. Das Timing wurde auf den anderen Modellen noch nicht bestätigt.

## Hilfe

- Fehlt `build.sh`, prüfe mit `ls`, ob du im richtigen Ordner bist. Mit `bash build.sh --test` kannst du die Tests separat ausführen.
- Prüfe das **USB-Protokoll**. Die IDs `0x1280` bis `0x1283` stehen für den Wiederherstellungsmodus. Teste ein anderes Datenkabel oder einen anderen USB-Anschluss. Bei Modellen mit Lightning kannst du ein USB-A-auf-Lightning-Kabel mit Adapter probieren.
- Apple kann das private MobileDevice-Framework ändern. Bei der Vorbereitung des zweiten Neustarts wird der automatische Start aktiviert, auch wenn du den Countdown abbrichst. Weitere Angaben findest du in der [englischen Anleitung](../README.md). Veröffentliche keine Seriennummern oder eindeutigen Gerätekennungen.

## Lizenz und Haftungsausschluss

[MIT-Lizenz](../LICENSE) · Copyright (c) 2026 Syntax-Influx-Source

DFU Assistent ist ein unabhängiges Projekt. Apple Inc. ist nicht daran beteiligt, empfiehlt die App nicht und bietet dafür keinen Support an.

Du verwendest die App auf eigenes Risiko. Erstelle vorher ein Backup deines iPhone. Die App wird ohne Gewähr bereitgestellt. Es gibt keine Garantie, dass dein iPhone in den DFU-Modus wechselt.

Soweit gesetzlich zulässig, haften die Autoren und Rechteinhaber nicht für Datenverlust, Geräteschäden, Startprobleme oder sonstige Schäden, die durch die Nutzung der App entstehen.

Den vollständigen Lizenztext findest du in der App unter **DFU Assistent → MIT-Lizenz**.
