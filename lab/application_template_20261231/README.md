# Anwendungsschablone / Application template — 31.12.2026

## Deutsch

Dieses ausführbare Labor nutzt die originale Arena-Sicherheitslogik aus
`../arena_security_20261231`. Lokaler Python-Aufruf und HTTP verwenden denselben
Service (kein duplizierter Berechtigungspfad). Das Labor läuft mit fiktiven Daten im
Arbeitsspeicher; Neustart setzt sie zurück. Kein direkter SQL-Zugriff, kein echter
Dongle, keine Produktivauthentifizierung. Der Laborcode ermöglicht absichtlich
die Auswahl einer Testrolle. Er ist kein Login für echte Nutzer.

Python 3.12:

```bash
python -m pip install -r requirements.txt
python run.py demo
python -m unittest discover -s tests -v
python run.py serve
```

Browser: http://127.0.0.1:8765/ ; Laborcode aus Terminal verwenden. Erst als
Betreuter lesen/antragen, als Büro prüfen, dann als Betreuer Freigabe anfordern
und getrennt bestätigen. Bei Rollenwechsel Laborcode erneut eingeben. Keine
echten Daten eingeben. Das UI bietet eine Referenz für APP-P01–P06, implementiert
aber nicht deren vollständigen Umfang. Der Server bindet ausschließlich an Loopback.

### Arena v2 – integrierte Module

Seit 31.12.2026: Finanz-/Formular-Metadaten, Büroübersicht und QR-Lesefreigabe
sind in derselben Service-/HTTP-Schicht verfügbar. Für QR: als betreute Person
Einwilligung und Antrag erstellen, als Büro genau einmal genehmigen, als
betreute Person die opake Referenz genau einmal einlösen oder widerrufen.
Gerätebeweis simuliert, kein QR-Bild. Ausführbarer lokaler und HTTP-Test; kein
SQL-Schreibadapter. Original-ZIP und Gegenprüfung siehe
[Übergabe](../../docs/UEBERGABE_20261231.md). Alle alten Labortests bleiben erhalten.

### Optionale KI unabhängig vom Anwendungszugriff

Standard `rules`: keine KI-Kosten/Modellverbindung. `off`: keine Assistenz.
Bei `local` oder `openai` muss die Betreiberin explizit Netzwerkzugriff
freigeben und einen Modellnamen setzen. Nur ein festes generisches Thema wird
übermittelt, keine Falldaten, Notizen, Identitäten oder Schreibrechte.
Kein automatischer Wechsel zu kostenpflichtigem Anbieter.

Beispiel Ollama / LM Studio (Bash, Modellnamen an eigene Installation anpassen):

```bash
export BS_AI_MODE=local BS_AI_ALLOW_NETWORK=1
export BS_AI_MODEL='your-installed-model'
export BS_LOCAL_AI_URL=http://127.0.0.1:11434/v1
# LM Studio: http://127.0.0.1:1234/v1
python run.py local --topic finance
```

OpenAI: `BS_AI_MODE=openai`, `BS_AI_ALLOW_NETWORK=1`, `BS_AI_MODEL`
und `OPENAI_API_KEY` aus sicherer lokaler Umgebung. Nie Schlüssel im Repo.
`python run.py local --topic finance` oder `python run.py serve` und dann
Assistenz explizit anfordern. OpenAI API wird separat abgerechnet; kein echter
API-Aufruf bei der Gegenprüfung. `demo` ignoriert Provider-Konfiguration und nutzt
ausschließlich Regeln. `store:false` ist keine umfassende Datenschutzgarantie.

## English

Executable synthetic lab using the original Arena security logic. Direct
Python calls and loopback HTTP share one service. Only fictional in-memory
records, no SQL write adapter, real identity provider, physical dongle or
production approval. Restart resets state; the laboratory access code permits
test-role selection intentionally.

Run the commands above. On the web interface use the terminal lab code to
select client, office or guardian; submit, review, request and explicitly
confirm a simulated write release. AI modes are off, offline rules (default),
loopback model (Ollama/LM Studio) and explicitly opted-in OpenAI Responses API.
Only fixed generic topics cross the provider boundary. No automatic paid
fallback; never place API keys or real records in this lab. The external
provider contracts were tested with fake responses, not live API calls.
Arena v2 integration: finance/form metadata, office overview and a single-grant
QR read-release flow share the service. Explicit fictional consent, office
approval, single redemption, consent revocation; no actual QR image or device
possession proof. See [standalone handover](../../docs/UEBERGABE_20261231.md).
See [project evidence and roadmap](../../docs/ANWENDUNGSSCHABLONE_20261231.md).
