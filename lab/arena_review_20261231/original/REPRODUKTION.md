# Reproduktionsanleitung – BetreuungsSystem Arena Review 2026-12-31

## 1. Zweck und Sicherheitsgrenze

Diese Anleitung beschreibt, wie die **isolierten Labornachweise** des Commits `f2c705133ec91236bcebfe9b233b92056f4669e1` nachvollzogen werden können. Sie ist keine Produktivinstallation, keine produktive Sicherheitsabnahme und keine Hardware- oder Rechtsabnahme. Verwenden Sie ausschließlich synthetische Daten und eine eigene Wegwerf-Umgebung.

**Wichtig:** Nicht jede Datei in diesem Paket ist vollständig portabel. Die beiden In-Memory-Prototypen lassen sich über `BS_SECURITY_LAB` aus dem Paket starten. Die SQL-Harnesses enthalten dagegen weiterhin absolute Sandbox-Pfade, lokale Host-/Port-Annahmen und teilweise `root` mit leerem Passwort in einer frisch initialisierten Testinstanz. Diese Annahmen müssen vor einer Reproduktion auf einer anderen Maschine bewusst angepasst werden. Richten Sie sie niemals auf eine Produktivdatenbank oder API.

## 2. Getestete Umgebung

| Komponente | Getesteter Stand |
|---|---|
| Betriebssystem/Architektur | Linux, x86_64, isolierte Review-Sandbox |
| Python | 3.13.18 |
| MySQL Server/Client | **8.4.13**, Distribution `mysql-8.4.13.1-linux-glibc2.28-x86_64-minimal` |
| Python-Pakete | `pymysql==1.2.4`, `psutil==7.2.2`, `cryptography==50.0.0`, `pypdf==6.21.4`, `PyYAML==6.0.5` |
| Datenbank-Endpunkt | nur `127.0.0.1:3308` in der isolierten Instanz |
| Testdaten | synthetische UUIDs, fiktive Namen/Werte und zufällige lokale Testkonten |
| Harness-Speicherwächter | current-main: mindestens 180 MiB verfügbar; dynamischer Prototyp: mindestens 300 MiB |

Die Paketversionen sind auch in `logs/dependency_install.log` dokumentiert. MySQL benötigt die mitgelieferten Shared Libraries, insbesondere `libaio.so.1`; ohne passenden `LD_LIBRARY_PATH` kann der Server nicht starten.

## 3. Offline-Prototypen aus dem Paket (portabel)

Diese beiden Skripte benötigen keine Datenbank. Setzen Sie `BS_SECURITY_LAB` auf das mitgelieferte Laborverzeichnis und verwenden Sie eine Python-Umgebung mit den oben genannten Paketen:

```bash
ROOT=/pfad/zum/entpackten/BetreuungsSystem_Arena_Review_20261231
WORK=/tmp/bs-reproduce-offline
export BS_SECURITY_LAB="$ROOT/simulations/security_lab"
export PYTHONDONTWRITEBYTECODE=1
mkdir -p "$WORK"

python3.13 "$ROOT/prototypes/actor_binding_simulation.py" --out "$WORK/actor"
python3.13 "$ROOT/prototypes/hardware_chain_simulation.py" --out "$WORK/hardware"
```

Erwartete Ergebnisse:

- Actor: **4/4 PASS** (`ACTOR-PROTO-001-SPOOF` bis `004-INVALID-TOKEN`).
- Hardware-Kette: **9/9 PASS** (`HW-CHAIN-001-SUBMIT` bis `009-REVOKED-SESSION`).

Beide sind **In-Memory-Simulationen**. Sie beweisen keine SQL-Integration, WebAuthn-Implementierung oder physische Hardware. Eine erneute Paketprüfung am 2026-12-31 mit frischem temporärem Ausgabeverzeichnis bestätigte ebenfalls 4/4 und 9/9; die temporären Ergebnisse wurden anschließend entfernt und die mitgelieferten Resultate nicht überschrieben.

