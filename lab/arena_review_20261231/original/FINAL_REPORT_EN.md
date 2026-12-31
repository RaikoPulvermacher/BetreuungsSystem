# Final Report — Technical Deep Review 2026-12-31

## 1. Scope and status

- **Project:** `RaikoPulvermacher/BetreuungsSystem`
- **Reviewed commit:** `f2c705133ec91236bcebfe9b233b92056f4669e1`
- **Phase:** 2B; database core, integrity, security architecture, reproducibility and documentation
- **Date:** 2026-12-31 (Europe/Berlin)
- **Status:** isolated deep review with scoped evidence; **not a complete domain acceptance, production release, hardware acceptance, browser acceptance or production access-control acceptance**

Both review checkouts (`BetreuungsSystem_Current_Review_20261231` and `BetreuungsSystem_Arena_TestCheckout_20261231`) were on the same commit and clean (`git status --porcelain` empty) at the final check. No historical migration or Adrian baseline file was changed; no push or merge was performed. New scripts and prototypes are confined to the separate laboratory/delivery package.

## 2. Executive summary

1. The new resource-limited current-main harness finished with **61 PASS, 0 FAIL, 0 BLOCKED, 0 NOT_RUN** (`tests/current_run/summary.json`), including migrations 001–027, selected project/offline tests and `PREFLIGHT-SHALLOW-026`/`PREFLIGHT-DEEP-027` as PASS. This is **not an overall security or production PASS**.
2. **B-01 — actor/session binding:** `SQL-ACTOR-002-FOREIGN-ACTOR` = **FAIL**. A procedure callable by an EXECUTE-only login accepted a foreign authorized `p_actor` and stored it as `recorded_by` and the audit actor. This is a confirmed isolated finding, not a remote exploit or production-role proof; it remains unfixed.
3. **B-02 — privileged audit DDL path:** `CURRENT-PRIVILEGED-TRUNCATE` = **FAIL**. Root TRUNCATE in the disposable current-main test DB changed `audit_log` from **44 to 0 rows**. This is a separate privileged threat layer, not an ordinary DML bypass.
4. **Reversible schema drift:** final **58/58 PASS** for migrations, baseline, tables, columns, triggers, views, procedures, indexes, constraints and cleanup. The self-check detected drift and returned to PASS after restoration.
5. **Bounded dynamic core test:** final **32/32 PASS**, including 40 independent synthetic applications with four workers and 40 changes/versions/audit events. This is not a full load test.
6. **Open architecture decision:** `status_events` allowed UPDATE and DELETE in the dynamic observation. Whether this status history should be immutable like `changes` requires a domain decision; the observation is not automatically a confirmed vulnerability.
7. **Deployment finding:** in the live test all **27 routines, 846 triggers and 10 views** have `root@localhost` as definer; **26 routines** use `SQL SECURITY DEFINER`. This is a privilege/portability/deployment finding, not a production exploit proof.

## 3. Inventory and live objects

`inventory/inventory.json` describes the **project checkout**, not the number of files in this review package: **223 non-Git files / 5,188,326 bytes**, including **27 migrations 001–027**. It contains metadata only, not file contents.

The live export under `analysis/live_objects/` was produced with MySQL **8.4.13** after the current-main run:

| Object / metric | Count |
|---|---:|
| Base tables | 175 |
| Views | 10 |
| Tables total (`tables.json`) | 185 |
| Columns (`columns.json`) | 1,967 |
| Procedures | 23 |
| Functions | 4 |
| Triggers | 846 |
| Constraints | 999 |
| Key columns | 2,282 |
| Index columns | 1,872 |
| Registered `db_integrity_objects` | 6,358 |
| Registered fields | 1,870 |

These counts describe the isolated migrated test schema, not a production database. The exported live metadata is authoritative for this table.

## 4. Actual test evidence — runs kept separate

`results/run_register.json` contains **18 entries**: 10 final current runs/probes and 8 historical, intermediate or harness-attempt entries. `results/test_matrix.csv` has 25 matrix rows; `results/open_items.json` has 9 FAIL/NOT_RUN items. **Overlapping runs are not added.** A security-probe FAIL is a finding, not a harness abort. The 61 current-main entries include setup/migration records and are not 61 independent application tests; the historical 33-entry follow-up must be read the same way.

