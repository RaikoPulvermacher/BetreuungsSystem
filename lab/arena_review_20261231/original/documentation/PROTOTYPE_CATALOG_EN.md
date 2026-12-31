# Isolated Prototype Catalog — English

**Date:** 2026-12-31 · **Reviewed commit:** `f2c705133ec91236bcebfe9b233b92056f4669e1`  
All prototypes are outside the original repository and use synthetic data/disposable lab resources. A PASS applies only to the named test; a security-probe FAIL is a finding, not a passing security result. The German catalog contains the detailed source and harness history.

## 1. Reversible schema drift — `schema_drift_prototype.py`

- **Problem/detection:** Detect table, column, trigger, view, procedure, index and constraint drift using `db_self_check`, then restore the baseline.
- **Variants:** Manifest/hash versus live metadata; disposable database versus changing the review checkout. The disposable live-metadata approach was selected.
- **Sources:** MySQL 8.4 INFORMATION_SCHEMA and migration 024; https://dev.mysql.com/doc/refman/8.4/en/information-schema.html (retrieved 2026-12-31).
- **Setup/implementation:** Apply migrations 001–027 to `arena_drift_20261231_test`, make one reversible DDL change per object type, run the self-check and clean up.
- **Expected/actual:** Drift must produce FAIL with errors and cleanup PASS with zero errors. Final run **58/58 PASS**; table drift produced five errors, index two, and the other tested object types one each.
- **Limits/tests:** DDL may implicitly commit; no production data or complete semantic validation. `schema_drift_initial` is retained for an invalid test trigger (MySQL 1415) and incorrect detection expectation; the corrected run was repeated in full.
- **Practical/core suitability:** Suitable as an additive CI/deployment integrity gate for DB-07; not a substitute for business-rule or access-control acceptance.

## 2. Server-side actor/session binding — `actor_binding_simulation.py`

- **Problem:** A caller-supplied `requested_actor` must not replace the authenticated session.
- **Variants:** client-supplied actor versus session-derived actor; SQL login versus business membership.
- **Sources:** OWASP Authorization, NIST SP 800-63-4 and W3C WebAuthn Level 3; URLs and retrieval dates are in `sources/official_sources.md`.
- **Setup/implementation:** `SessionBoundWriter` derives `recorded_by` from `session.membership_id`, checks an active session/permission and rejects a mismatch using a synthetic fixture.
- **Expected/actual:** Foreign actor, revoked session and invalid token are rejected; a valid actor is recorded. **4/4 PASS** (`ACTOR-PROTO-001` through `004`).
- **Limits:** In-memory only; no SQL/API, WebAuthn or physical-token implementation. The portable lab source was rerun using `BS_SECURITY_LAB`; earlier path-specific runs are retained.
- **Practical/core suitability:** Derive the actor in a trusted backend, do not use `p_actor` as identity, and test every write path. High DB-06 relevance, but the SQL weakness is not fixed.

## 3. Hardware write-release simulation — `hardware_chain_simulation.py`

- **Problem:** Amendment, office decision and operation/revision-bound write release must form an atomic, replay-safe chain.
- **Variants:** signed in-memory release versus physical token/WebAuthn; scoped release versus unrestricted release.
- **Sources:** W3C WebAuthn Level 3 and NIST SP 800-63-4 as design principles, not compliance claims.
- **Setup/implementation:** Synthetic `LabFixture` keys, amendment, office decision, signed release, apply, replay, scope, stale revision, parallel consume and revocation tests.
- **Expected/actual:** No release means no write; valid release creates a revision; replay/scope/stale/second parallel consume are rejected. **9/9 PASS** (`HW-CHAIN-001` through `009`).
- **Limits:** No physical token, non-exportability, tamper resistance, WebAuthn, SQL or production acceptance. **Physical hardware test: NOT_RUN.**
- **Practical/core suitability:** Atomic SQL release storage/transaction, server-side scope/revision checks, hardware adapter and independent negative tests. DB-04/DB-06 design basis only.

## 4. Least-privilege audit writer — `audit_privilege_prototype.py`

- **Problem:** An audit writer must not modify or erase existing audit rows.
- **Variants:** `SELECT,INSERT` versus `UPDATE,DELETE,TRUNCATE`; ordinary DML versus privileged DDL.
- **Sources:** MySQL TRUNCATE and Privileges documentation plus OWASP Logging Cheat Sheet; see `sources/official_sources.md`.
- **Setup/implementation:** Fresh table and random local test login with `SELECT,INSERT`; attempt INSERT, UPDATE, DELETE and TRUNCATE.
- **Expected/actual:** INSERT allowed; UPDATE/DELETE/TRUNCATE blocked with MySQL 1142; one synthetic row remains. **6/6 PASS**, including cleanup.
- **Limits:** No production role model. Root/admin/retention is a separate risk and test area.
- **Practical/core suitability:** Separate append/read service role, no direct end-user SQL, and a distinct privileged retention/backup design. High DB-06/DB-07 relevance.

## 5. DEFINER/INVOKER identity semantics — `definer_identity_prototype.py`

- **Problem:** `CURRENT_USER()` must not be confused with a business actor or application session.
- **Variants:** DEFINER versus INVOKER; `CURRENT_USER()` versus `SESSION_USER()`/`USER()`.
- **Sources:** MySQL Stored Object Access Control and Information Functions (retrieved 2026-12-31).
- **Setup/implementation:** Two synthetic procedures and a random local login returning all three identity functions plus the registry definer.
- **Expected/actual:** DEFINER uses the definer for `CURRENT_USER()` and login for `SESSION_USER()`; INVOKER uses the login for both. **4/4 PASS** after harness corrections; the third record explicitly demonstrates the lack of application actor binding.
- **Limits:** No production role/deployment acceptance. The SQL-alias error and host-comparison error in earlier harness attempts are retained as harness history, not project findings.
- **Practical/core suitability:** Explicit definer/service-role deployment design; SQL identity functions alone do not provide trusted business actor binding. High DB-06 design relevance.

