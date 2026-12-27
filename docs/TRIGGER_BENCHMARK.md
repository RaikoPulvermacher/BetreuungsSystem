# MySQL-8.4 Trigger-Leistungsbenchmark / Trigger performance benchmark

**Durchführung / Execution:** 27.12.2026, 20:21:57–20:23:29 MEZ (CET, UTC+01:00), GitHub-Actions-Workflow [Trigger benchmark #1](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52159025369), [Original-Joblog](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52159025369/job/161287318676), [Messdaten-Artefakt](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52159025369/artifacts/17995486934). Letzte Messausgabe und abschließender Integritätstest um 20:23:26 MEZ. Ergebnis: **success**, nicht nur statische Bewertung.

**Anlass / Purpose:** Die Architekturentscheidung, Datenintegrität auf Datenbankebene zu erzwingen, wird anhand tatsächlicher Schreibzeiten geprüft. Nicht aus der absoluten Anzahl der Trigger auf die Performance schließen. / Measure the actual cost of enforcement rather than infer performance from trigger count.

## Versuch / Method

- Unveränderte Migrationen 001–025, auf zwei neuen isolierten Testschemas desselben MySQL-8.4.13-Diensts angewendet. Genau 170 Tabellen und 1.819 Feldcodes; beide zunächst vollständige Selbstprüfung `PASS 170 1819 0` (20:22:51 und 20:23:07 MEZ).
- Kontrollschema: nach dem identischen Aufbau ausschließlich alle 829 Trigger des isolierten Kontrollschemas entfernt. Versuchsschema: sämtliche 829 Trigger unverändert aktiv, einschließlich 510 standardisierten Schreibguards. Spalten- und Constraint-Metadaten beider Schemas identisch; native PK/FK/UNIQUE/CHECK-Regeln aktiv. Keine Änderungen an produktiven Datenbanken.
- Fiktive Stammdaten (Tabelle `clients`) mit einfachen Guards und Kontobuchungen (`client_ledger_entries`) mit zusätzlicher Berechtigungsprüfung; keine tatsächlichen Bank-/Klientendaten. Einzeloperationen je Autocommit; Stapel je ein Statement/eine Transaktion.
- Eine Warmlaufrunde und sieben Messrunden je Variante in wechselnder AB/BA-Reihenfolge. Server-Wanduhrzeit zwischen SQL-Zeitmarken derselben Sitzung, inkl. lokaler SQL-Abfragen/Roundtrips und Commit, nicht Prozessstart oder CPU-Zeit isoliert. Identische Datenmengen und Summen validiert. MySQL-Parameter: `innodb_flush_log_at_trx_commit=1`, `sync_binlog=1`, `log_bin=1`, Buffer Pool 128 MiB.
- Probe-Kontrollen zeigten tatsächliche Sicherheitsunterschiede. Keine Live-Lastprüfung, keine konkurrierenden Benutzer, keine vergleichbare Backend-Implementierung, kein Produktionsbenchmark. / Same native constraints and synthetic workloads; a shared CI host, no concurrent users, no equivalent application-level authorization implementation or production load test.

Reproduzierbarer [Benchmark-Code](https://github.com/RaikoPulvermacher/BetreuungsSystem/blob/8ca5ea2ccd4794911ee6f43c088affaf268650f0/benchmarks/mysql_trigger_benchmark.py) und [Workflow](https://github.com/RaikoPulvermacher/BetreuungsSystem/blob/8ca5ea2ccd4794911ee6f43c088affaf268650f0/.github/workflows/trigger-benchmark.yml) befinden sich im separaten Benchmark-Zweig. Der Hauptzweig wurde technisch nicht geändert.

## Ergebnisse / Results

Median aus sieben Messwiederholungen (ms pro gesamtem Workload). Differenz = mit Triggern minus ohne Trigger, Prozent relativ zum Kontrollschema. Range = Minimum–Maximum der sieben Runden. / Median elapsed milliseconds per workload, difference relative to unguarded. Range = min–max of seven runs.

| Vorgang / Workload | Mit / With (ms) | Ohne / Without (ms) | Delta (ms) | Delta % | Range mit / with | Range ohne / without |
| --- | ---: | ---: | ---: | ---: | --- | --- |
| 200 einzelne Stammdaten-INSERTs / single inserts | 105.153 | 117.529 | -12.376 | -10.53 | 93.097–117.05 | 89.526–192.388 |
| 200 einzelne Stammdaten-UPDATEs / single updates | 128.295 | 128.418 | -0.123 | -0.10 | 110.041–199.833 | 113.165–200.16 |
| 200 einzelne Stammdaten-DELETEs / single deletes | 118.741 | 122.912 | -4.171 | -3.39 | 103.932–186.84 | 104.156–184.182 |
| 2.000 Stammdaten-INSERTs als Stapel / batch insert | 14.712 | 11.806 | 2.906 | 24.61 | 13.408–15.395 | 10.624–13.034 |
| 2.000 Stammdaten-UPDATEs als Stapel / batch update | 17.879 | 15.363 | 2.516 | 16.38 | 17.284–27.602 | 14.684–32.208 |
| 2.000 Stammdaten-DELETEs als Stapel / batch delete | 12.394 | 10.288 | 2.106 | 20.47 | 12.244–12.75 | 9.696–10.797 |
| 200 einzelne Kontobuchungen / single ledger inserts | 142.968 | 127.733 | 15.235 | 11.93 | 132.171–215.819 | 111.6–194.875 |
| 2.000 Kontobuchungen als Stapel / batch ledger insert | 127.171 | 68.249 | 58.922 | 86.33 | 117.216–172.161 | 63.292–90.303 |
| 50 lesende Summenabfragen / read aggregates | 117.866 | 110.962 | 6.904 | 6.22 | 50.209–215.371 | 51.503–177.727 |

### Unveränderte Messwerte / Raw elapsed samples

Messwerte in Millisekunden, Runden 1–7 (Warmlauf 0 separat). / Milliseconds, measured rounds 1–7 (warmup 0 separately).

| Workload | Variante / Arm | Warmlauf / Warmup | Runde 1 | 2 | 3 | 4 | 5 | 6 | 7 |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| client_single_insert | guarded | 112.247 | 100.852 | 117.050 | 108.857 | 93.097 | 96.377 | 105.153 | 107.412 |
| client_single_insert | unguarded | 173.644 | 99.732 | 127.826 | 118.217 | 117.529 | 192.388 | 114.039 | 89.526 |
| client_single_update | guarded | 118.335 | 136.151 | 133.078 | 110.428 | 128.295 | 199.833 | 127.762 | 110.041 |
| client_single_update | unguarded | 132.936 | 139.634 | 129.268 | 200.160 | 117.735 | 127.906 | 113.165 | 128.418 |
| client_single_delete | guarded | 118.147 | 118.741 | 106.964 | 107.995 | 103.932 | 119.499 | 186.840 | 120.439 |
| client_single_delete | unguarded | 118.590 | 184.182 | 122.912 | 124.818 | 119.803 | 104.156 | 183.022 | 105.067 |
| client_batch_insert | guarded | 19.268 | 14.720 | 14.598 | 15.395 | 15.265 | 14.712 | 13.408 | 14.514 |
| client_batch_insert | unguarded | 15.886 | 11.806 | 12.213 | 11.454 | 11.511 | 12.432 | 13.034 | 10.624 |
| client_batch_update | guarded | 17.771 | 17.385 | 27.602 | 17.806 | 23.744 | 17.284 | 17.879 | 17.964 |
| client_batch_update | unguarded | 15.045 | 14.974 | 15.534 | 15.363 | 14.976 | 32.208 | 14.684 | 24.214 |
| client_batch_delete | guarded | 12.796 | 12.425 | 12.534 | 12.250 | 12.750 | 12.393 | 12.394 | 12.244 |
| client_batch_delete | unguarded | 10.024 | 10.579 | 10.288 | 10.277 | 10.797 | 10.663 | 9.696 | 10.069 |
| ledger_single_insert | guarded | 151.748 | 213.349 | 133.995 | 215.819 | 132.171 | 146.032 | 136.524 | 142.968 |
| ledger_single_insert | unguarded | 141.790 | 134.527 | 128.751 | 127.599 | 127.733 | 111.600 | 124.124 | 194.875 |
| ledger_batch_insert | guarded | 169.057 | 127.171 | 117.216 | 123.806 | 172.161 | 126.763 | 137.379 | 151.034 |
| ledger_batch_insert | unguarded | 103.367 | 78.617 | 63.292 | 76.136 | 68.249 | 63.808 | 90.303 | 67.891 |
| ledger_read_50 | guarded | 30.739 | 50.209 | 80.234 | 92.320 | 117.866 | 138.887 | 215.371 | 183.801 |
| ledger_read_50 | unguarded | 29.060 | 51.503 | 73.602 | 95.381 | 110.962 | 135.703 | 157.111 | 177.727 |

## Schutzwirkung / Security impact

20:23:10 MEZ – absichtliche Negativtests im isolierten Versuch.

- `BS-M001-T004-V000-E001: integrity checks disabled`: Versuch eines Schreibvorgangs bei deaktivierten Fremdschlüsselprüfungen durch Trigger wirksam abgelehnt. Das Kontrollschema ließ den Versuch zu, danach explizit rollback.
- `PROFILE_WRITE_FORBIDDEN`: Kontobuchung durch fiktive Mitgliedschaft ohne Recht `finance.ledger.write` durch Trigger abgelehnt. Kontrollschema ließ den Versuch ohne diese zusätzliche Datenbankprüfung zu, danach rollback.
- Beide Testdatensätze nicht gespeichert. Kein Fehler der eigentlichen Benchmark-Ausführung. 20:23:26 MEZ – endgültige Tiefenprüfung des unveränderten geschützten Schemas: `PASS 170 1819 0`.

/ The guarded schema rejected both deliberate unauthorized/unsafe operations; the no-trigger baseline accepted them and rolled them back. Negative tests confirm why baseline is NOT functionally or security equivalent. Final guarded deep check passed.

## Interpretation und Grenzen / Interpretation and limitations

- Einzelne einfache Stammdatenoperationen: keine klare systematische Verlangsamung in diesem Lauf; überlappende Messbereiche. Aus schnellerem Median darf keine tatsächliche Beschleunigung durch Trigger abgeleitet werden. / No clear slowdown on individual client operations; overlapping ranges, no proof triggers accelerate writes.
- Stapel mit 2.000 einfachen Stammdatensätzen: +2.106 bis +2.906 ms je Stapel (rund 1–1.5 Mikrosekunden je Datensatz). Absolute und relative Werte gemeinsam beurteilen.
- Stapel mit 2.000 Kontobuchungen: +58.922 ms insgesamt (rund 29.5 Mikrosekunden pro Buchung); zusätzliche fachliche Berechtigungsprüfung. Ein Backend mit äquivalenter Prüfung wurde nicht gemessen; der Vergleich ohne Trigger ist ein bewusst ungeschützter Referenzwert, keine gleichwertige Architektur.
- Lesen: große Messstreuung und überlappende Ranges; Schreibtrigger laufen nicht bei reiner SELECT-Abfrage. Keine belastbare Aussage über generellen Lese-Overhead.
- Weder eine pauschale Behauptung, 829 Trigger seien zu viel, noch eine pauschale Behauptung, sie hätten keinen Aufwand, ist durch diesen Test gerechtfertigt. Weitere Last-/Parallelitätsmessungen und ein Vergleich mit gleichwertigen Prüfregeln in anderer Architektur sind offen.

English: Localized cost of actual guard and domain checks is measured. Simple single-row operations are noisy; batch cost is measurable. In the 2,000-entry ledger insert the protected arm costs ~59 ms more all together. The bypassed checks are not free in a secure alternative. No conclusion on production capacity or comparison against other products.