| Run / evidence | Raw result | Limitation |
|---|---|---|
| `CURRENT-MAIN-DEEP-FINAL` | 61 PASS / 0 FAIL / 0 BLOCKED / 0 NOT_RUN | isolated harness; not security acceptance |
| `schema_drift` | 58 PASS | reversible DDL/self-check probe |
| `sql_dynamic_core` | 32 PASS | bounded full-schema smoke; not full load |
| `actor_binding` | 4 PASS | in-memory actor/session model; no SQL integration |
| `hardware_chain` | 9 PASS | in-memory release chain; physical hardware NOT_RUN |
| `audit_privilege` | 6 PASS | isolated MySQL privilege probe |
| `definer_identity` | 4 PASS | DEFINER/INVOKER semantics; no application actor binding |
| `sql_concurrency` | 3 PASS | four clients; limited transaction scenarios |
| `sql_actor_binding` | 5 PASS / 1 FAIL | confirmed isolated actor-binding finding |
| `privileged_cleanup` | 3 PASS / 1 FAIL | privileged TRUNCATE path; cleanup PASS |
| historical same-commit security probe | 2 PASS / 2 FAIL | older isolated DB run; not added |
| historical lab RUN-02 / follow-up / unit tests | 53 PASS/1 NOT_RUN; 33 PASS; 29/29 | older lab evidence; not added to new runs |

The seven static baseline HTML checks are documented in `analysis/security/BASELINE_HTML_REVIEW.md`: **7/7 static evidence checks verified**; browser, renderer and crypto runtime tests are **NOT_RUN**.

## 5. Findings, counterevidence and architecture decisions

The structured matrix is `analysis/integrity/findings.json`; the detailed German assessment is `analysis/integrity/FINDINGS_DE.md`.

### B-01 — Actor/session binding

- **Source:** `development_history/project_reference/database/migrations/002_confirmed_history.sql:30-37` checks the supplied `p_actor`; `:76-82` writes that value to `changes.recorded_by` and `audit_log.actor_membership_id`.
- **Current evidence:** `SQL-ACTOR-002-FOREIGN-ACTOR` = FAIL; `SQL-ACTOR-001-OWN-ACTOR-NEGATIVE` = PASS (`FORBIDDEN`); `SQL-ACTOR-003-DIRECT-DML` = PASS (error 1142).
- **Counterevidence/limit:** business permission checks and direct-DML blocking work in the named cases, but do not establish identity. In-memory prototypes demonstrate a possible server-side derivation, not a SQL fix. No remote attack or production-role claim.
- **Roadmap:** DB-06, phases 3/4, LAB-20261231-001; requirements 16/19 are relevant, with hardware binding additionally 24/F16.

### B-02 — privileged TRUNCATE

- **Source:** `development_history/project_reference/database/migrations/027_audit_append_only.sql:1-3` explicitly separates ordinary DML from privileged retention/TRUNCATE/DDL; `:9-18` protects UPDATE/DELETE only.
- **Current evidence:** `CURRENT-PRIVILEGED-TRUNCATE` = FAIL, 44 → 0 rows in the disposable test DB.
- **Counterevidence:** `DYNAMIC-CHANGES-IMMUTABILITY` = PASS (UPDATE/DELETE blocked with 1644 `IMMUTABLE_HISTORY`); historical `audit_log` UPDATE/DELETE were also blocked with 1644. Privileged DDL remains a different layer.
- **Roadmap:** DB-07, LAB-20261231-003, requirement 26, phase 8.

### S-01 — DEFINER/service-role/deployment concept

