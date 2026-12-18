# Monetarisierung (Grundlage, standardmäßig aus)

Standbetreiber sollen später Hervorhebungen und Gutscheine buchen können. Die App enthält nur die Basis:

- Firestore: `vendors`, `promotions` (Status `active` wird gelesen, Schreiben nur Admin), `config/features`.
- Schalter: `config/features.promotions == true` oder `--dart-define=PROMOTIONS=true`. Sonst wird nichts angezeigt.
- Anzeige im Stand-Detail als klar gekennzeichnete „Anzeige“ mit optionalem Gutscheincode.
- Auswahl: Gutscheine vor Hervorhebungen, dann das früheste Ablaufdatum.

Noch offen und vor dem Livegang zu klären (nicht geprüft): Bezahlung außerhalb der App (Rechnung) vs. In-App-Kauf
nach App-Store-Regeln, Kennzeichnungspflicht für Werbung, Datenschutzerklärung, Vertragsmuster für Betreiber.
