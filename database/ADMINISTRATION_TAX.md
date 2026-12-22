# F9 – Offene Verwaltungs-, Versicherungs- und Steuerformulare / Open administration, insurance and tax forms

## Umfang / Scope

Migration 008 ergänzt sechs Tabellen (51 insgesamt). Der Startkatalog umfasst 43 Institutionentypen, 86 Formulargruppen, 12 Fachbereiche, 27 Rechtsgrundlagen-Tags, 29 semantische Datenschlüssel und 25 Module. / Six additional tables (51 total): 43 institution types, 86 form families, 12 domains, 27 legal reference tags, 29 semantic keys and 25 modules.

DE: Keine abschließende Liste aller realen Behörden oder Formulare. Neue Behörden, Versicherungen, Fachbereiche, Rechtsgrundlagen, Formulare und Quellen werden durch Datensätze ergänzt. Keine leeren Platzhalterspalten notwendig. Neue Institutionen nutzen die bestehende frei erweiterbare Typstruktur; regionale Stellen bleiben im Institutionsverzeichnis. Formulargruppen können mehreren Institutionstypen, Fachbereichen und Rechtsgrundlagen zugeordnet werden. Die bisherige primäre Institution bleibt kompatibel. Rechtsgrundlagen sind navigierbare Tags und keine automatische Zuständigkeit, Anspruchsprüfung oder Rechtsberatung.

EN: Not an exhaustive list of real authorities or forms. New authorities, insurers, domains, legal references, form families and sources are added as records, not empty placeholder columns. Existing configurable institution types remain; local offices belong to the institution directory. Form families can relate to multiple institution types, domains and legal references. Legal tags do not establish jurisdiction, eligibility or legal advice.

## Katalogergänzungen / Added catalog entries

