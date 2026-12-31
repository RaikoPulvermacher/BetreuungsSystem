# BetreuungsSystem – English documentation

**Integrationsstand / Integration state (31.12.2026):** [Gemeinsame Integration / Combined integration](INTEGRATION_ARENA_20261231.md). Die nachstehenden Angaben sind historische Zweigstände / The figures below are historical branch snapshots.

**Update 31 Dec 2026:** The following counts are historical snapshots. Baseline 026 is evidenced in project status; additive migration 027 adds audit protection on the correction branch, not production-approved. [Review](REVIEW_ARENA_20261231.md) · [Status](PROJEKTSTATUS.md)


**Current status — 31 Dec 2026 (phase 2B):** Main: 26 migrations, 175 tables, 1,870 field codes; PR #2 adds migration 027 (audit), 846 triggers counted in externally installed combined review state; PR #3: 38 source candidates, eight XML candidates, none approved; PR #4: separate experimental security lab, 29/29 offline tests locally and on GitHub CI. All three PRs remain unmerged drafts. Phase 3/4 and independent application prototypes may be prepared in parallel; no production implementation. [Current status](PROJEKTSTATUS.md) · [Parallel application development](ANWENDUNGSMODULE_20261231.md) · [Lab](SICHERHEITSLABOR_20261231.md).

[Back to README](../README.md) · [Deutsch](DOKUMENTATION_DE.md) · **English**

Modular, database-driven software supporting legal guardianship in Germany. The project combines case management with transparency and participation for people under guardianship.

**Developer:** Destiny Rai-Ko Pulvermacher  
**License:** [Pulvermacher Open Research License (PORL 1.0)](../LICENSE)  
**Development methodology:** Bottom-up  
**Status:** 27 December 2026, 18:30:27 CET – phase 2B, migrations 001–025; practice SQL and legal XML foundation technically tested. DB-10 partially implemented; DB-11 and domain acceptance pending. Not a production application.

**Roles:** Destiny Rai-Ko Pulvermacher is responsible for architectural decisions, requirements and development priorities; **ChatGPT is used as an AI programmer** for technical implementation, code generation, testing, error analysis, fixes and documentation. No independent domain, legal or security acceptance.

[Timestamped development history, commits, failures and retests](ENTWICKLUNGSHISTORIE.md). Project started 22 Dec 2026 at 12:50:07 CET; first database migration at 13:03:39 CET. Snapshot: 119 workflow run IDs, 106 successful and 13 failed on their latest attempts.

[Project status](PROJEKTSTATUS.md) · [Roadmap](ROADMAP.md) · [Requirements matrix](ANFORDERUNGEN.md) · [MySQL integration test](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51072989049)

## 1. Background and goal

The starting point was a beta-test request from Adrian Beer, developer of Sozialhilfe-Assistent 2.0. BetreuungsSystem is an independent development. On 25 December 2026 at 23:31:27 CET Adrian explicitly authorized public GitHub publication of his then-current SGB XII assistant by email. Only the unchanged HTML baseline is archived separately; the remaining test package stays private. [Provenance, exact permission and checksum](../baseline/sozialhilfe-assistent-2.0/README.md). Publication does not change authorship or SQL implementation.

The three reproduced findings motivate the central database (see [problem statement](PROBLEMBESCHREIBUNG.md)). Adrian's domain roadmap is integrated in [our roadmap](ROADMAP.md#integration-der-sozialhilfemanager-roadmap--social-assistance-manager-roadmap-integration), mapping twelve groups to existing SQL touchpoints and outstanding domain/application work. [Data structure plan](../database/SOCIAL_ASSISTANCE.md). Separate practitioner priority catalog pending; no new migration or production integration.

The developer combines IT training with personal experience from the perspective of a person under guardianship. The goal is a canonical data foundation for guardianship offices and individualized authorized client access: application status, financial overview, documents, appointments, communication and controlled amendment requests.

## 2. Architecture and development methodology

Development proceeds bottom-up: identities and relationships, data integrity, history, authorization structure and extensibility form the foundation. Backend, authentication, application functions and user interfaces follow.

A person has a unique identity within an organization. User account, guardianship case, application, contract and external file references are separate objects. New modules use the canonical data store instead of creating parallel personal master records. The business validity of information is not determined solely by its import time.

