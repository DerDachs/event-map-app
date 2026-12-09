# Version 1.1.0 – „Marktplatz“

Build: **20261208.14** (Commit `5438caf`, PR #29). Vorher geplant war .13 – .14 enthält zusätzlich Team-Standort,
Navigation zum Stand, Einladung per Link, Bilder im Vollbild und die Anmelde-Korrektur.

## Neuerungen (App Store, Deutsch) – max. 4.000 Zeichen, hier 823

```
Market Mate sieht neu aus – und dein Team findet sich auf dem Markt.

• Freunde auf der Karte: Teile deinen Standort mit deinem Team und sieh, wo die anderen gerade sind. Freiwillig, nur solange die App offen ist, und nach spätestens 4 Stunden wieder aus.
• Hinführen: Tipp auf einen Stand oder einen Freund – ein Pfeil zeigt dir Richtung und Entfernung.
• Freunde einladen: Schick dein Team als persönlichen Link über iMessage, WhatsApp & Co. Ein Tipp, und sie sind dabei.
• Die Karte ist jetzt der Markt: Suche, Kategorien und alle Stände auf einen Blick – mit Öffnungsstatus.
• Stände mit Angebot, Aktionen und Herz für deine Favoriten. Bilder lassen sich groß ansehen.
• Neue Startseite, neue Profilbilder im winterlichen Marktlook und eine kurze Einführung.
• Anmeldung zuverlässiger, dazu viele kleine Verbesserungen.
```

## What’s New (App Store, English)

```
Market Mate has a fresh look – and your team finds each other at the market.

• Friends on the map: share your location with your team and see where everyone is. Optional, only while the app is open, and off again after 4 hours at the latest.
• Take me there: tap a stall or a friend – an arrow shows you the direction and distance.
• Invite friends: send your team as a personal link via iMessage, WhatsApp and more. One tap and they’re in.
• The map is now the market: search, categories and every stall at a glance – with opening status.
• Stalls with their offer, specials and a heart for your favourites. Pictures open full screen.
• New start page, new winter-market profile pictures and a short intro.
• More reliable sign-in, plus lots of small improvements.
```

## Werbetext (ohne Prüfung änderbar)

DE (max. 170):
```
Neu: Sieh deine Freunde auf der Marktkarte und lass dich zum nächsten Glühweinstand führen. Einladen per Link – ein Tipp und alle sind dabei.
```

EN (max. 170):
```
New: see your friends on the market map and let the app take you to the next mulled-wine stall. Invite by link – one tap and everyone’s in.
```

## Screenshots

Gerendert (Workflow „App-Store-Screenshots“) in `docs/app-store/screenshots/<Format>/<de|en>/`:
01 Startseite, 03 Marktinfos, **04 Team (mit „Standort mit dem Team teilen“ und „Freunde einladen“)**, 05 Saisons,
06 Stand-Details (jetzt mit „Hinführen“), **07 Team auf der Karte mit Weg zu Jonas (neu)**.

02 Karte bleibt ein echter iPhone-Screenshot (siehe `docs/app-store/screenshots-nativ.md`).

Reihenfolge im Store: 01 · 07 · 02 · 06 · 04 · 03 · 05 – Team-Feature gleich als zweites Bild.

## Vor dem Einreichen

- [ ] Build 20261208.14 in App Store Connect der Version 1.1.0 zuordnen (statt .13)
- [ ] „Neuerungen“ DE/EN einfügen, Beschreibung aus `app-store-texte.md` aktualisieren
- [ ] Screenshots 01, 03–07 hochladen (04, 06, 07 neu), 02 neu aufnehmen
- [ ] Review-Notizen aus `app-store-texte.md` übernehmen (Team-Link und Standort ergänzt)
- [ ] Beispielmarkt „Lichterdorf Musterstadt“ läuft (Admin → Beispielmarkt anlegen, Daten aktuell)
- [ ] App-Datenschutz: **Genauer Standort** ergänzen (siehe Tabelle in `app-store-texte.md`)

## Testen auf TestFlight (Checkliste)

Erledigt mit den Builds .9 bis .13.

- [ ] Erster Start nach dem Update zeigt die drei Einführungskarten; „Überspringen“ und „Los geht’s“ führen weiter
- [ ] Startseite: Begrüßung mit Vorname, Suche „Lichter“ findet den Beispielmarkt, Leeren-Knopf setzt zurück
- [ ] Markt öffnen → „Zur Marktkarte“ unten → Karte im Vollbild, Zurück-Pfeil oben links
- [ ] Unten: Marktname, Status („Geöffnet · bis …“), Knöpfe „Infos“ und „Team“
- [ ] Suche „Crêpes“ und Kategorie-Chips filtern Karte und Liste
- [ ] Stand antippen (Marker und Liste) → Detail-Sheet mit Angebot/Aktion, Herz, „Als Treffpunkt kopieren“
- [ ] Lageplan ein/aus und „Ganzer Markt“ funktionieren, liegen über dem Sheet
- [ ] Team gründen / mit Code beitreten (Sheet über der Tastatur), Einladung kopieren, Code erneuern (nur Gründer)
- [ ] Englisch in den Einstellungen umstellen und Stichproben prüfen
- [ ] iPhone SE / große Schrift: nichts abgeschnitten