| Code | Deutsch | English | Fachbereich / Domain | Rechts-Tag / Law tag |
|---|---|---|---|---|
| alg1 | Arbeitslosengeld – Antrag | Unemployment benefit application | employment | sgb3 |
| alg1_change | Arbeitslosengeld – Veränderungsmitteilung | Unemployment benefit change notification | employment | sgb3 |
| vocational_training | Berufsausbildungsbeihilfe | Vocational training assistance | employment | sgb3 |
| employment_support | Förderung beruflicher Weiterbildung | Vocational training support | employment | sgb3 |
| sgb12_care | Hilfe zur Pflege | Care assistance | health | sgb12 |
| sgb12_health | Hilfen zur Gesundheit | Health assistance | health | sgb12 |
| sgb12_social | Hilfe in besonderen Lebenslagen | Assistance in special circumstances | social_security | sgb12 |
| sgb9_participation | Eingliederungshilfe / Teilhabeleistungen | Participation assistance | housing | sgb9 |
| sgb9_rehab | Medizinische oder berufliche Rehabilitation | Medical or vocational rehabilitation | pension | sgb9 |
| sgb14_compensation | Soziale Entschädigung | Social compensation | social_security | sgb14 |
| sgb10_file_access | Akteneinsicht / Anforderung von Akten | File access request | administrative_procedure | sgb10 |
| sgb10_hearing | Stellungnahme zur Anhörung | Response to administrative hearing | administrative_procedure | sgb10 |
| sgb10_review | Überprüfungsantrag | Review request | administrative_procedure | sgb10 |
| sgb10_correction | Berichtigung von Sozialdaten | Correction of social data | administrative_procedure | sgb10 |
| social_objection | Widerspruch gegen Sozialleistungsbescheid | Objection to social benefit decision | administrative_procedure | sgg |
| social_court_claim | Sozialgerichtliches Verfahren | Social court proceedings | court | sgg |
| social_information | Beratung und Auskunft zu Sozialleistungen | Social benefits information request | administrative_procedure | sgb1 |
| social_insurance_status | Sozialversicherungsrechtliche Statusklärung | Social insurance status clarification | employment | sgb4 |
| health_exemption | Zuzahlungsbefreiung | Co-payment exemption | health | sgb5 |
| health_sickpay | Krankengeld | Sickness benefit | health | sgb5 |
| health_aid | Hilfsmittelversorgung | Medical aids | health | sgb5 |
| health_membership | Mitgliedschaft und Familienversicherung | Membership and family insurance | health | sgb5 |
| care_grade | Pflegegrad und Begutachtung | Care grade and assessment | health | sgb11 |
| care_allowance | Pflegegeld / Pflegesachleistungen | Care allowance / care services | health | sgb11 |
| care_relief | Verhinderungs- und Kurzzeitpflege | Respite and short-term care | health | sgb11 |
| accident_benefits | Leistungen nach Arbeitsunfall | Occupational accident benefits | insurance | sgb7 |
| pension_disability | Erwerbsminderungsrente: ergänzende Angaben | Disability pension: supplementary information | pension | sgb6 |
| pension_survivor | Hinterbliebenenrente | Survivor pension | pension | sgb6 |
| kindergeld | Kindergeld | Child benefit | family | estg |
| kindergeld_child | Kindergeld – Anlage Kind | Child benefit – child annex | family | estg |
| kinderzuschlag | Kinderzuschlag | Supplementary child benefit | family | bkgg |
| kinderzuschlag_child | Kinderzuschlag – Anlage Kind | Child supplement – child annex | family | bkgg |
| parental_allowance | Elterngeld | Parental allowance | family | beeg |
| youth_assistance | Hilfen zur Erziehung | Child and youth assistance | family | sgb8 |
| education_grant | BAföG | Student financial assistance | employment | bafoeg |
| housing_renewal | Wohngeld – Weiterleistung | Housing benefit renewal | housing | wogg |
| registration_certificate | Meldebescheinigung | Registration certificate | identity | bmg |
| residence_registration | Wohnsitz an- oder ummelden | Residence registration | identity | bmg |
| identity_document | Personalausweis / Reisepass | Identity card / passport | identity | – |
| civil_certificate | Personenstandsurkunde | Civil status certificate | identity | – |
| residence_permit | Aufenthaltstitel | Residence permit | identity | aufenthg |
| vehicle_registration | Kfz-Zulassung | Vehicle registration | other | – |
| public_admin_request | Allgemeine Verwaltungsanfrage | General administrative request | administrative_procedure | vwvfg |
| guardianship_initial | Anfangsbericht und Vermögensverzeichnis | Initial report and asset inventory | court | bgb |
| guardianship_accounting | Rechnungslegung Betreuung | Guardianship accounting | court | bgb |
| guardianship_final | Schlussbericht | Final guardianship report | court | bgb |
| guardianship_approval | Antrag auf gerichtliche Genehmigung | Court approval request | court | famfg |
| broadcast_exemption | Befreiung oder Ermäßigung Rundfunkbeitrag | Broadcast contribution exemption | other | – |
| private_health_claim | Kostenerstattung PKV | Private health reimbursement | insurance | vvg |
| private_care_claim | Leistungsantrag private Pflegeversicherung | Private care insurance claim | insurance | vvg |
| liability_claim | Schadenmeldung Haftpflichtversicherung | Liability insurance claim | insurance | vvg |
| legal_cover | Rechtsschutz-Deckungsanfrage | Legal expenses coverage request | insurance | vvg |
| insurance_change | Vertragsänderung Versicherung | Insurance policy change | insurance | vvg |
| insurance_claim | Allgemeine Schaden- oder Leistungsanzeige | General insurance claim | insurance | vvg |
| tax_est1a | Einkommensteuer – ESt 1 A | Income tax return – ESt 1 A | tax | estg |
| tax_n | Einkommensteuer – Anlage N | Income tax – employment income annex N | tax | estg |
| tax_r | Einkommensteuer – Anlage R | Income tax – pensions annex R | tax | estg |
| tax_v | Einkommensteuer – Anlage V | Income tax – rental income annex V | tax | estg |
| tax_kap | Einkommensteuer – Anlage KAP | Income tax – investment income annex KAP | tax | estg |
| tax_kind | Einkommensteuer – Anlage Kind | Income tax – child annex | tax | estg |
| tax_vorsorge | Einkommensteuer – Anlage Vorsorgeaufwand | Income tax – insurance and pension contributions | tax | estg |
| tax_sonderausgaben | Einkommensteuer – Anlage Sonderausgaben | Income tax – special expenses | tax | estg |
| tax_agb | Einkommensteuer – außergewöhnliche Belastungen | Income tax – extraordinary expenses | tax | estg |
| tax_haushalt | Einkommensteuer – haushaltsnahe Aufwendungen | Income tax – household-related expenses | tax | estg |
| tax_lodi | Lohnsteuer-Ermäßigung | Wage tax allowance application | tax | estg |
| tax_einspruch | Einspruch gegen Steuerbescheid | Tax assessment objection | tax | ao |
| tax_deadline | Antrag auf Fristverlängerung | Tax filing extension request | tax | ao |
| tax_data_access | Beleg- und Steuerdatenabruf (Autorisierung) | Tax record retrieval (authorization) | tax | ao |