Optional können die Resultate zählermäßig geprüft werden:

```bash
python3.13 - <<'PY'
import json
from pathlib import Path
for name in ('actor', 'hardware'):
    rows = [json.loads(line) for line in
            (Path('/tmp/bs-reproduce-offline') / name / 'results.jsonl').read_text().splitlines()
            if line.strip()]
    print(name, len(rows), {s: sum(r['status'] == s for r in rows)
                            for s in ('PASS', 'FAIL', 'BLOCKED', 'NOT_RUN')})
PY
```

## 4. Projektinventar ohne Datenbank

Das Inventar beschreibt den **Projekt-Clone**, nicht das Review-Paket. Für einen sauberen Wegwerf-Clone auf demselben Commit:

```bash
git clone https://github.com/RaikoPulvermacher/BetreuungsSystem.git /tmp/bs-review-repo
git -C /tmp/bs-review-repo checkout f2c705133ec91236bcebfe9b233b92056f4669e1
git -C /tmp/bs-review-repo status --porcelain

python3.13 "$ROOT/scripts/inventory_snapshot.py" \
  --repo /tmp/bs-review-repo \
  --commit f2c705133ec91236bcebfe9b233b92056f4669e1 \
  --out /tmp/bs-review-inventory
```

Dokumentierter Stand: **223 Nicht-Git-Dateien / 5.188.326 Bytes / 27 Migrationen**. Das Skript schreibt SHA-256-Metadaten, aber keine Dateiinhalte in das Inventar.

## 5. SQL-Reproduktion: notwendige Pfad- und Rechteanpassungen

Die Originalumgebung verwendete folgende Werte. Sie sind **Dokumentation der damaligen Laborumgebung**, keine Empfehlung für ein Produktivsystem:

| Einstellung | Originalwert |
|---|---|
| Current-main-Clone | `/home/user/BetreuungsSystem_Arena_TestCheckout_20261231` |
| Current-main-Ausgabe | `/home/user/BetreuungsSystem_Arena_Review_20261231/tests/current_run` |
| Python | `/tmp/bs-arena-venv/bin/python` |
| MySQL-Home | `/home/user/.cache/review-mysql/mysql-8.4.13.1-linux-glibc2.28-x86_64-minimal` |
| MySQL-Bibliotheken | `/home/user/.cache/review-mysql/local-libs/usr/lib/x86_64-linux-gnu` |
| Datadir/Socket/PID | `/tmp/bs-arena-mysql-data`, `/tmp/bs-arena-mysql.sock`, `/tmp/bs-arena-mysql.pid` |
| Host/Port | `127.0.0.1:3308` |
| Haupt-/Historien-DB | `arena_main_20261231_test` / `arena_history_20261231_test` |

Zusätzliche harte Annahmen:

- `scripts/run_current_review.py` hat `ROOT`, `OUT`, `MYSQL_HOME`, `PYTHON` und `LD_LIBRARY_PATH` fest eingetragen. Ein Aufruf aus dem Paket würde die vorhandenen Current-Run-Nachweise überschreiben; nur in einer kopierten und angepassten Umgebung ausführen.
- `scripts/export_live_objects.py` hat `OUT`, Datenbank, Host, Port und Root-Anmeldung fest eingetragen. `OUT` und die Verbindung müssen für eine neue Umgebung angepasst werden.
- `schema_drift_prototype.py`, `sql_actor_binding_prototype.py` und `sql_dynamic_core_prototype.py` setzen den ursprünglichen `LD_LIBRARY_PATH` intern. Das muss auf die neue Bibliotheksumgebung umgestellt werden.
- `sql_concurrency_prototype.py` verwendet fest `arena_main_20261231_test` und Root; es benötigt daher einen vorher erstellten, migrierten Test-Stand.
- `audit_privilege_prototype.py`, `definer_identity_prototype.py` und `privileged_cleanup_prototype.py` verwenden lokale Root-Verbindungen mit leerem Passwort in der frisch initialisierten Testinstanz. Das ist nur für diese isolierte Umgebung gemeint.

