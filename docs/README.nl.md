# DFU Assistent

[English](../README.md) · [Nederlands](README.nl.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Français](README.fr.md) · [MIT-licentie](../LICENSE)

**DFU Assistent helpt je een iPhone 8 of nieuwer in DFU-modus te zetten.** De Mac regelt de herstart vanuit de herstelmodus. De app laat zien en horen wanneer je de zijknop en volume omlaag moet indrukken en loslaten. Daarna controleert hij via USB of de iPhone in DFU staat.

[Zelf compileren](#zelf-compileren) · [De app gebruiken](#de-app-gebruiken) · [Ondersteunde iPhones](#ondersteunde-iphones) · [Als het niet lukt](#als-het-niet-lukt)

> [!IMPORTANT]
> Maak eerst een reservekopie. Je hebt werkende knoppen nodig. DFU Assistent wist geen gegevens en installeert geen firmware. **‘Herstel’ in Finder wist de iPhone.** Sluit die melding tijdens de procedure. [Uitleg van Apple](https://support.apple.com/nl-nl/118106).

## Benodigdheden

Je hebt macOS 14 of nieuwer nodig. De kant-en-klare versie voor `arm64` is voor Macs met Apple silicon. De Intel-versie is niet getest. Gebruik een Lightning- of USB-C-datakabel die bij je iPhone past.

Voor zelf compileren volstaan recente [Command Line Tools van Apple](https://developer.apple.com/documentation/xcode/installing-the-command-line-tools/) met Swift 5.9 of nieuwer. Je hebt geen Homebrew, betaald ontwikkelaarsaccount of extra pakketten nodig.

## Zelf compileren

1. Kies op GitHub **Code → Download ZIP**. Dubbelklik in Finder op het ZIP-bestand om het uit te pakken. Staat het project al in GitHub Desktop? Selecteer **DFU-Assistent** en open de projectmap in Finder.
2. Open **Terminal** via Spotlight. Voer onderstaand commando uit als je de ontwikkelhulpmiddelen nog niet hebt. Rond de installatie af voordat je verdergaat.

   ```bash
   xcode-select --install
   ```

3. Typ `cd` en één spatie. Sleep de uitgepakte map waar `build.sh` in staat vanuit Finder naar Terminal. Druk op Return. Controleer met `ls` of je `build.sh`, `Sources` en `Resources` ziet.
4. Compileer de app. Wacht tot je `Ready at` ziet.

   ```bash
   bash build.sh
   ```

5. Open de app vanuit hetzelfde Terminal-venster.

   ```bash
   open "build/DFU Assistent.app"
   ```

De app staat nu in de map **build**. Je kunt hem naar **Apps** slepen. Het script voert eerst de tests uit en ondertekent de app lokaal. Je hoeft geen iPhone aan te sluiten om te compileren of het voorbeeld te bekijken.

De downloadbare app heeft geen Apple-notarisatie. Als macOS hem blokkeert, kun je de broncode bekijken en zelf compileren. Zie [Apple over gedownloade apps](https://support.apple.com/nl-nl/102445).

## De app gebruiken

1. Kies via het wereldbolletje **Nederlands**. De app onthoudt dit. Klik op **Bekijk voorbeeld** en laat je iPhone liggen. Het voorbeeld verstuurt geen opdrachten.
2. Sluit één iPhone aan en laat de kabel zitten. Wacht tot een eventuele update of herstelactie klaar is. Kies hieronder wat je ziet.

   - **Normale modus** — Ontgrendel de iPhone en bevestig zo nodig **Vertrouw** op beide apparaten. Klik indien nodig op **Controleer opnieuw**. Controleer het model en klik op **Herstart naar herstelmodus**. Druk nog geen knoppen in. Wacht tot de app de herstelmodus herkent.
   - **Herstelmodus** — Staat het kabeltje met de computer al in beeld? Je kunt hier beginnen. Sluit de melding in Finder zonder te herstellen en ga door naar stap 3.
   - **DFU bereikt** met `0x1227` — Laat de knoppen los. Je bent al klaar.

3. Leg je vingers op de zijknop en volume omlaag. Op de iPhone Duo is dat de volumeknop bovenop die het verst van de zijknop zit. Klik op **Start aftellen**. Wacht vijf seconden en druk beide knoppen tegelijk in als ze groen oplichten. Houd ze vast tijdens de herstart.
4. Bij **Laat de zijknop los** blijf je alleen volume omlaag vasthouden. Laat alles los zodra de app het aangeeft. Zie je het Apple-logo of het SOS-scherm, laat dan direct los.
5. **DFU bereikt** met USB-code `0x1227` bevestigt de modus. Het scherm blijft zwart. Finder kan dit ook herstelmodus noemen.

**Terug naar iOS** kan met kort volume omhoog, kort volume omlaag en daarna de zijknop vasthouden tot het Apple-logo verschijnt. In de herstelmodus kun je ook **Herstart normaal** kiezen. Stoppen trekt een verstuurde herstart niet in.

![Het voorbeeld laat zien welke twee knoppen je tegelijk vasthoudt](images/preview-nl.png)

## Ondersteunde iPhones

Versie **1.2.0** herkent de iPhone 8, 8 Plus, X, XR, XS, XS Max, SE (2020 en 2022), alle modellen uit de series 11 tot en met 17 (inclusief 16e en 17e), de iPhone Air, 18 Pro, 18 Pro Max en Duo. De thuisknop speelt geen rol. De eerste SE, de iPhone 7 en oudere modellen vallen buiten deze groep.

De tests simuleren [45 hardwarevarianten van 40 modellen](../Sources/IPhoneModel.swift). De oorspronkelijke procedure is op een echte iPhone 12 gelukt. De timing is op de andere modellen nog niet bevestigd.

## Als het niet lukt

- Meldt Terminal dat `build.sh` ontbreekt? Voer `ls` uit en controleer of je de map met het script hebt gekozen.
- Controleer het **USB-logboek**. De codes `0x1280` tot en met `0x1283` wijzen op herstelmodus. Probeer een andere datakabel of USB-poort. Bij een iPhone met Lightning kun je ook een USB-A-naar-Lightning-kabel met adapter proberen.
- De app gebruikt het niet-publieke MobileDevice-framework. Apple kan dit wijzigen. De voorbereiding van een herstart vanuit herstelmodus schakelt automatisch opstarten in, ook als je daarna het aftellen stopt.
- Test de software zonder iPhone met `bash build.sh --test`. Meer uitleg staat in de [Engelse README](../README.md). Vermeld bij problemen je macOS-versie en foutcode. Laat serienummers en unieke toestelcodes weg.

## Licentie en disclaimer

[MIT-licentie](../LICENSE) · Copyright (c) 2026 Syntax-Influx-Source

DFU Assistent is een onafhankelijk project. Apple Inc. is er niet bij betrokken en beveelt de app niet aan. Apple biedt er geen ondersteuning voor.

Gebruik de app op eigen risico. Maak vooraf een reservekopie van je iPhone. Je krijgt geen garantie op de werking van de app of op het bereiken van de DFU-modus.

Voor zover de toepasselijke wetgeving dat toestaat, aanvaarden de auteurs en auteursrechthebbenden geen aansprakelijkheid voor gegevensverlies, schade aan het toestel, opstartproblemen of andere schade door het gebruik van de app.

Je vindt de volledige licentie in de app onder **DFU Assistent → MIT-licentie**.
