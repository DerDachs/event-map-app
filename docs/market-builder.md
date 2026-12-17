# Markt aus Lageplan erstellen

Admins laden einen Lageplan hoch – als Bild (PNG/JPG/WebP) oder PDF. Claude erkennt alle Stände mit
Kategorie und Position sowie Orientierungspunkte (Kirchen, Plätze, Kreuzungen).
Die Orientierungspunkte werden über die Google Geocoding API verortet, daraus
berechnet die App, wo der Plan auf der echten Karte liegt. Danach zeigt die
Besucherkarte jeden Stand als Icon.

## Ablauf in der App

Admin-Menü → **Markt aus Lageplan erstellen**

1. **Lageplan** – optional zuerst die **Webadresse des Marktes** eintragen und *Infos laden*: Beschreibung, Zeitraum, Öffnungszeiten, Eintritt, Veranstalter und passende Bilder werden übernommen (Bilder werden in den eigenen Storage kopiert). Dann Name, Ort (z. B. „Marienplatz, München“), Zeitraum, Bild wählen → *Mit KI analysieren* (1–3 Minuten).
2. **Stände prüfen**: Punkte auf dem Plan antippen = bearbeiten (Name, Kategorie, Beschreibung, Angebot, Aktion – alles, was Besucher sehen), gedrückt halten und ziehen = verschieben, freie Stelle antippen = Stand hinzufügen. Gelber Rand = unsicher erkannt.
   - *Standliste importieren*: Namen, Beschreibungen, Angebote und Aktionen aus einer Aussteller-/Standliste übernehmen – als eingefügter Text, Foto/PDF oder Webseite. Die Cloud Function `parseStandList` liest die Liste mit Claude, die App ordnet über Standnummer, dann Namen zu; nicht zugeordnete Einträge lassen sich von Hand einem Stand zuweisen. Gibt es auch in „Markt bearbeiten“.
3. **Auf Karte ausrichten**: Der Plan liegt halbtransparent über dem Satellitenbild.
   - *Punkt zuordnen*: Stelle auf dem Plan antippen, dann dieselbe Stelle auf der Karte. Zwei eigene Punkte ersetzen die automatischen. Der Plan wird dabei nur verschoben, gedreht und gleichmäßig skaliert – nie gestaucht oder geschert. Erst ab **vier gut verteilten** Punkten darf er leicht entzerrt werden (höchstens 1,6-fach gestreckt, höchstens 15° schief), sonst bleibt es bei der unverzerrten Lösung.
   - *Feinjustieren*: Plan als Ganzes in 1-m-, 1°- und 2-%-Schritten verschieben, drehen, vergrößern.
   - *Rückgängig* nimmt jeden Schritt zurück, *Zurücksetzen* kehrt zur automatischen Platzierung zurück.
   - Stände lassen sich auch hier antippen (bearbeiten) und auf der Karte ziehen; ihre Position auf dem Plan wandert mit.
   - Falsch erkannte Orientierungspunkte lassen sich per ✕ abwählen.
4. **Speichern**: legt Event, Stände und Kategorien in Firestore an.

## Einmalige Einrichtung

Voraussetzung: Firebase-Projekt im **Blaze-Tarif** (für Cloud Functions).

```bash
# Secrets für die Cloud Function
firebase functions:secrets:set ANTHROPIC_API_KEY          # Claude API Key
firebase functions:secrets:set GOOGLE_GEOCODING_API_KEY   # Google Cloud Key mit Geocoding API

cd functions && npm install && cd ..
firebase deploy --only functions,firestore:rules,storage
```

- Die Storage-Regeln lesen die Admin-Rolle aus Firestore. Beim ersten Deploy fragt Firebase, ob Storage auf Firestore zugreifen darf → bestätigen.
- Admin wird man über das Feld `role: "admin"` im eigenen Dokument in `profiles/{uid}` (in der Firebase-Konsole setzen).

## Plan lokal testen (ohne Firebase)

```bash
cd functions
ANTHROPIC_API_KEY=... GOOGLE_GEOCODING_API_KEY=... \
  npm run try-plan -- ./mein-plan.jpg "Marienplatz, München"
```

Gibt das erkannte JSON und die verorteten Orientierungspunkte aus.

### PDF-Pläne

Die App rendert die gewählte PDF-Seite zu einem Bild (Grundlage für Positionen, Prüfansicht und
Karten-Overlay) und lädt zusätzlich das Original-PDF hoch. Claude bekommt beides: aus dem PDF liest
es Beschriftungen und Legende exakt (auch von anderen Seiten), die Koordinaten kommen aus dem Bild.
Lokal: `PLAN_PDF=./plan.pdf PLAN_PDF_PAGE=1 npm run try-plan -- ./plan-seite1.jpg "Ort"`.

**Interaktive Pläne** (Web-Karten): Screenshot machen und als Bild hochladen.

## Webseite lokal testen

```bash
cd functions
ANTHROPIC_API_KEY=... npm run try-import -- https://www.example.org/weihnachtsmarkt
```