### Frische MySQL-8.4.13-Instanz (nur Wegwerf-Testumgebung)

Laden/installieren Sie die offizielle MySQL-8.4.13-Minimal-Distribution und die benötigten Systemlibraries. Dann verwenden Sie ein **neues** Datadir, nicht den alten Cache-Datadir:

```bash
export MYSQL_HOME=/pfad/zu/mysql-8.4.13.1-linux-glibc2.28-x86_64-minimal
export MYSQL_LIBS=/pfad/zu/lib/x86_64-linux-gnu
export LD_LIBRARY_PATH="$MYSQL_LIBS${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export WORK=/tmp/bs-reproduce-sql
export DATA="$WORK/mysql-data"
export SOCK="$WORK/mysql.sock"
export PIDFILE="$WORK/mysql.pid"
mkdir -p "$DATA" "$WORK/logs"

"$MYSQL_HOME/bin/mysqld" --no-defaults --initialize-insecure \
  --basedir="$MYSQL_HOME" --datadir="$DATA"
"$MYSQL_HOME/bin/mysqld" --no-defaults \
  --basedir="$MYSQL_HOME" --datadir="$DATA" \
  --socket="$SOCK" --pid-file="$PIDFILE" \
  --port=3308 --bind-address=127.0.0.1 --mysqlx=OFF \
  --log-error="$WORK/logs/mysql_server.log" &
"$MYSQL_HOME/bin/mysqladmin" --no-defaults --socket="$SOCK" -uroot ping
```

`--initialize-insecure` erzeugt in dieser Wegwerf-Instanz bewusst ein Root-Konto mit leerem Passwort. Es darf niemals für eine produktive Instanz verwendet werden. Die Logs belegen MySQL-Version, Socket und Port; der vollständige ursprüngliche Startbefehl einschließlich aller Ressourcenflags ist nicht separat archiviert. Für eine kontrollierte Nachbildung sind die in den Harness-Skripten und Logs dokumentierten Speicherwächter zu beachten; keine unbegrenzten Deep-Scans oder parallelen Lastläufe starten.

## 6. Reihenfolge der SQL-Nachweise

Führen Sie die Läufe nur nach den obigen Pfad-/Verbindungsanpassungen und in frischen Ausgabeverzeichnissen aus:

1. **Current-main-Harness:** Originalaufruf war `/tmp/bs-arena-venv/bin/python .../scripts/run_current_review.py --deep-final`. Er verwendet ausschließlich die benannten Testdatenbanken, löscht sie beim Setup neu und lässt sie nach dem Lauf bestehen, bis ein separater Cleanup erfolgt. Er schreibt in das Current-Run-Verzeichnis. Dokumentierter Endstand: **61 PASS**. Nicht ungeprüft im mitgelieferten Paket ausführen.
2. **Live-Export:** nach dem Current-main-Lauf, mit angepasstem `OUT` und derselben isolierten Verbindung. Dokumentierter Export: MySQL 8.4.13, 175 Basistabellen, 10 Views, 27 Routinen und 846 Trigger.
3. **Unabhängige SQL-Prototypen:** `schema_drift_prototype.py`, `audit_privilege_prototype.py` und `definer_identity_prototype.py` mit frischen Ergebnisverzeichnissen. Dokumentierte Endstände: **58/58**, **6/6** beziehungsweise **4/4 PASS**.
4. **Concurrency:** `sql_concurrency_prototype.py` nur gegen den zuvor migrierten `arena_main_20261231_test`; dokumentierter Endstand **3/3 PASS**. Nicht mit anderen Läufen addieren.
5. **Dynamischer Core:** `sql_dynamic_core_prototype.py` mit `--repo`, `--mysql`, `--out` und angepasstem Bibliothekspfad; dokumentiert **32/32 PASS** bei 40 synthetischen Anträgen/4 Workern.
6. **Actor-Probe:** `sql_actor_binding_prototype.py` mit `--repo`, `--mysql`, `--out`; dokumentiert **5 PASS und 1 FAIL**. Der FAIL ist der bestätigte Sicherheitsbefund, kein Harness-Abbruch; der Skript-Exitcode war 0.
7. **Privilegierter Cleanup:** `privileged_cleanup_prototype.py` ist **destruktiv und optional**. Er führt Root-`TRUNCATE` auf `arena_main_20261231_test` aus, löscht die sieben hart kodierten Arena-Testdatenbanken und entfernt außerdem **alle** dabei gefundenen Konten mit den Mustern `arena_` oder `lab_`, nicht nur die eindeutig diesem Lauf zugeordneten Konten. Nur in einer eigenen, vollständig isolierten Wegwerf-Instanz und nicht als allgemeiner Reproduktionsschritt. Dokumentiertes Ergebnis: **3 PASS, 1 FAIL** (44 → 0 Zeilen), anschließend Cleanup PASS.