- **Live finding:** all 27 routines, 846 triggers and 10 views use `root@localhost`; 26 routines are `SQL SECURITY DEFINER`, one procedure is `INVOKER`; nine views are `INVOKER`, `localized_labels` is `DEFINER`.
- **Sources:** `analysis/live_objects/`; MySQL 8.4 [Stored Object Access Control](https://dev.mysql.com/doc/refman/8.4/en/stored-objects-security.html) and [Information Functions](https://dev.mysql.com/doc/refman/8.4/en/information-functions.html), retrieved 2026-12-31.
- **Prototype:** `DEFINER-001-CONTEXT` through `DEFINER-CLEANUP` = 4/4 PASS. `CURRENT_USER()` and `SESSION_USER()` are SQL identity contexts, not business actor/device/session identity.
- **Classification:** confirmed configuration/portability finding; dedicated service roles and controlled definer deployment remain open. No production exploit claim.

### S-02 — Baseline HTML

The full matrix is in `analysis/security/BASELINE_HTML_REVIEW.md`; **7/7 static evidence checks** were verified, and all runtime tests are **NOT_RUN**.

- `BASE-HTML-001`: disclosed external AI link; external data flow and privacy decision remain open. No silent form-field transmission or XSS finding.
- `BASE-HTML-002/003`: local blob creation/revoke is counterevidence; active PDF content and renderer behavior remain untested.
- `BASE-HTML-004/006`: inline script and CSP with `unsafe-inline`; the CSP also has `default-src 'none'`, `connect-src 'none'`, `base-uri 'none'` and `form-action 'none'`. No XSS is confirmed by this alone.
- `BASE-HTML-005`: plaintext license URL `http://scripts.sil.org/OFL`; low-risk license link, not an API endpoint or demonstrated data flow.
- `BASE-HTML-007`: local PBKDF2-SHA-256 with 600,000 iterations, random salt/IV and AES-GCM-256; positive controls, not production crypto acceptance.
- **Roadmap:** F4/F18, phases 5/6/8; the baseline file was not changed.

### A-01/A-02 — status history and trigger heuristic

- `status_events`: dynamic UPDATE/DELETE observation allowed; triggers in `024_integrity_self_check.sql:2981-2993` check only integrity flags. Immutability is an open architecture decision. Counterevidence: `changes` was blocked with `IMMUTABLE_HISTORY`.
- Offline trigger analysis: **846 triggers**, **525 generic session guards**, **252 recognized immutability guard groups**, **0 exact duplicate action-body groups**; **98 UPDATE/DELETE candidates** are only a review list, not a vulnerability list. Full semantic verification of all 846 triggers is **NOT_RUN**.

## 6. Prototypes and practical implementation

The complete catalog — problem/detection, variants, official sources, implementation, setup, expected and actual behavior, tests, limits, later practical implementation and database-core suitability — is in:

- `documentation/PROTOTYPE_CATALOG_DE.md`
- `documentation/PROTOTYPE_CATALOG_EN.md`
- code: `prototypes/`
- raw results: `results/prototypes/`

As **additive future work**, not as an already implemented state: trusted backend actor/session binding across every write procedure, least-privilege service roles, controlled definer deployment, atomic operation/revision-bound releases and a separate privileged retention/backup design.

## 7. Open tests / NOT_RUN

1. Physical token, non-exportability, tamper resistance, WebAuthn and production hardware integration.
2. Browser, PDF renderer, XSS, CSP and crypto runtime tests for the seven HTML points.
3. Realistic full-core load, soak, deadlock, failover and crash/power-loss tests; the 40-application/four-worker smoke test is not a substitute.
4. Production SQL roles, network/deployment, API/QR/WebAuthn and production security acceptance.
5. Encrypted backup, rotation and physical disaster recovery; the historical plain-text recovery simulation is not equivalent.
6. Live external legal-source retrieval and complete domain/legal coverage; offline legal snapshots remain separate evidence.
7. Full semantic verification of all 846 triggers and the `status_events` architecture decision.

The machine-readable list is `results/open_items.json`.

## 8. Error and resource history

- Historical `PREFLIGHT-SHALLOW-026` was **BLOCKED** by the memory guard (`available=172.2 MiB`); it was not rewritten. The new current-main run passed.
- MariaDB 11.4.8 failed migration 001 with error 1901 on the generated `predecessor_key`; it was not used as a MySQL substitute.
- Earlier unbounded deep scans and the old MySQL datadir caused resource/start problems; they are not production error evidence. The old cache datadir was not reused.
- Drift harness: invalid test trigger (`SELECT 1`, error 1415) and incorrect detection interpretation; corrected and repeated in full.
- DEFINER harness: SQL alias error 1064 and host-comparison error; corrected and repeated.
- Dynamic harness: missing SELECT privilege in the positive control; corrected and repeated in full.
- Raw logs, including failed attempts, are retained under `logs/`, `results/prototypes/` and `test_history/`.

## 9. Roadmap mapping

| Topic | Roadmap / requirement | Status |
|---|---|---|
| Actor/session/identity | DB-06, phases 3/4, requirements 16/19; hardware binding 24/F16, LAB-20261231-001 | finding confirmed; solution open |
| Amendment/hardware release | DB-04/DB-06, F15/F16, R-01 | in-memory prototype only |
| Audit/recovery/integrity | DB-07, requirement 26, phase 8 | drift/transaction evidence; privileged DDL path and open acceptance tests |
| Legal foundation/forms | DB-10/DB-11 | partial offline tests; live/domain coverage open |
| Production/system acceptance | S1/F18, phases 8–9 | not executed; no release |

## 10. Reproduction, sources and archive

- Reproduction guide: `REPRODUKTION.md` (environment, dependencies, installation, resources, synthetic data, execution order, hard-coded path limits and controlled cleanup).
- Official sources and retrieval limits: `sources/official_sources.md`; historical sources: `sources/historical/QUELLENREGISTER.md`.
- Archive: `BetreuungsSystem_Arena_Review_20261231.zip`, with root `BetreuungsSystem_Arena_Review_20261231/`; integrity list: `SHA256SUMS.txt`.
- The bounded package scan (`logs/package_security_scan.log`, `analysis/integrity/package_scan.json`) checks filenames and selected text patterns. It is not a complete forensic or binary/archive audit. Generated runtime-password expressions are listed separately as reviewed false positives.

**No production release. No merge. No push. No change to historical migrations or Adrian's original file.**