Seiten, die ihre Inhalte erst per JavaScript im Browser laden, liefern zu wenig Text – dann eine andere Unterseite des Marktes versuchen.

## So liest die KI den Plan

Ein einzelner Aufruf mit dem ganzen Bild verliert kleine bunte Kästchen: Das Bild wird intern
verkleinert, und es gibt keine Kontrolle. Deshalb läuft die Analyse in drei Schritten
(`functions/src/analyze.ts`):

1. **Überblick** (ganzer Plan, bei PDFs mit Original-PDF): Zeichenstil der Stände, Legende
   (Farbe/Symbol → Kategorie), Lage der Legende selbst, nummerierte Standliste, geschätzte
   Standanzahl und Standnummern-Bereich, Orientierungspunkte.
2. **Kacheln**: Das Bild wird mit sharp in überlappende Kacheln (je ca. 900 px, 15 % Überlappung)
   zerlegt und jede Kachel in hoher Auflösung gelesen – mit Legende und Zeichenstil aus Schritt 1.
   Ausdrücklich gelten auch unbeschriftete bunte Kästchen als Stände. Die Positionen werden zurück
   auf den Gesamtplan gerechnet und doppelt erkannte Stände aus den Überlappungen zusammengeführt
   (`tiles.ts`). Kacheln mit 30 oder mehr Ständen (dichte Marktplätze) werden automatisch noch
   einmal in vier Teile zerlegt und feiner gelesen.
3. **Prüfrunde** (pro Kachel): Die Kachel wird mit magentafarbenen Ringen um alle bisher gefundenen
   Stände noch einmal gezeigt; die KI meldet Kästchen ohne Ring (fehlend), Ringe ohne Kästchen
   (werden als „unsicher“ = gelber Rand markiert, nicht gelöscht) und verrutschte Ringe.

Danach: Legendenfelder werden verworfen, Namen kommen bei Bedarf aus der Standliste, und die App
zeigt Hinweise, wenn Standnummern fehlen („Standnummern ohne erkannten Stand: 12, 25“) oder deutlich
weniger Stände erkannt wurden als im Überblick gezählt.

**sharp ist optional:** Ist das Paket nicht installiert, liest die Funktion den Plan wie früher als
ein Bild (nur mit dem neuen Prompt, ohne Kacheln und Prüfrunde) und schreibt eine Warnung ins Log.
Aktivieren: `cd functions && npm install sharp`, `package.json` und `package-lock.json` committen.

Fehlersuche: `PLAN_DEBUG_DIR=./debug npm run try-plan -- ./plan.jpg "Ort"` schreibt Überblick,
Kachelbilder, Prüfbilder (mit Ringen) und alle Zwischenergebnisse als Dateien.

## Kosten

Eine Analyse besteht jetzt aus 1 Überblick plus je Kachel einem Lese- und einem Prüfaufruf (Claude
Opus 5.5; Lesen `effort: high`, Prüfen `medium`). Ein großer Plan hat etwa 6–9 Kacheln, dichte Kacheln kommen
mit je 4 Teilen dazu – also grob 15–30 Aufrufe statt einem. Die Kosten steigen entsprechend; gemessen ist das noch nicht – bitte mit einem
echten Plan nachprüfen. Stellschrauben: `review: false` (nur Kacheln), `targetEdge` in `planTiles`
(größere Kacheln = weniger Aufrufe). Dazu kommen bis zu 13 Geocoding-Anfragen. Fällt nur beim Anlegen
eines Marktes an.

## Technik

| Teil | Datei |
|---|---|
| Cloud Function `analyzeMarketPlan` (europe-west3) | `functions/src/index.ts` |
| Ablauf (Überblick, Kacheln, Prüfrunde), Prompts, Ausgabe-Schemas | `functions/src/analyze.ts`, `prompt.ts`, `schema.ts` |
| Kachel-Geometrie, Zusammenführen, Lücken in der Nummerierung | `functions/src/tiles.ts` (Tests: `tiles.test.ts`, `analyze.test.ts`) |
| Zuschneiden und Ringe zeichnen (sharp, optional) | `functions/src/imaging.ts` |
| Geocoding der Orientierungspunkte | `functions/src/geocode.ts` |
| Import von der Webseite (`importEventFromUrl`) | `functions/src/importEventFunction.ts`, `eventImport.ts`, `webpage.ts` |
| Umrechnung Plan → GPS (Ähnlichkeitstransformation, Affin nur bei ≥ 4 plausiblen Punkten, Ausreißer-Filter, Feinjustierung; gespeichert als `plan.transform`) | `lib/features/market_builder/services/georeference.dart` |
| Assistent (3 Schritte) | `lib/features/market_builder/screens/market_builder_screen.dart` |
| Speichern in Firestore | `lib/features/market_builder/services/market_builder_service.dart` |

Gespeichert wird im bestehenden Format: `stands/{id}`, `events/{id}.stands[]`
mit `location` und `category`, Kategorien in `category/{key}`. Zusätzlich hält
`events/{id}.plan` Bild, Passpunkte und Overlay-Lage, damit der Plan später
erneut bearbeitet oder in der Besucherkarte eingeblendet werden kann.
