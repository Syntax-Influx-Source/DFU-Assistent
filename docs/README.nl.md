# DFU Assistent

[English](../README.md) · [Nederlands](README.nl.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Français](README.fr.md) · [MIT-licentie](../LICENSE)

DFU Assistent helpt je een iPhone 12 in DFU-modus te zetten. De Mac start de iPhone eerst in de herstelmodus en regelt daarna het moment van de tweede herstart. Je ziet en hoort wanneer je de zijknop en volume omlaag moet indrukken en loslaten. De app controleert via USB of DFU is bereikt.

![Het voorbeeld laat zien welke twee knoppen je tegelijk vasthoudt](images/preview-nl.png)

> [!IMPORTANT]
> Je hebt werkende knoppen nodig. DFU Assistent wist geen gegevens en installeert geen firmware. **‘Herstel’ in Finder wist de iPhone.** Sluit die melding tijdens de procedure. [Uitleg van Apple](https://support.apple.com/nl-nl/118106).

## Benodigdheden

- Een Mac met macOS 14 of nieuwer. De kant-en-klare versie voor `arm64` is voor Macs met Apple silicon. De Intel-versie is niet getest.
- Een iPhone 12 en een Lightning-datakabel. De oorspronkelijke procedure is op een iPhone 12 gelukt. De app herkent ook de 12 mini, 12 Pro en 12 Pro Max. Die modellen zijn niet afzonderlijk getest.
- Voor zelf compileren volstaan recente [Command Line Tools van Apple](https://developer.apple.com/documentation/xcode/installing-the-command-line-tools/) met Swift 5.9 of nieuwer. Je hebt geen Homebrew, betaald ontwikkelaarsaccount of extra pakketten nodig.

## Zelf compileren

1. Kies op GitHub **Code → Download ZIP**. Pak het bestand uit door erop te dubbelklikken. Met GitHub Desktop kun je het project ook klonen.
2. Open **Terminal** via Spotlight. Voer onderstaand commando uit als je de ontwikkelhulpmiddelen nog niet hebt. Rond de installatie af voordat je verdergaat.

   ```bash
   xcode-select --install
   ```

3. Typ `cd` en één spatie. Sleep de uitgepakte map waar `build.sh` in staat vanuit Finder naar Terminal. Druk op Return.
4. Voer de volgende regels een voor een uit. Wacht na de eerste tot je `Ready at` ziet.

   ```bash
   bash build.sh
   open "build/DFU Assistent.app"
   ```

5. De app staat nu in de map **build**. Je kunt hem naar **Apps** slepen. Het script voert eerst de tests uit en ondertekent de app lokaal. Je hoeft geen iPhone aan te sluiten om te compileren of het voorbeeld te bekijken.

De downloadbare app heeft geen Apple-notarisatie. Als macOS hem blokkeert, kun je de broncode bekijken en zelf compileren. Zie [Apple over gedownloade apps](https://support.apple.com/nl-nl/102445).

## Van herstelmodus naar DFU

1. Kies via het wereldbolletje **Nederlands**. De app onthoudt dit. Klik op **Bekijk voorbeeld** en laat je iPhone liggen. Het voorbeeld verstuurt geen opdrachten.
2. Sluit alleen je iPhone aan. Ontgrendel hem en kies zo nodig **Vertrouw** op beide apparaten. Wacht tot een eventuele update of herstelactie is afgerond.
3. Klik op **Herstart naar herstelmodus**. Houd de kabel aangesloten. Sluit de melding in Finder zonder te herstellen. Staat de iPhone al in de herstelmodus, begin dan bij stap 4.
4. Leg je vingers op de zijknop rechts en de onderste volumeknop links. Kies **Start aftellen**. Zodra beide groen oplichten, houd je ze tegelijk ingedrukt. De Mac vraagt de tweede herstart aan.
5. Bij **Laat de zijknop los** blijf je alleen volume omlaag vasthouden. Laat alles los zodra de app het aangeeft. Zie je het Apple logo of het SOS-scherm, laat dan direct los.
6. **DFU bereikt** met USB-code `0x1227` bevestigt de modus. Het scherm blijft zwart. Finder kan dit ook herstelmodus noemen.

**Terug naar iOS** kan met kort volume omhoog, kort volume omlaag en daarna de zijknop vasthouden tot het Apple logo verschijnt. In de herstelmodus kun je ook **Herstart normaal** kiezen. Stoppen trekt een verstuurde herstart niet in.

## Als het niet lukt

- Meldt Terminal dat `build.sh` ontbreekt? Voer `ls` uit en controleer of je de map met het script hebt gekozen.
- Bekijk het **USB-logboek**. De codes `0x1280` tot en met `0x1283` wijzen op herstelmodus. Probeer bij herhaalde problemen een USB-A-naar-Lightning-datakabel, eventueel via een adapter.
- De app gebruikt het niet-publieke MobileDevice-framework. Apple kan dit wijzigen. De voorbereiding van een herstart vanuit herstelmodus schakelt automatisch opstarten in, ook als je daarna het aftellen stopt.
- Test de software zonder iPhone met `bash build.sh --test`. Meer uitleg staat in de [Engelse README](../README.md). Vermeld bij problemen je macOS-versie en foutcode. Laat serienummers en unieke toestelcodes weg.

## Licentie en disclaimer

[MIT-licentie](../LICENSE) · Copyright (c) 2026 Syntax-Influx-Source

DFU Assistent is een onafhankelijk project. Apple Inc. is er niet bij betrokken en beveelt de app niet aan. Apple biedt er geen ondersteuning voor.

Gebruik de app op eigen risico. Maak vooraf een reservekopie van je iPhone. Je krijgt geen garantie op de werking van de app of op het bereiken van de DFU-modus.

Voor zover de toepasselijke wetgeving dat toestaat, aanvaarden de auteurs en auteursrechthebbenden geen aansprakelijkheid voor gegevensverlies, schade aan het toestel, opstartproblemen of andere schade door het gebruik van de app.

Je vindt de volledige licentie in de app onder **DFU Assistent → MIT-licentie**.