## 7. Bereinigungsstatus und bekannte Fehler

- MySQL wurde nach den Läufen kontrolliert beendet. Es läuft bei der Abschlussprüfung kein `mysqld` mehr; `/tmp/bs-arena-mysql-data`, Socket und PID sind entfernt.
- `CURRENT-CLEANUP-VERIFY` ist der dokumentierte Ergebnisstand des destruktiven Probes und kein neuer Live-Abfragebeweis zu einem inzwischen gestoppten Server.
- Der alte Cache-Datadir `/home/user/.cache/review-mysql/data` existiert weiterhin in der Arbeitsumgebung, wird aber **nicht wiederverwendet** und ist nicht Teil dieses Pakets.
- Historisch `PREFLIGHT-SHALLOW-026`: **BLOCKED** durch `available=172.2 MiB`; der neue current-main-Lauf zeigt PASS. Der alte Eintrag bleibt erhalten.
- MariaDB 11.4.8 scheiterte bei Migration 001 mit Fehler 1901; es wurde kein MySQL-Ersatz behauptet.
- Frühe Drift-/DEFINER-/Dynamic-Harness-Fehler (1415, 1064, Host-Mismatch, 1143) bleiben als Vorläufe erhalten und sind keine Projektergebnisse.

## 8. Hashes und ZIP-Prüfung

Das Paket wird mit der Wurzel `BetreuungsSystem_Arena_Review_20261231/` als `BetreuungsSystem_Arena_Review_20261231.zip` übergeben. Die Datei `SHA256SUMS.txt` enthält SHA-256-Werte der Paketdateien (ohne sich selbst); die ZIP-Datei selbst hat eine separate externe Hash-Datei.

```bash
cd /pfad/zum/entpackten/BetreuungsSystem_Arena_Review_20261231
sha256sum -c SHA256SUMS.txt
```

Zusätzlich prüfen: keine Symlinks/Pfad-Traversal-Einträge im ZIP, keine `__pycache__`-/`.pyc`-Dateien, keine sensiblen Dateinamen und keine nicht reviewten Secret-Muster. Der bounded Scan in `logs/package_security_scan.log` und `analysis/integrity/package_scan.json` ist keine vollständige Forensik und deckt Binär-/Archivinhalte nicht vollständig ab.

## 9. Nicht reproduzierte Abnahmen

Physische Hardware, WebAuthn/produktive API, Browser/PDF/XSS/Krypto-Laufzeit, vollständige Last-/Soak-/Failover-Tests, produktive Rechte/Netz/Deployment, verschlüsselte Disaster-Recovery und Live-Rechtsquellenabruf bleiben **NOT_RUN**. Eine erfolgreiche Reproduktion der Labortests begründet keine Produktivfreigabe.
