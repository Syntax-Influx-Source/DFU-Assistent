# DFU Assistent

[English](../README.md) · [Nederlands](README.nl.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Français](README.fr.md) · [MIT-Lizenz](../LICENSE)

DFU Assistent hilft dir, ein iPhone 12 in den DFU-Modus zu versetzen. Der Mac startet das iPhone zuerst im Wiederherstellungsmodus neu. Beim zweiten Neustart zeigt die App mit Licht- und Tonsignalen, wann du die Seitentaste und die Leisertaste drücken und loslassen musst. Anschließend prüft sie den USB-Status.

![Vorschau mit hervorgehobener Seiten- und Leisertaste](images/preview-de.png)

> [!IMPORTANT]
> Die Tasten müssen funktionieren. Die App löscht keine Daten und installiert keine Firmware. **„Wiederherstellen“ im Finder löscht das iPhone.** Schließe den Dialog während der Anleitung. [Hinweise von Apple](https://support.apple.com/de-de/118106).

## Voraussetzungen

Du brauchst macOS 14 oder neuer, ein iPhone 12 und ein Lightning-Datenkabel. Die fertige App für `arm64` läuft auf Macs mit Apple-Chip. Der Ablauf war auf einem iPhone 12 erfolgreich. Die App erkennt auch das 12 mini, 12 Pro und 12 Pro Max. Diese Modelle und Intel-Macs wurden nicht separat getestet.

## App selbst kompilieren

1. Wähle auf GitHub **Code → Download ZIP** und entpacke die Datei per Doppelklick. Alternativ kannst du das Projekt mit GitHub Desktop klonen.
2. Öffne **Terminal** über Spotlight. Installiere bei Bedarf die [Command Line Tools von Apple](https://developer.apple.com/documentation/xcode/installing-the-command-line-tools/) mit Swift 5.9 oder neuer. Warte, bis die Installation abgeschlossen ist.

   ```bash
   xcode-select --install
   ```

3. Tippe `cd` und ein Leerzeichen. Ziehe den entpackten Ordner mit `build.sh` aus dem Finder ins Terminal und drücke die Eingabetaste.
4. Führe die Befehle nacheinander aus. Warte nach dem ersten auf `Ready at`.

   ```bash
   bash build.sh
   open "build/DFU Assistent.app"
   ```

Das Skript führt die Tests aus und signiert die App lokal. Du kannst sie aus **build** nach **Programme** ziehen. Für die Tests und die Vorschau brauchst du kein iPhone. Die fertige App ist nicht von Apple notarisiert. Wenn macOS sie blockiert, prüfe den Quellcode und kompiliere die App selbst.

## In den DFU-Modus wechseln

1. Wähle am Globussymbol **Deutsch**. Die App speichert die Auswahl. Mit **Vorschau** siehst du die Signale, ohne dass Befehle gesendet werden. Lass das iPhone dabei liegen.
2. Schließe nur das gewünschte iPhone an. Entsperre es und bestätige bei Bedarf **Vertrauen** auf beiden Geräten. Warte, bis laufende Updates oder Wiederherstellungen abgeschlossen sind.
3. Klicke auf **Im Wiederherstellungsmodus neu starten**. Lass das Kabel angeschlossen und schließe den Finder-Dialog. Ist das iPhone bereits im Wiederherstellungsmodus, gehe direkt zu Schritt 4.
4. Lege die Finger auf die Seitentaste rechts und die untere Lautstärketaste links. Klicke auf **Countdown starten**. Halte beide Tasten gedrückt, sobald sie grün aufleuchten. Der Mac löst währenddessen den Neustart aus.
5. Bei **Seitentaste loslassen** hältst du nur die Leisertaste weiter gedrückt, bis die App zum Loslassen auffordert. Beim Apple-Logo oder SOS-Bildschirm sofort alle Tasten loslassen.
6. **DFU-Modus erkannt** und `0x1227` bestätigen DFU. Das Display bleibt schwarz. Der Finder kann trotzdem „Wiederherstellungsmodus“ anzeigen.

**Zurück zu iOS** kommst du, indem du kurz die Lautertaste und dann kurz die Leisertaste drückst. Halte anschließend die Seitentaste bis zum Apple-Logo gedrückt. Im Wiederherstellungsmodus kannst du auch **Normal neu starten** wählen. Ein bereits angeforderter Neustart lässt sich nicht zurücknehmen.

## Hilfe

- Fehlt `build.sh`, prüfe mit `ls`, ob du im richtigen Ordner bist. Mit `bash build.sh --test` kannst du die Tests separat ausführen.
- Prüfe das **USB-Protokoll**. Die IDs `0x1280` bis `0x1283` stehen für den Wiederherstellungsmodus. Probiere bei Bedarf ein USB-A-auf-Lightning-Datenkabel mit Adapter.
- Apple kann das private MobileDevice-Framework ändern. Bei der Vorbereitung des zweiten Neustarts wird der automatische Start aktiviert, auch wenn du den Countdown abbrichst. Weitere Angaben findest du in der [englischen Anleitung](../README.md). Veröffentliche keine Seriennummern oder eindeutigen Gerätekennungen.

## Lizenz und Haftungsausschluss

[MIT-Lizenz](../LICENSE) · Copyright (c) 2026 Syntax-Influx-Source

DFU Assistent ist ein unabhängiges Projekt. Apple Inc. ist nicht daran beteiligt, empfiehlt die App nicht und bietet dafür keinen Support an.

Du verwendest die App auf eigenes Risiko. Erstelle vorher ein Backup deines iPhone. Die App wird ohne Gewähr bereitgestellt. Es gibt keine Garantie, dass dein iPhone in den DFU-Modus wechselt.

Soweit gesetzlich zulässig, haften die Autoren und Rechteinhaber nicht für Datenverlust, Geräteschäden, Startprobleme oder sonstige Schäden, die durch die Nutzung der App entstehen.

Den vollständigen Lizenztext findest du in der App unter **DFU Assistent → MIT-Lizenz**.
