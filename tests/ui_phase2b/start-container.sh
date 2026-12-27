#!/bin/bash
set -euo pipefail
[[ "$MYSQL_DATABASE" == ui_phase2b_test && "$MYSQL_HOST" == db && "$UI_PHASE2B_CONTAINER" == 1 ]]
# Fail closed on any existing schema (a stopped container may have lost its tmpfs).
count="$(mysql --batch --skip-column-names --host="$MYSQL_HOST" --user="$MYSQL_USER" -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='ui_phase2b_test'")"
[[ "$count" == 0 ]] || { echo "Testdatenbank ist nicht leer. Bitte Test mit docker compose down beenden und neu starten."; exit 1; }
for i in database/migrations/*.sql; do
  echo "Applying $i"
  if [[ "$i" == *025_* || "$i" == *026_* ]]; then
    python3 scripts/db_preflight.py apply-test "$i"
  else
    mysql --default-character-set=utf8mb4 --host="$MYSQL_HOST" --user="$MYSQL_USER" "$MYSQL_DATABASE" < "$i"
  fi
done
python3 scripts/db_preflight.py check --deep
python3 tests/mysql/test_legal_snapshots.py --log /tmp/legal-test.jsonl
echo "Testoberfläche: http://127.0.0.1:8765/signature.html"
exec python3 -u tests/ui_phase2b/server.py
