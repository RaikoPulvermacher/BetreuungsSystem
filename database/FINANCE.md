# Finanzmodul / Financial module

[Aktueller Gesamtstand / Current project status](../docs/PROJEKTSTATUS.md). Migrations- und Testzahlen in dieser Fachbeschreibung bezeichnen historische Meilensteine, soweit nicht ausdrücklich als aktuell gekennzeichnet. / Migration and test counts in this domain document refer to historical milestones unless explicitly marked current.

**Status:** Datenbankgrundlage – Phase 2, nicht produktiv / Database foundation – Phase 2, not production-ready.

## Deutsch

F3 ist ein regulärer Bestandteil des Betreutenportals, nicht bloß eine optionale App-Erweiterung. Die tatsächliche Nutzung bleibt fallbezogen freischaltbar. Migration 003 ergänzt drei Tabellen:
- `financial_snapshots`: freigegebene, datierte Finanzübersicht mit Quelle, optionalem Kontostand und verfügbarem Betrag.
- `funds_requests`: unveränderliche Geldanfrage, Betrag in Cent (zunächst nur EUR), Begründung und optional gewünschtes Datum.
- `funds_request_events`: unveränderliche Statushistorie.

Die Prozeduren `submit_funds_request` und `transition_funds_request` prüfen fallbezogene Schreib-/Entscheidungsrechte, protokollieren Änderungen atomar und schützen gegen veraltete Statusentscheidungen. Die Referenz auf eine authentifizierte Mitgliedschaft muss später vom Backend stammen, nicht aus einem frei wählbaren Feld der App.

```mermaid
flowchart TD
    A["Eingereicht / Submitted"] --> B["In Prüfung / Under review"]
    B --> C["Rückfrage / Inquiry"]
    C --> B
    B --> D["Genehmigt / Approved"]
    B --> E["Abgelehnt / Rejected"]
    D --> F["Auszahlung bestätigt / Payment confirmed"]
    A --> G["Zurückgezogen / Withdrawn"]
    B --> G
    C --> G
```

Der Status Auszahlung bestätigt ist eine dokumentierte Büroentscheidung, keine Banktransaktion. Automatische Überweisungen, Bankanbindung, Teilzahlungen, Korrekturen von Fehlentscheidungen, Leseberechtigungen und geschützte Veröffentlichungsprozedur für Finanzübersichten sind noch nicht implementiert. Die API muss Finanzübersichten auf freigegebene Daten beschränken und Quelle/Stichtag anzeigen. Statusmeldungen werden nicht automatisch durch ein LLM verändert.

## English

F3 is a core client-portal feature, not merely an optional app extension. Access remains explicitly enabled per case. Migration 003 adds three tables:
- `financial_snapshots`: dated and released financial overview including source, optional balance and available amount.
- `funds_requests`: immutable amount-in-minor-units request (EUR only initially), reason and optional requested date.
- `funds_request_events`: immutable status history.

The `submit_funds_request` and `transition_funds_request` procedures check case-specific request/decision permissions, audit changes atomically and protect against stale status decisions. The authenticated membership must be supplied by the future backend, not an arbitrary app field.

Payment confirmation is a recorded office decision, not a bank transaction. Automatic transfers, bank connectivity, partial payments, correction of wrong decisions, read authorization and secure publishing of financial snapshots are not yet implemented. The API must restrict financial overview reads to released data and display source/as-of time. An LLM does not automatically alter statuses.

## Installation / Tests

Apply / anwenden: `database/migrations/003_financial_requests.sql` after 001 and 002. Integration test / Integrationstest: `tests/mysql/test_finance.py`, fresh test DB / frische Test-DB. No real data / keine Echtdaten.

**Testergebnis / Test result:** [GitHub MySQL-Integration 51054896932](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51054896932) erfolgreich / passed. Migration 003 und Finanztests ausgeführt / Migration 003 and financial tests executed.
