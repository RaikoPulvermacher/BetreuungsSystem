# KI-API / LLM API — Auskunftsassistent / Status assistant

[Aktueller Gesamtstand / Current project status](../docs/PROJEKTSTATUS.md). Migrations- und Testzahlen in dieser Fachbeschreibung bezeichnen historische Meilensteine, soweit nicht ausdrücklich als aktuell gekennzeichnet. / Migration and test counts in this domain document refer to historical milestones unless explicitly marked current.

**Status:** Architektur und Schnittstellenentwurf für Phase 3 / Architecture and interface proposal for phase 3. Noch keine LLM-Anbindung, keine externen Datentransfers / No LLM integration or external data transfers yet.

## Deutsch

Das Betreuungsbüro soll Routinefragen automatisch beantworten lassen können. Die **FastAPI-Anwendungs-API** liefert nach Anmeldung und Fallberechtigungsprüfung verbindliche, freigegebene Daten. Eine getrennte optionale **LLM-Anbindung** formuliert diese Auskünfte verständlich auf Deutsch oder Englisch. Das LLM ist keine Datenbank, kein Berechtigungssystem und keine Entscheidungsinstanz.

```mermaid
flowchart TD
    U["Portal / App"] --> B["FastAPI: Auth + Fallrecht / Auth + case access"]
    B --> D["MySQL: freigegebene Auskünfte / Released facts"]
    D --> R["Regelbasierte Antwort / Deterministic answer"]
    R --> P{"KI aktiviert und zulässig? / AI enabled and permitted?"}
    P -- Nein / No --> O["Auskunft / Answer"]
    P -- Ja / Yes --> L["Minimierter Kontext / Minimized context"]
    L --> M["LLM-Adapter / LLM adapter"]
    M --> V["Antwort prüfen / Validate response"]
    V --> O
    V -- Keine verlässliche Antwort / Unreliable --> R
    O --> H["Bei Rückfrage ans Büro / Escalate to office"]
```

### Geplante Anwendungs-API (Entwurf)
| Methode | Pfad | Zweck / Purpose |
| --- | --- | --- |
| GET | /v1/cases/{case_id}/applications/{application_id}/status | Freigegebener Antragsstatus / Released application status |
| GET | /v1/cases/{case_id}/finance/overview | Freigegebene Finanzübersicht / Released financial overview |
| GET | /v1/cases/{case_id}/funds-requests | Eigene Geldanfragen / Authorized funds requests |
| POST | /v1/cases/{case_id}/funds-requests | Geldanfrage erfassen / Submit funds request |
| POST | /v1/cases/{case_id}/funds-requests/{request_id}/status | Büroentscheidung dokumentieren / Record office decision (separate permission) |
| POST | /v1/cases/{case_id}/assistant/query | Autorisierte Statusfrage / Authorized status query |
| POST | /v1/cases/{case_id}/messages | Rückfrage ans Büro / Escalation to office |

Die Auskunft enthält nach Möglichkeit Status, bestätigten Zeitpunkt und Quelle. Es muss immer einen regelbasierten Fallback ohne KI geben. Fehlende Informationen werden als unbekannt bezeichnet, keine Zahlungen oder Zusagen erfunden. Der Assistent erhält nur die für diese Anfrage freigegebenen, minimierten Fakten, keinen direkten SQL- oder Schreibzugriff. Geldentscheidungen, Banktransaktionen, Antragseinreichungen und Rechteänderungen werden nicht vom LLM ausgeführt.

Ein lokales LLM oder ein geeigneter externer Dienst kann über einen serverseitigen Adapter angeschlossen werden. Anbieter, Datenverarbeitung und Freigabe müssen vor Aktivierung gemeinsam geprüft werden. Keine echten Betreuungsdaten oder API-Schlüssel im Repository; keine Übertragung vertraulicher Daten an einen externen Anbieter ohne gesondert geklärte Zulässigkeit und Konfiguration. KI standardmäßig deaktiviert. Antworten auf Deutsch/Englisch, Eingabe- und Prompt-Injection-Schutz, Zugriffstests, Protokollierung möglichst ohne sensible Inhalte.

## English

The office should be able to automate routine information requests. The **FastAPI application API** returns authoritative, released facts after authentication and case-specific authorization. A separate optional **LLM integration** phrases these answers in German or English. The model is not a database, authorization system, or decision maker.

The draft endpoints are listed above. Answers should include status, verified timestamp and source where available. Always provide a deterministic non-AI fallback. Missing information is reported as unknown, never fabricated. The assistant receives only minimized authorized facts for the query, with no direct SQL or write access. Funds decisions, bank transfers, application submissions and permission changes are not executed by the LLM.

A locally hosted model or suitable external provider can be connected through a server-side adapter. Provider, data processing and approval must be reviewed before activation. Never store real client data or API keys in the repository; no external transfer of confidential data without separately established authorization/configuration. AI is disabled by default. German/English responses, input and prompt-injection safeguards, access testing and minimal sensitive audit content are required.

## Abnahme / Acceptance

- Fiktive Statusdaten im autorisierten Fall korrekt wiedergegeben / Fictional authorized status values reported correctly.
- Fremde Fälle verweigert, keine Daten aus fremden Fällen im Modellkontext / Other cases denied; no cross-case data enters model context.
- Unbekannter Status bleibt unbekannt; LLM-Ausfall nutzt regelbasierten Fallback / Unknown stays unknown; LLM failure uses deterministic fallback.
- Kein KI-Schreibzugriff, keine automatische Genehmigung oder Auszahlung / No AI write access, automatic approval or disbursement.