DE: SGB X ist Sozialverwaltungsverfahren und Sozialdatenschutz, kein eigener Leistungsantrag. Für Anhörung, Überprüfung und Akteneinsicht sind Verfahrensgruppen angelegt, die mit unterschiedlichen Sozialleistungsträgern verknüpft werden können. Widersprüche sind zusätzlich mit SGG verknüpft. Nicht für jede Gruppe existiert ein einheitlicher amtlicher PDF-Vordruck; Freitext- oder Portalvorgänge können eigene spätere Adapter benötigen. Rechts-Tags, tatsächliche Zuständigkeit und amtliche Vorlage vor Einsatz fachlich prüfen. / SGB X is social administrative procedure and data protection, not an independent benefit application. Hearing, review and file-access procedure families support multiple providers. Objections additionally reference SGG. Not all groups have uniform official PDFs; text or portal workflows may need adapters. Verify legal tags, jurisdiction and actual source before use.

## Steuererklärung / Tax return preparation

DE: Die umgangssprachliche Lohnsteuererklärung wird als persönliche Einkommensteuererklärung (ESt 1 A) mit Anlagen (N für Arbeitslohn, R für Renten, V für Vermietung, KAP, Kind, Vorsorgeaufwand, Sonderausgaben, außergewöhnliche Belastungen, haushaltsnahe Aufwendungen) modelliert. Zusätzlich Lohnsteuer-Ermäßigung, Einspruch, Fristverlängerung und autorisierter Datenabruf als eigene Gruppen. Keine Steuerberechnung, keine automatische rechtliche Einstufung der Aufwendungen, keine Steuerberatung oder Übermittlung. Die zulässigen Tätigkeiten des Betreuers sind konkret anhand des Aufgabenkreises, der einschlägigen Befugnisse und der steuerrechtlichen Anforderungen zu prüfen; technische Modulfreigabe ersetzt keine Befugnis.

EN: Personal income tax return (ESt 1 A) and annexes (N wages, R pensions, V rent, KAP, child, pension contributions, special expenses, extraordinary expenses, household-related expenses) are modeled as separate families, plus wage tax allowance, objections, extensions and authorized data retrieval. No tax calculation, automatic deductibility determination, advice or submission. Guardian authorization and applicable tax requirements must be verified; module activation is not a legal authorization.