```mermaid
flowchart TD
    G["Guardian / guardianship office"] --> W
    C["Client / enrolled device"] --> W
    M["PWA / smartphone app (planned)"] --> W
    W["Web server / HTTPS 443"] --> A["Python / FastAPI (planned)"]
    A --> R["Identity, case rights, module rights, domain services"]
    R --> F["Private network / firewall"]
    F --> D[("Separate MySQL server")]
    R --> S["Protected document store"]
    R -. optional .-> KI["Read-only LLM status assistant"]
```

Physical server separation, production authentication, API, protected document storage and apps are target architecture, not a verified deployment. The MySQL foundation is implemented.

[Architecture](ARCHITEKTUR.md) · [Domain data model](DATENMODELL.md) · [Security architecture](SICHERHEIT.md)

## 3. Current development status

[Roadmap 2](ROADMAP_BETREUUNGSPRAXIS.md) · [Practice SQL (016–023)](../database/PRACTICE.md) · [CI #111 – SQL 016–023](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52004298763). 68 new tables extend the unchanged 001–015 schema.

**Database self-check (024):** 1,746 stable field codes, 17 error types, five diagnostic tables, automatic write guards, schema checks and candidate preflight. [Details](../database/INTEGRITY.md) · [Field codes](../database/FIELD_CODES.csv) · [CI #114 – 024](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52006386651). No production deployment.

| Metric | Current inventory |
| --- | ---: |
| SQL migrations | 25 |
| Database tables | 170 |
| Triggers (static SQL inventory) | 829 |
| Stored procedures | 23 |
| SQL functions | 4 |
| Views | 10 |
| Registered field codes | 1,819 |
| Original legal archives / norm and structure records | 7 / 3,988 |
| Institution types | 43 |
| Court duty categories | 17 |
| Catalog modules | 25 |
| Form families | 93 |
| Semantic reuse policies | 29 (27 active) |
| Original BA PDFs inspected locally | 15 |
| PDF fields recorded | 1,341 |
| Initial mapping candidates | 64 |
| OpenAPI paths / operations (draft) | 24 / 26 |
| Prior MySQL test groups + legal-data stages | 15 + 2 |

The historical 014 baseline (14 migrations and twelve test groups) passed in the [documented MySQL 8.4 integration run](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51072989049). The case fixtures remain fictional. Current evidence: [CI #119](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/52144855603) passed the deep MySQL check on 27 Dec 2026 at 18:29:16 CET (`PASS 170 1819 0`), including seven actual law archives and four emergency-draft norm references. Additional SQL-object totals are derived statically from migrations 001–025. Domain, operational, legal and security acceptance of the complete application remains pending.

### Test and failure history

On 23 Dec 2026, all 103 historical GitHub Actions runs from 22 Dec 2026 were reviewed: 93 successful and 10 failed. In all ten failures the migration failed and consistency tests were skipped. Three incident groups were documented from corrective diffs: corrupted JSON path literal (007), damaged regular expression (010), and reserved column name (012). Retests #38, #65 and #79 and the latest reviewed full run #103 succeeded. No new test run was launched for this review. Full evidence, causes, limitations and mandatory future failure reporting: [Test and failure history](TESTHISTORIE.md).

**Full repeat test – 23 Dec 2026, 11:07–11:08 UTC:** [CI #103, Versuch 2 / attempt 2](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51122656574/job/158530310027) succeeded, MySQL 8.4.13, 14/14 migrations and 12/12 test groups passed (original job log reviewed). The tested SQL/test code matched main until migration 015; only documentation changed since tested commit `43afa725`. All ten historical error messages are now confirmed directly from logs: MySQL 1064 (42000). No new SQL fix was needed; the three earlier fixes and their before/after details are documented in the test history. No claim about unimplemented features or complete production security.

Migration 015 is a tested partial DB-05 increment: `supported_locales` (one new table), locale foreign keys replacing DE/EN ENUMs in `labels` and `users.preferred_locale`, and the `localized_labels` view with German fallback. 35 Russian system labels extend the existing 35 German and 35 English entries (105 translations). The machine key and fictional case remain unchanged. Bulgarian was added as a temporary test record and rolled back. Remaining bilingual domain catalogs, full UI/API localization and professionally reviewed translations are pending. [Details](../database/LOCALES.md) · [CI #105](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51318555856).

Main-branch retest: [CI #106 – main](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51319053220/job/158537268412) – 15/15 migrations and 13/13 test groups passed.

## 4. Implemented database domains

Counts in this table describe cumulative schema increments, not separate databases.

| Migration | Scope | Total tables |
| --- | --- | ---: |
| 001–002 | Organizations, users, permissions, persons, cases, applications, confirmed history, import, status, documents, communication and audit | 17 |
| 003 | Financial snapshots, funds requests and status history; no automatic disbursement | 20 |
| 004 | Contacts, residence history, regions, authorities and jurisdiction assignments | 27 |
| 005 | Configurable institution types and versioned custom fields | 31 |
| 006 | Court duties, consent reservations, support and separate module activation | 38 |
| 007–009 | Official form families, template/field/release model, administration, insurance and tax catalogs, BA manifest | 51 |
| 010 | Typed, versioned, confirmed facts with provenance, business validity and reuse policies | 54 |
| 011–012 | Profile, physicians/care network, employment, benefits, health, disability/care grade, household, tasks, correspondence, contracts, bank accounts, ledger and court intake | 76 |
| 013 | Privacy/disclosure review, insurance contract identity, checked transfer with conflict rationale and output guard | 81 |
| 014 | Logical case addresses, typed current or historical QR data targets, recipient-bound random references, hash storage, expiry, revocation and redemption log | 86 |
| 015 | Dynamic locale registry, locale foreign keys, Russian system labels and fallback view | 87 |
| [16](../database/migrations/016_practice_initiatives.sql) | Initiative core | 95 |
| [17](../database/migrations/017_practice_initiative_links.sql) | Typed links | 104 |
| [18](../database/migrations/018_practice_inbox_workflows.sql) | Inbox/workflows | 115 |
| [19](../database/migrations/019_practice_profile_timeline.sql) | Profile/timelines | 122 |
| [20](../database/migrations/020_practice_client_accounting.sql) | Client accounting | 128 |
| [21](../database/migrations/021_practice_office_remuneration.sql) | Office remuneration | 133 |
| [22](../database/migrations/022_practice_participation_documentation.sql) | Participation/documentation | 144 |
| [23](../database/migrations/023_practice_rules_integrations.sql) | Rules/integrations | 155 |
| [24](../database/migrations/024_integrity_self_check.sql) | Self-check and field codes | 160 |
| [25](../database/migrations/025_legal_xml_foundation.sql) | Legal sources, versioned original XML, norm references and error journal | 170 |

Court duties, practical support, module activation and technical permissions remain separate. Configurable institutions and form fields can be extended once the generic API/UI is implemented; new domain functionality may still require dedicated logic. Application history uses a confirmed predecessor chain; reusable facts have their own effective-date history. Unreviewed retroactive or competing corrections are not automatically merged.

## 5. PDF and application integration

Fifteen official Jobcenter PDFs (October 2026 version) were downloaded unmodified and technically examined locally. 1,341 fields and 64 initial mapping candidates were documented. HA and WBA were tested with eight fictional inputs each; SV was blocked because of an embedded attachment. Original PDF binaries are not part of the public repository.

Complete field mapping, required-field/context validation, protected template approval, rendering and authorized submission remain pending. Tax calculation, ELSTER submission and external bank access are not implemented.

[PDF forms](../database/PDF_FORMS.md) · [BA form analysis and import](../forms/README.md) · [Administration and tax catalogs](../database/ADMINISTRATION_TAX.md) · [Reusable facts](../database/REUSABLE_FACTS.md)

## 6. Planned and partially implemented features

| Feature | Function | Status |
| --- | --- | --- |
| F1–F2 | Installable PWA; dedicated Android/iOS apps if needed | Planned |
| F3 | Financial overview and funds request with reason and status | SQL foundation present; portal/API pending |
| F4 | Optional LLM status assistant through a controlled, minimized read interface | Draft; disabled by default |
| F5–F10 | Institutions, individual modules, form management, administration/tax and reuse | SQL foundation present; application pending |
| F11 | Extended profile and court intake | SQL foundation present |
| F12 | Privacy and consistency checking | SQL foundation present |
| F13 | Targeted QR data sharing | SQL foundation present; more target adapters and display pending |
| F14 | Device-bound, cross-device QR sign-in | Planned, separate from QR data references |
| F15 | Client amendment requests | Planned; seven-day review target, retain pending thereafter, no automatic approval |
| F16 | Cryptographic hardware key for guardian authentication | Planned; standard and step-up intervals TBD |
| F17 | Dynamic multilingual support | DE/EN/RU system labels tested; remaining domain catalogs and UI pending |
| F18 | Physically separate servers and deployment architecture | Planned |
| F19 | Transparency, participation and office administration | SQL foundation present; application pending |
| F20 | Archiving, privacy and operational continuity | Partial SQL foundation present; operational policy pending |

Clients must not receive direct MySQL access. QR data sharing should disclose only specifically authorized information, without personal plaintext in the QR code. QR sign-in, enrollment and device loss require separate authentication and recovery workflows. Machine keys should remain language-independent and additional languages should be possible without duplicating personal records.

[Requirements matrix covering all 28 substantive sections](ANFORDERUNGEN.md)

## 7. Roadmap

| Phase | Task | Status |
| --- | --- | --- |
| 0 | Project, license and baseline analysis | Complete |
| 1 | Domain data model | Approved for implementation |
| 2A | SQL foundation 001–014 | Implemented, integration test passed |
| 2B | Further database foundations and domain acceptance | Pending; next development stage |
| 3 | Python/FastAPI, central authorization and data resolver | Planned |
| 4 | Closed enrollment, devices, QR sign-in, hardware MFA, sessions | Planned |
| 5 | Independent HTML/CSS/JavaScript modules | Planned |
| 6 | Complete PDF mapping, import, consistency, rendering and release | Planned |
| 7 | Office and client portals, finances, participation, languages | Planned |
| 8 | Separate servers, networking, backup, privacy and system tests | Planned |
| 9 | Controlled pilot and release decision | Planned |

Phase 2B contains eleven work packages (DB-01 through DB-11): identity and rights, history, context, amendment requests, dynamic locales, authentication metadata, audit/archive, additional QR/notification targets and final checks, plus the current development focus DB-10 (fundamental rights, legal norms, versions, applicability and verified legal sources) and DB-11 (real form field analysis across relevant jurisdictions and social providers). Defined legal and form coverage must be reviewed before phase 3. DB-10 is partly implemented and technically tested through migration 025; DB-11 remains pending. No legal domain acceptance or automatic legal determination. [DB-10 / DB-11](ROADMAP.md#phase-2b--rechtsgrundlagen-und-formularfelder--legal-foundation-and-form-fields).

[Roadmap and work packages](ROADMAP.md) · [Development plan](ENTWICKLUNGSPLAN.md) · [Program flowcharts (PAP)](PAP.md)

### Planned independent language packs (F17-LP)

Planned extension F17-LP: a separate GitHub project for installable language packs (proposed name `BetreuungsSystem-LanguagePacks`). German and English remain the core project's reference languages; machine keys remain language-independent. Packs contain locale identifiers, translations and version/compatibility metadata, import into the existing canonical MySQL database and do not create a separate personal-data store. Additional languages can be developed and released independently from the core project. Example packs: Arabic (ar), French (fr), Danish (da), Dutch (nl), and individual Slavic languages such as Russian (ru), Bulgarian (bg), Polish (pl), Ukrainian (uk) and Czech (cs). The separate repository and package importer are not implemented yet; they extend the tested DB-05 pilot rather than replacing it. [Roadmap](ROADMAP.md#f17-lp--separates-github-projekt-für-sprachpakete--separate-github-project-for-language-packs).

**External static review EXT-001:** DeepSeek confirms the dynamic locale architecture from migration 015 and test code without executing MySQL independently. ChatGPT reverified CI #106 success. Persistent pack installation, updates, compatibility manifest, completeness/fallback coverage, contract tests, RTL and domain translation remain pending in F17-LP. [Test history](TESTHISTORIE.md).

### Refined practitioner requirements (23 December 2026)

- **Security F16:** Protected changes require specific cryptographic primary-key approval. Store backup separately with additional password and mandatory reason; on loss revoke primary and replace both credentials plus backup password, invalidate old access and log events on the database host. Local AI may only read authorized facts and prepare proposals; canonical changes require authorized staff. Separate service roles for proposals and audit.
- **F13/F14:** Enrolled client app with account/device binding, confirmed contact number, authorized request and explicit office approval; QR data reference valid for at most 60 minutes. QR sign-in for staff, separate from data release and hardware write approval.
- **F7/F19:** Per task, distinguish self-directed action, preference for assistance/delegation, or need for more extensive help. Separate capability and wishes from court-assigned duties and technical access.
- **F12:** Disclose facts from other mandate areas for an application only after checking concrete legal basis, purpose and any required separate consent/confidentiality release; check evidence and revocation.
- **F15/F4:** Do not auto-approve or delete proposals after seven days; retain pending for staff return, clarify discrepancies and approve the exact change.
- **Practitioner catalog:** Must/should/could requirements requested from office, not yet received; map to SQL, outstanding features and tests when received.

Reuse existing SQL foundations for support profiles, privacy (013) and QR data references (014). New application steps and acceptance tests are planned, not implemented. [Roadmap](ROADMAP.md) · [PAP](PAP.md) · [Security](SICHERHEIT.md).

## 8. Security and privacy architecture

The goal is closed enrollment by authorized guardianship offices, verified account/person/device association and case-specific authorization for every operation. Public access only through required application services; no public MySQL or root-manager interface. Hardware keys, session revocation and recovery are planned. Domain administration is not system root access.

Retention and deletion are defined by purpose; encrypted backups, recovery, minimized API responses, logs/caches and controlled exports require testing before production. No security assurance without verified implementation and acceptance.

[Security architecture](SICHERHEIT.md) · [Privacy and consistency](../database/PRIVACY_TRANSFER_CONSISTENCY.md) · [QR data references](../database/QR_REFERENCE_ADDRESSES.md)

## 9. Technical documentation

| Project planning | Database and domain modules |
| --- | --- |
| [Current project status](PROJEKTSTATUS.md) | [Database documentation](../database/README.md) |
| [Architecture](ARCHITEKTUR.md) | [Data dictionary – complete table index](../database/DATA_DICTIONARY.md) |
| [Requirements matrix](ANFORDERUNGEN.md) | [SQL migrations](../database/migrations) |
| [Roadmap](ROADMAP.md) | [MySQL tests](../tests/mysql) |
| [Development plan](ENTWICKLUNGSPLAN.md) | [Finance module](../database/FINANCE.md) |
| [Program flowcharts](PAP.md) | [Contacts, regions and authorities](../database/CONTACTS_REGIONS.md) |
| [Domain data model](DATENMODELL.md) | [Configurable institutions](../database/INSTITUTIONS.md) |
| [Historical baseline analysis](BESTANDSANALYSE.md) | [Court duties and modules](../database/GUARDIANSHIP_MODULES.md) |
| [Historical model tests](PHASE1_TESTFAELLE.md) | [Official PDF forms](../database/PDF_FORMS.md) |
| [Security architecture](SICHERHEIT.md) | [Administration and tax](../database/ADMINISTRATION_TAX.md) |
| [LLM API draft](KI_API.md) | [Reusable facts](../database/REUSABLE_FACTS.md) |
| [OpenAPI contract – draft](../api/openapi.json) | [Profile and intake](../database/CLIENT_PROFILE_INTAKE.md) |
| [BA PDF analysis](../forms/README.md) | [Privacy and consistency](../database/PRIVACY_TRANSFER_CONSISTENCY.md) |
| [GitHub test run](https://github.com/RaikoPulvermacher/BetreuungsSystem/actions/runs/51072989049) | [QR data references](../database/QR_REFERENCE_ADDRESSES.md) |

Domain detail files are predominantly bilingual or contain English summaries. The OpenAPI contract is a specification, not an existing running FastAPI service.

## 10. Documentation maintenance and license

The two independent Markdown documents [DOKUMENTATION_DE.md](DOKUMENTATION_DE.md) (German) and [DOCUMENTATION_EN.md](DOCUMENTATION_EN.md) (English) have equivalent content and must be maintained together in the same commit for every new feature, migration or relevant status change. Inventory counts, implementation status, test evidence and links must agree. Update affected detailed documents, roadmap, flowcharts and data dictionary as part of the same work package. No PDF is required for these documents. The single root [README.md](../README.md) links to both languages.

Original project materials use the unchanged [PORL 1.0](../LICENSE) from the [PORL repository](https://github.com/RaikoPulvermacher/PORL). Third-party materials are not relicensed. PORL was originally designed for research materials; its explicit software licensing scope will be clarified before a later release.

**Do not publish real personal data, credentials, production logs, backups or database files. Development and testing use exclusively fictional data.**