## 6. Transaction/concurrency smoke test — `sql_concurrency_prototype.py`

- **Problem:** Duplicate and conflicting concurrent writes and rollback for an invalid snapshot.
- **Variants:** row locking/idempotent retry versus uncontrolled parallel writes; atomic transaction versus partial rows.
- **Sources:** MySQL transaction and InnoDB isolation documentation (retrieved 2026-12-31).
- **Setup/implementation:** Four clients call the unmodified `append_confirmed_change` with synthetic fixtures: identical ID, conflicting ID and JSON array snapshot.
- **Expected/actual:** Identical calls produce one accepted and three duplicates with one row/version/audit event; conflicting calls produce one winner and three `EVENT_ID_CONFLICT` errors without partial rows; invalid input produces `INVALID_INPUT` and zero rows. **3/3 PASS**.
- **Limits:** Limited smoke test only; no full load, deadlock, failover or production benchmark.
- **Practical/core suitability:** Retain row locks, idempotency keys and transactional negative tests; follow with realistic load/soak. High DB-04/DB-07 relevance.

## 7. Isolated SQL actor probe — `sql_actor_binding_prototype.py`

- **Problem:** Determine whether the current procedure accepts a foreign `p_actor` as the recorded actor.
- **Variants:** trusted session versus caller-supplied actor; unauthorized own membership versus authorized foreign membership.
- **Sources:** MySQL DEFINER semantics and OWASP Authorization.
- **Setup/implementation:** Fresh DB with migrations 001/002, two synthetic memberships and an EXECUTE-only login; own-actor and direct-DML negative controls.
- **Expected/actual:** A foreign actor should be rejected/bound. `SQL-ACTOR-002-FOREIGN-ACTOR` is **FAIL**: accepted and stored as the foreign `recorded_by`. The unauthorized own actor was rejected (`FORBIDDEN`, PASS), and direct DML was blocked with 1142 (PASS). Five PASS records plus one confirmed security FAIL; no harness abort.
- **Limits:** Only migrations 001/002 in a disposable DB; no remote exploit or production finding. The issue remains open.
- **Practical/core suitability:** Derive the actor from a trusted server session and apply the same binding to every write procedure. High-priority DB-06 work.

## 8. Bounded full-core dynamic smoke — `sql_dynamic_core_prototype.py`

- **Problem:** Observe core behavior under small parallelism and DML behavior of status history versus confirmed history.
- **Variants:** independent applications versus same-application races; status history without an assumed immutability rule versus `changes` with an explicit rule.
- **Sources:** MySQL transaction/privilege documentation, project data model and migration 024.
- **Setup/implementation:** Fresh DB with all 27 migrations; 40 synthetic applications and four workers; separate DML probes with explicit test grants.
- **Expected/actual:** Final run **32/32 PASS**. `DYNAMIC-LOAD-40x4`: 40/40 accepted and 40 changes/versions/audit events. `DYNAMIC-STATUS-EVENTS-DML`: UPDATE/DELETE observed allowed, so the architecture decision remains open. `DYNAMIC-CHANGES-IMMUTABILITY`: both blocked with 1644.
- **Limits:** Not a realistic full load/soak/failover test. `sql_dynamic_core_initial` is retained for a missing SELECT grant in the positive-control harness; the corrected run was repeated in full.
- **Practical/core suitability:** Decide status-history policy first, then add guards and larger controlled load/recovery tests. Useful DB-07 harness, not a production benchmark.

## 9. Privileged audit DDL path and cleanup — `privileged_cleanup_prototype.py`

- **Problem:** Ordinary-DML triggers alone do not protect against privileged TRUNCATE/DDL.
- **Variants:** DML triggers versus administrative DDL/retention/backup path.
- **Sources:** MySQL TRUNCATE documentation and migration 027 lines 1–18.
- **Setup/implementation:** Root TRUNCATE only on the named disposable current-main test DB, with before/after counts; cleanup then drops seven hard-coded Arena test DBs and **all** accounts matching `arena_` or `lab_`. Run only in a separately isolated disposable instance.
- **Expected/actual:** If immutability is intended to include privileged DDL, the path should be blocked. **FAIL**: 44 → 0 rows. `CURRENT-CLEANUP` and `CURRENT-CLEANUP-VERIFY` are **PASS**.
- **Limits:** Destructive prototype only for the hard-coded Arena test DBs; never run it against production or another database. This is not an ordinary DML bypass or production exploit.
- **Practical/core suitability:** Separate administrative role, retention/archive design, protected backups and independent DDL/admin tests. High DB-07 relevance, but requires a design decision.

## Harness errors are not project findings

The historical `PREFLIGHT-SHALLOW-026` memory-guard BLOCKED entry remains historical; the new current-main run passed. MariaDB 11.4.8 failed migration 001 with error 1901. The first drift run had an invalid test trigger and incorrect expectation; DEFINER harnesses had an SQL alias and host-comparison error; the first dynamic positive control lacked SELECT permission. Each was corrected in the lab and repeated where stated. Earlier unbounded scans and old MySQL datadir problems are documented in the history directories.

**No historical migration, original file, `main`, push or merge was changed.**