- Module `tax_preparation`: default off; independent office/portal activation with case permissions.
- Annual tax forms use `period_policy='calendar_year'` and explicit `reporting_year` on each template revision. PDF publication date is not the assessment year. Database rejects missing/unexpected template reporting years and mismatched annual application periods. A policy cannot be changed once a template exists. / Jährliche Formulare enthalten ein explizites Veranlagungsjahr; Datenbank weist eine unpassende Antragsperiode zurück.
- A case application with annual dates from 1 January to 31 December can group ESt 1 A and multiple annex fills for that person. Backend must enforce actual assessment year, authorized co-assessment/third-party data handling, completeness, revision consistency and compatible annexes; joint filing workflow not implemented.
- Tax identification number, tax number, gross wage, withheld taxes, pension receipts, insurance contributions and documented expenses are semantic keys only, no actual client tax records. Store amounts in integer cents; later validate tax-year-specific formats, rounding, official data sources and calculations.
- Future ELSTER adapter: official ERiC interface is a C library. Official developer registration, testing, compatible version, secure credentials and explicit submission authorization required. No account login, external connection, calculation or submission implemented. / Geplanter ELSTER-Adapter: offizielle ERiC-Schnittstelle, Herstellerregistrierung, Tests und sichere autorisierte Übermittlung erforderlich. Keine Implementierung oder Zugangsdaten.

## Offizielle Einstiegsquellen / Official discovery sources

- [Bundesportal](https://verwaltung.bund.de/) – discover federal, state and municipal services.
- [Bundesagentur Downloadverzeichnis](https://www.arbeitsagentur.de/arbeitslos-arbeit-finden/downloads-arbeitslos-arbeit-finden)
- [Familienkasse Kindergeld](https://www.arbeitsagentur.de/familie-und-kinder/downloads-familie-und-kinder/formulare-kindergeld), [Kinderzuschlag](https://www.arbeitsagentur.de/familie-und-kinder/downloads-familie-und-kinder/formulare-kinderzuschlag)
- [ELSTER Formularverzeichnis](https://portal.elster.de/eportal/formulare-leistungen/alleformulare), [Bundesfinanzverwaltung FMS](https://www.formulare-bfinv.de/), [ERiC Entwickler](https://www.elster.de/eportal/infoseite/entwickler)
- [SGB X](https://www.gesetze-im-internet.de/sgb_10/), [§ 25 SGB X](https://www.gesetze-im-internet.de/sgb_10/__25.html), [§ 5 StBerG](https://www.gesetze-im-internet.de/stberg/__5.html).

DE: Quellverzeichnis ist Startpunkt für kontrollierten Import und spätere manuelle/automatische Quellenprüfung; kein automatischer Abruf oder Zugriff auf externe Accounts. Einzelne Gesetzes-/Formularlinks und örtliche Eignung vor Verwendung prüfen. Migration 008 enthielt keine PDF-Dateien; die lokale BA-Formularprüfung folgte bei 009. Keine echten Steuerdaten oder Originaldateien von Adrian hinzugefügt. / Catalog is a starting point for controlled imports and subsequent review, not automatic downloads or external account access. Verify individual legal/form URLs and regional applicability before use. Migration 008 included no PDF files; local BA inspection followed in 009. No real tax data or Adrian originals added.

## Datenmodell / Data model

- `form_domains` – flexible Fachbereiche / flexible business domains
- `legal_basis_catalog` – rechtliche Referenztags / legal reference tags
- `form_family_domains` – Mehrfachzuordnung / many-to-many domains
- `form_family_legal_bases` – Mehrfachzuordnung / many-to-many legal references
- `form_family_institution_types` – Mehrfachzuordnung / many-to-many eligible institution types
- `form_catalog_sources` – konfigurierbare Einstiegsquellen / configurable source directories

Backend: serverseitige Fachbereichssuche, aktuelle Vorlagen, Quellenfreigaben, Zuständigkeit und Berechtigungsmatrix. Neue Fachmodule erfordern Implementierung; eine Katalogzeile ist kein laufender elektronischer Dienst. Keine beliebigen Skripte oder frei ausführbaren Konfigurationsdaten. / Server-side discovery, validated current templates, sources, jurisdiction and grants. New functional modules need implementation; a catalog record is not a live electronic service. No executable config scripts.
