-- Migration 011: Extended client profile, support network and office work.
-- Erweitertes Klientenprofil, Hilfenetzwerk und Büroorganisation. Fictional data only in tests.
SET NAMES utf8mb4;
SET time_zone='+00:00';

CREATE TABLE client_network_role_types (
 role_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 label_de VARCHAR(240) NOT NULL,
 label_en VARCHAR(240) NOT NULL,
 health_sensitive BOOLEAN NOT NULL DEFAULT TRUE,
 active BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;
INSERT INTO client_network_role_types(role_code,label_de,label_en,health_sensitive) VALUES
 ('general_practitioner','Hausarzt / Hausärztin','General practitioner',1),
 ('specialist','Facharzt / Fachärztin','Medical specialist',1),
 ('psychiatrist','Psychiater / Psychiaterin','Psychiatrist',1),
 ('psychologist','Psychologe / Psychologin','Psychologist',1),
 ('psychotherapist','Psychotherapeut / Psychotherapeutin','Psychotherapist',1),
 ('hospital','Klinik / Krankenhaus','Hospital',1),
 ('pharmacy','Apotheke','Pharmacy',1),
 ('nursing_service','Ambulanter Pflegedienst','Outpatient nursing service',1),
 ('care_home','Pflegeeinrichtung','Care home',1),
 ('assisted_living','Betreutes Wohnen','Assisted living',1),
 ('outpatient_support','Ambulante Betreuung / Assistenz','Outpatient support',1),
 ('day_centre','Tagesstätte','Day centre',1),
 ('rehabilitation','Rehabilitationseinrichtung','Rehabilitation provider',1),
 ('social_worker','Sozialarbeiter / Sozialarbeiterin','Social worker',1),
 ('employment_support','Arbeitsbegleitung / Werkstatt','Employment support / workshop',1),
 ('trusted_person','Vertrauensperson','Trusted person',0),
 ('legal_guardian','Gerichtlich bestellter Betreuer (Kontakt)','Court-appointed guardian (contact)',0),
 ('voluntary_support','Freiwillige Unterstützung','Voluntary support',0),
 ('employer','Arbeitgeber','Employer',0),
 ('other','Sonstige Ansprechperson','Other contact',1);

CREATE TABLE employment_status_types (
 status_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 label_de VARCHAR(240) NOT NULL,
 label_en VARCHAR(240) NOT NULL,
 active BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;
INSERT INTO employment_status_types(status_code,label_de,label_en) VALUES
 ('unknown','Unbekannt','Unknown'),
 ('employed_fulltime','Vollzeit beschäftigt','Full-time employment'),
 ('employed_parttime','Teilzeit beschäftigt','Part-time employment'),
 ('marginal_employment','Geringfügige Beschäftigung','Marginal employment'),
 ('self_employed','Selbstständig','Self-employed'),
 ('training','Ausbildung / Studium','Training / study'),
 ('unemployed','Arbeitslos','Unemployed'),
 ('not_employed','Nicht erwerbstätig','Not employed'),
 ('retired','Rentner / Rentnerin','Retired'),
 ('workshop','Beschäftigung in Werkstatt','Workshop employment'),
 ('sick_leave','Arbeitsunfähigkeit (Zeitraum)','Sick leave (period)'),
 ('other','Sonstiger Status','Other status');

CREATE TABLE benefit_programs (
 program_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 label_de VARCHAR(240) NOT NULL,
 label_en VARCHAR(240) NOT NULL,
 law_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin,
 active BOOLEAN NOT NULL DEFAULT TRUE,
 FOREIGN KEY (law_code) REFERENCES legal_basis_catalog(law_code)
) ENGINE=InnoDB;
INSERT INTO benefit_programs(program_code,label_de,label_en,law_code) VALUES
 ('sgb2_basic','SGB II – Grundsicherung','SGB II basic income','sgb2'),
 ('sgb3_alg','SGB III – Arbeitslosengeld','SGB III unemployment benefit','sgb3'),
 ('sgb12_living','SGB XII – Hilfe zum Lebensunterhalt','SGB XII subsistence assistance','sgb12'),
 ('sgb12_basic','SGB XII – Grundsicherung im Alter/bei Erwerbsminderung','SGB XII basic income in age/reduced earning capacity','sgb12'),
 ('sgb12_care','SGB XII – Hilfe zur Pflege','SGB XII care assistance','sgb12'),
 ('sgb12_health','SGB XII – Hilfen zur Gesundheit','SGB XII health assistance','sgb12'),
 ('sgb9_participation','SGB IX – Teilhabe / Eingliederungshilfe','SGB IX participation assistance','sgb9'),
 ('sgb5_sickpay','SGB V – Krankengeld','SGB V sickness benefit','sgb5'),
 ('sgb6_pension','SGB VI – Rente','SGB VI pension','sgb6'),
 ('sgb7_benefit','SGB VII – Unfallversicherung','SGB VII accident benefit','sgb7'),
 ('sgb11_care','SGB XI – Pflegeleistungen','SGB XI care benefits','sgb11'),
 ('sgb14_compensation','SGB XIV – Soziale Entschädigung','SGB XIV social compensation','sgb14'),
 ('housing_benefit','Wohngeld','Housing benefit','wogg'),
 ('child_benefit','Kindergeld','Child benefit','estg'),
 ('child_supplement','Kinderzuschlag','Child supplement','bkgg'),
 ('parental_allowance','Elterngeld','Parental allowance','beeg'),
 ('education_grant','BAföG','Education grant','bafoeg'),
 ('other','Sonstige Leistung','Other benefit',NULL);

CREATE TABLE disability_mark_types (
 mark_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 label_de VARCHAR(240) NOT NULL,
 label_en VARCHAR(240) NOT NULL,
 active BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;
INSERT INTO disability_mark_types(mark_code,label_de,label_en) VALUES
 ('G','G','G'),
 ('aG','aG','aG'),
 ('B','B','B'),
 ('H','H','H'),
 ('Bl','Bl','Bl'),
 ('Gl','Gl','Gl'),
 ('RF','RF','RF'),
 ('TBl','TBl','TBl');

-- Named contacts are private and case-bound, public institution directory remains independent.
CREATE TABLE client_network_versions (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 record_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 revision BIGINT UNSIGNED NOT NULL,
 role_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 authority_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 contact_name VARCHAR(240),
 organization_name VARCHAR(240),
 specialty VARCHAR(160),
 practice_address VARCHAR(500),
 telephone VARCHAR(80),
 email VARCHAR(254),
 service_notes VARCHAR(1000),
 valid_from DATE NOT NULL,
 valid_until DATE,
 source_document_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 PRIMARY KEY (organization_id,case_id,client_id,record_id,revision),
 CHECK (revision>0 AND (valid_until IS NULL OR valid_until>=valid_from)),
 CHECK (authority_id IS NOT NULL OR (contact_name IS NOT NULL AND CHAR_LENGTH(TRIM(contact_name))>0) OR (organization_name IS NOT NULL AND CHAR_LENGTH(TRIM(organization_name))>0)),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases(organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships(organization_id,membership_id),
 FOREIGN KEY (organization_id,case_id,source_document_id) REFERENCES documents(organization_id,case_id,document_id),
 FOREIGN KEY (role_code) REFERENCES client_network_role_types(role_code),
 FOREIGN KEY (authority_id) REFERENCES authorities(authority_id)
) ENGINE=InnoDB;

-- Legal guardianship stays in verified court order tables; contact is not proof of appointment.
-- Multiple employment episodes may coexist; no inference of legal capacity or benefit entitlement.
CREATE TABLE client_employment_versions (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 record_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 revision BIGINT UNSIGNED NOT NULL,
 status_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 employer_name VARCHAR(240),
 occupation VARCHAR(160),
 workplace VARCHAR(500),
 weekly_hours DECIMAL(5,2),
 arrangement_note VARCHAR(500),
 valid_from DATE NOT NULL,
 valid_until DATE,
 source_document_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 PRIMARY KEY (organization_id,case_id,client_id,record_id,revision),
 CHECK (revision>0 AND (valid_until IS NULL OR valid_until>=valid_from)),
 CHECK (weekly_hours IS NULL OR weekly_hours BETWEEN 0 AND 168),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases(organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships(organization_id,membership_id),
 FOREIGN KEY (organization_id,case_id,source_document_id) REFERENCES documents(organization_id,case_id,document_id),
 FOREIGN KEY (status_code) REFERENCES employment_status_types(status_code)
) ENGINE=InnoDB;

CREATE TABLE client_benefit_versions (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 record_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 revision BIGINT UNSIGNED NOT NULL,
 program_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 authority_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 benefit_status ENUM('unknown','applied','pending','granted','denied','ended') NOT NULL,
 reference_number VARCHAR(150),
 amount_minor BIGINT UNSIGNED,
 payment_interval ENUM('once','weekly','monthly','yearly','other'),
 review_due DATE,
 valid_from DATE NOT NULL,
 valid_until DATE,
 source_document_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 PRIMARY KEY (organization_id,case_id,client_id,record_id,revision),
 CHECK (revision>0 AND (valid_until IS NULL OR valid_until>=valid_from)),
 CHECK (benefit_status<>'granted' OR (source_document_id IS NOT NULL AND authority_id IS NOT NULL)),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases(organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships(organization_id,membership_id),
 FOREIGN KEY (organization_id,case_id,source_document_id) REFERENCES documents(organization_id,case_id,document_id),
 FOREIGN KEY (program_code) REFERENCES benefit_programs(program_code),
 FOREIGN KEY (authority_id) REFERENCES authorities(authority_id)
) ENGINE=InnoDB;

-- Sensitive records: data minimization, explicit source, separate from GdB.
CREATE TABLE client_health_condition_versions (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 record_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 revision BIGINT UNSIGNED NOT NULL,
 condition_kind ENUM('diagnosis','impairment','support_need','other') NOT NULL,
 condition_label VARCHAR(240) NOT NULL,
 classification_system VARCHAR(40),
 classification_code VARCHAR(60),
 evidence_status ENUM('self_reported','clinical_document','other_document','unknown') NOT NULL,
 functional_notes VARCHAR(1000),
 condition_status ENUM('current','resolved','unknown') NOT NULL,
 valid_from DATE NOT NULL,
 valid_until DATE,
 source_document_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 PRIMARY KEY (organization_id,case_id,client_id,record_id,revision),
 CHECK (revision>0 AND (valid_until IS NULL OR valid_until>=valid_from)),
 CHECK (CHAR_LENGTH(TRIM(condition_label))>0),
 CHECK ((classification_system IS NULL AND classification_code IS NULL) OR (classification_system IS NOT NULL AND classification_code IS NOT NULL)),
 CHECK (evidence_status NOT IN ('clinical_document','other_document') OR source_document_id IS NOT NULL),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases(organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships(organization_id,membership_id),
 FOREIGN KEY (organization_id,case_id,source_document_id) REFERENCES documents(organization_id,case_id,document_id)
) ENGINE=InnoDB;
CREATE TABLE client_disability_decision_versions (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 record_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 revision BIGINT UNSIGNED NOT NULL,
 authority_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 decision_state ENUM('unknown','not_applied','pending','recognized','not_recognized','withdrawn') NOT NULL,
 gdb SMALLINT UNSIGNED,
 decision_date DATE,
 review_due DATE,
 reference_number VARCHAR(150),
 valid_from DATE NOT NULL,
 valid_until DATE,
 source_document_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 PRIMARY KEY (organization_id,case_id,client_id,record_id,revision),
 CHECK (revision>0 AND (valid_until IS NULL OR valid_until>=valid_from)),
 UNIQUE KEY uq_gdb_mark_state (organization_id,case_id,client_id,record_id,revision,decision_state),
 CHECK ((decision_state='recognized' AND gdb IS NOT NULL AND gdb BETWEEN 20 AND 100 AND MOD(gdb,10)=0 AND source_document_id IS NOT NULL AND authority_id IS NOT NULL AND decision_date IS NOT NULL)
 OR (decision_state<>'recognized' AND gdb IS NULL)),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases(organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships(organization_id,membership_id),
 FOREIGN KEY (organization_id,case_id,source_document_id) REFERENCES documents(organization_id,case_id,document_id),
 FOREIGN KEY (authority_id) REFERENCES authorities(authority_id)
) ENGINE=InnoDB;

CREATE TABLE client_disability_decision_marks (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 record_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 revision BIGINT UNSIGNED NOT NULL,
 decision_state ENUM('unknown','not_applied','pending','recognized','not_recognized','withdrawn') NOT NULL DEFAULT 'recognized',
 mark_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 PRIMARY KEY (organization_id,case_id,client_id,record_id,revision,mark_code),
 CHECK (decision_state='recognized'),
 FOREIGN KEY (organization_id,case_id,client_id,record_id,revision,decision_state) REFERENCES client_disability_decision_versions(organization_id,case_id,client_id,record_id,revision,decision_state),
 FOREIGN KEY (mark_code) REFERENCES disability_mark_types(mark_code),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships(organization_id,membership_id)
) ENGINE=InnoDB;

CREATE TABLE client_care_grade_versions (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 record_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 revision BIGINT UNSIGNED NOT NULL,
 authority_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 decision_state ENUM('unknown','not_applied','pending','recognized','not_recognized','withdrawn') NOT NULL,
 care_grade TINYINT UNSIGNED,
 decision_date DATE,
 review_due DATE,
 valid_from DATE NOT NULL,
 valid_until DATE,
 source_document_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 PRIMARY KEY (organization_id,case_id,client_id,record_id,revision),
 CHECK (revision>0 AND (valid_until IS NULL OR valid_until>=valid_from)),
 CHECK ((decision_state='recognized' AND care_grade IS NOT NULL AND care_grade BETWEEN 1 AND 5 AND source_document_id IS NOT NULL AND authority_id IS NOT NULL AND decision_date IS NOT NULL)
 OR (decision_state<>'recognized' AND care_grade IS NULL)),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases(organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships(organization_id,membership_id),
 FOREIGN KEY (organization_id,case_id,source_document_id) REFERENCES documents(organization_id,case_id,document_id),
 FOREIGN KEY (authority_id) REFERENCES authorities(authority_id)
) ENGINE=InnoDB;

-- Actual cohabitation is independent of legal benefit household classification.
CREATE TABLE client_household_member_versions (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 record_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 revision BIGINT UNSIGNED NOT NULL,
 relationship_code VARCHAR(60) NOT NULL,
 person_label VARCHAR(240) NOT NULL,
 birth_year SMALLINT UNSIGNED,
 cohabits ENUM('unknown','yes','no') NOT NULL DEFAULT 'unknown',
 benefit_household_status ENUM('unknown','reported_member','reported_not_member','documented_member','documented_not_member') NOT NULL DEFAULT 'unknown',
 valid_from DATE NOT NULL,
 valid_until DATE,
 source_document_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 PRIMARY KEY (organization_id,case_id,client_id,record_id,revision),
 CHECK (revision>0 AND (valid_until IS NULL OR valid_until>=valid_from)),
 CHECK (CHAR_LENGTH(TRIM(person_label))>0 AND CHAR_LENGTH(TRIM(relationship_code))>0),
 CHECK (birth_year IS NULL OR birth_year BETWEEN 1900 AND 2200),
 CHECK (benefit_household_status NOT IN ('documented_member','documented_not_member') OR source_document_id IS NOT NULL),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases(organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships(organization_id,membership_id),
 FOREIGN KEY (organization_id,case_id,source_document_id) REFERENCES documents(organization_id,case_id,document_id)
) ENGINE=InnoDB;

-- Tasks, appointments and deadlines in one versioned work-item model.
CREATE TABLE case_work_item_versions (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 record_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 revision BIGINT UNSIGNED NOT NULL,
 item_kind ENUM('task','appointment','deadline','follow_up') NOT NULL,
 title VARCHAR(240) NOT NULL,
 item_status ENUM('open','in_progress','done','cancelled') NOT NULL,
 assigned_membership_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 start_at DATETIME(6),
 due_at DATETIME(6),
 timezone_name VARCHAR(64) NOT NULL DEFAULT 'Europe/Berlin',
 sensitive_flag BOOLEAN NOT NULL DEFAULT TRUE,
 valid_from DATE NOT NULL,
 valid_until DATE,
 source_document_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 PRIMARY KEY (organization_id,case_id,client_id,record_id,revision),
 CHECK (revision>0 AND (valid_until IS NULL OR valid_until>=valid_from)),
 CHECK (CHAR_LENGTH(TRIM(title))>0 AND CHAR_LENGTH(TRIM(timezone_name))>0),
 CHECK (item_kind<>'deadline' OR due_at IS NOT NULL),
 CHECK (item_kind<>'appointment' OR start_at IS NOT NULL),
 CHECK (start_at IS NULL OR due_at IS NULL OR due_at>=start_at),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases(organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships(organization_id,membership_id),
 FOREIGN KEY (organization_id,case_id,source_document_id) REFERENCES documents(organization_id,case_id,document_id),
 FOREIGN KEY (organization_id,assigned_membership_id) REFERENCES memberships(organization_id,membership_id)
) ENGINE=InnoDB;

-- Inbox/outbox log, not an automated transmission engine.
CREATE TABLE case_correspondence_versions (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 record_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 revision BIGINT UNSIGNED NOT NULL,
 direction ENUM('incoming','outgoing') NOT NULL,
 channel ENUM('letter','email','fax','secure_portal','phone','in_person','other') NOT NULL,
 correspondence_status ENUM('draft','received','sent','failed','cancelled') NOT NULL,
 subject VARCHAR(240) NOT NULL,
 authority_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 event_at DATETIME(6),
 transmission_reference VARCHAR(150),
 valid_from DATE NOT NULL,
 valid_until DATE,
 source_document_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 PRIMARY KEY (organization_id,case_id,client_id,record_id,revision),
 CHECK (revision>0 AND (valid_until IS NULL OR valid_until>=valid_from)),
 CHECK (CHAR_LENGTH(TRIM(subject))>0),
 CHECK ((direction='incoming' AND correspondence_status='received' AND event_at IS NOT NULL) OR (direction='outgoing' AND correspondence_status IN ('draft','sent','failed','cancelled'))),
 CHECK (correspondence_status<>'sent' OR (event_at IS NOT NULL AND transmission_reference IS NOT NULL)),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases(organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships(organization_id,membership_id),
 FOREIGN KEY (organization_id,case_id,source_document_id) REFERENCES documents(organization_id,case_id,document_id),
 FOREIGN KEY (authority_id) REFERENCES authorities(authority_id)
) ENGINE=InnoDB;

CREATE TABLE client_contract_versions (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 record_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 revision BIGINT UNSIGNED NOT NULL,
 contract_kind VARCHAR(60) NOT NULL,
 contract_label VARCHAR(240) NOT NULL,
 authority_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 contract_reference VARCHAR(150),
 contract_status ENUM('unknown','active','terminated','ended','disputed') NOT NULL,
 recurring_amount_minor BIGINT UNSIGNED,
 payment_interval ENUM('weekly','monthly','yearly','other'),
 notice_due DATE,
 valid_from DATE NOT NULL,
 valid_until DATE,
 source_document_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 PRIMARY KEY (organization_id,case_id,client_id,record_id,revision),
 CHECK (revision>0 AND (valid_until IS NULL OR valid_until>=valid_from)),
 CHECK (CHAR_LENGTH(TRIM(contract_kind))>0 AND CHAR_LENGTH(TRIM(contract_label))>0),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases(organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships(organization_id,membership_id),
 FOREIGN KEY (organization_id,case_id,source_document_id) REFERENCES documents(organization_id,case_id,document_id),
 FOREIGN KEY (authority_id) REFERENCES authorities(authority_id)
) ENGINE=InnoDB;

-- Internal bookkeeping only. No account credentials, payment initiation or live bank connections.
CREATE TABLE client_financial_accounts (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 account_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 authority_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 account_label VARCHAR(200) NOT NULL,
 masked_account_ref VARCHAR(80),
 currency CHAR(3) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT 'EUR',
 valid_from DATE NOT NULL,
 valid_until DATE,
 source_document_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 PRIMARY KEY (organization_id,case_id,client_id,account_id),
 UNIQUE KEY uq_account_currency (organization_id,case_id,client_id,account_id,currency),
 CHECK (CHAR_LENGTH(TRIM(account_label))>0 AND (valid_until IS NULL OR valid_until>=valid_from)),
 CHECK (masked_account_ref IS NULL OR CHAR_LENGTH(masked_account_ref)<=20),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases(organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships(organization_id,membership_id),
 FOREIGN KEY (organization_id,case_id,source_document_id) REFERENCES documents(organization_id,case_id,document_id),
 FOREIGN KEY (authority_id) REFERENCES authorities(authority_id)
) ENGINE=InnoDB;

CREATE TABLE client_ledger_entries (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 account_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 entry_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 currency CHAR(3) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT 'EUR',
 booked_on DATE NOT NULL,
 amount_minor BIGINT NOT NULL,
 external_reference VARCHAR(150) CHARACTER SET ascii COLLATE ascii_bin,
 counterparty_label VARCHAR(240),
 description VARCHAR(500),
 reverses_entry_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 source_document_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 PRIMARY KEY (organization_id,case_id,client_id,account_id,entry_id),
 UNIQUE KEY uq_ledger_external (organization_id,case_id,client_id,account_id,external_reference),
 UNIQUE KEY uq_ledger_reversal (organization_id,case_id,client_id,account_id,reverses_entry_id),
 CHECK (amount_minor<>0 AND (reverses_entry_id IS NULL OR reverses_entry_id<>entry_id)),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases(organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships(organization_id,membership_id),
 FOREIGN KEY (organization_id,case_id,source_document_id) REFERENCES documents(organization_id,case_id,document_id),
 FOREIGN KEY (organization_id,case_id,client_id,account_id,currency) REFERENCES client_financial_accounts(organization_id,case_id,client_id,account_id,currency),
 FOREIGN KEY (organization_id,case_id,client_id,account_id,reverses_entry_id) REFERENCES client_ledger_entries(organization_id,case_id,client_id,account_id,entry_id)
) ENGINE=InnoDB;

CREATE TABLE client_financial_position_versions (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 record_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 revision BIGINT UNSIGNED NOT NULL,
 position_kind ENUM('asset','liability') NOT NULL,
 position_label VARCHAR(240) NOT NULL,
 currency CHAR(3) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT 'EUR',
 amount_minor BIGINT UNSIGNED,
 valued_on DATE NOT NULL,
 authority_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 valid_from DATE NOT NULL,
 valid_until DATE,
 source_document_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 PRIMARY KEY (organization_id,case_id,client_id,record_id,revision),
 CHECK (revision>0 AND (valid_until IS NULL OR valid_until>=valid_from)),
 CHECK (CHAR_LENGTH(TRIM(position_label))>0),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases(organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships(organization_id,membership_id),
 FOREIGN KEY (organization_id,case_id,source_document_id) REFERENCES documents(organization_id,case_id,document_id),
 FOREIGN KEY (authority_id) REFERENCES authorities(authority_id)
) ENGINE=InnoDB;

DELIMITER //
CREATE TRIGGER network_profile_before_insert BEFORE INSERT ON client_network_versions FOR EACH ROW
BEGIN
 DECLARE s BOOLEAN DEFAULT NULL;
 SELECT health_sensitive INTO s FROM client_network_role_types WHERE role_code=NEW.role_code AND active=1;
 IF s IS NULL OR NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,IF(s=1,'health.write','profile.write')) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PROFILE_WRITE_FORBIDDEN'; END IF;
 
END//
CREATE TRIGGER network_profile_no_update BEFORE UPDATE ON client_network_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PROFILE_HISTORY'; END//
CREATE TRIGGER network_profile_no_delete BEFORE DELETE ON client_network_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PROFILE_HISTORY'; END//
CREATE TRIGGER employment_profile_before_insert BEFORE INSERT ON client_employment_versions FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'profile.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PROFILE_WRITE_FORBIDDEN'; END IF;
 
END//
CREATE TRIGGER employment_profile_no_update BEFORE UPDATE ON client_employment_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PROFILE_HISTORY'; END//
CREATE TRIGGER employment_profile_no_delete BEFORE DELETE ON client_employment_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PROFILE_HISTORY'; END//
CREATE TRIGGER benefit_profile_before_insert BEFORE INSERT ON client_benefit_versions FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'benefits.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PROFILE_WRITE_FORBIDDEN'; END IF;
 
END//
CREATE TRIGGER benefit_profile_no_update BEFORE UPDATE ON client_benefit_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PROFILE_HISTORY'; END//
CREATE TRIGGER benefit_profile_no_delete BEFORE DELETE ON client_benefit_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PROFILE_HISTORY'; END//
CREATE TRIGGER condition_profile_before_insert BEFORE INSERT ON client_health_condition_versions FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'health.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PROFILE_WRITE_FORBIDDEN'; END IF;
 
END//
CREATE TRIGGER condition_profile_no_update BEFORE UPDATE ON client_health_condition_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PROFILE_HISTORY'; END//
CREATE TRIGGER condition_profile_no_delete BEFORE DELETE ON client_health_condition_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PROFILE_HISTORY'; END//
CREATE TRIGGER disability_profile_before_insert BEFORE INSERT ON client_disability_decision_versions FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'health.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PROFILE_WRITE_FORBIDDEN'; END IF;
 
END//
CREATE TRIGGER disability_profile_no_update BEFORE UPDATE ON client_disability_decision_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PROFILE_HISTORY'; END//
CREATE TRIGGER disability_profile_no_delete BEFORE DELETE ON client_disability_decision_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PROFILE_HISTORY'; END//
CREATE TRIGGER marks_profile_before_insert BEFORE INSERT ON client_disability_decision_marks FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'health.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PROFILE_WRITE_FORBIDDEN'; END IF;
 
END//
CREATE TRIGGER marks_profile_no_update BEFORE UPDATE ON client_disability_decision_marks FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PROFILE_HISTORY'; END//
CREATE TRIGGER marks_profile_no_delete BEFORE DELETE ON client_disability_decision_marks FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PROFILE_HISTORY'; END//
CREATE TRIGGER caregrade_profile_before_insert BEFORE INSERT ON client_care_grade_versions FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'health.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PROFILE_WRITE_FORBIDDEN'; END IF;
 
END//
CREATE TRIGGER caregrade_profile_no_update BEFORE UPDATE ON client_care_grade_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PROFILE_HISTORY'; END//
CREATE TRIGGER caregrade_profile_no_delete BEFORE DELETE ON client_care_grade_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PROFILE_HISTORY'; END//
CREATE TRIGGER household_profile_before_insert BEFORE INSERT ON client_household_member_versions FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'household.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PROFILE_WRITE_FORBIDDEN'; END IF;
 
END//
CREATE TRIGGER household_profile_no_update BEFORE UPDATE ON client_household_member_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PROFILE_HISTORY'; END//
CREATE TRIGGER household_profile_no_delete BEFORE DELETE ON client_household_member_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PROFILE_HISTORY'; END//
CREATE TRIGGER workitem_profile_before_insert BEFORE INSERT ON case_work_item_versions FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'workflow.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PROFILE_WRITE_FORBIDDEN'; END IF;
 
END//
CREATE TRIGGER workitem_profile_no_update BEFORE UPDATE ON case_work_item_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PROFILE_HISTORY'; END//
CREATE TRIGGER workitem_profile_no_delete BEFORE DELETE ON case_work_item_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PROFILE_HISTORY'; END//
CREATE TRIGGER correspondence_profile_before_insert BEFORE INSERT ON case_correspondence_versions FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'correspondence.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PROFILE_WRITE_FORBIDDEN'; END IF;
 
END//
CREATE TRIGGER correspondence_profile_no_update BEFORE UPDATE ON case_correspondence_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PROFILE_HISTORY'; END//
CREATE TRIGGER correspondence_profile_no_delete BEFORE DELETE ON case_correspondence_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PROFILE_HISTORY'; END//
CREATE TRIGGER contract_profile_before_insert BEFORE INSERT ON client_contract_versions FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'contracts.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PROFILE_WRITE_FORBIDDEN'; END IF;
 
END//
CREATE TRIGGER contract_profile_no_update BEFORE UPDATE ON client_contract_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PROFILE_HISTORY'; END//
CREATE TRIGGER contract_profile_no_delete BEFORE DELETE ON client_contract_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PROFILE_HISTORY'; END//
CREATE TRIGGER account_profile_before_insert BEFORE INSERT ON client_financial_accounts FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'finance.ledger.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PROFILE_WRITE_FORBIDDEN'; END IF;
 
END//
CREATE TRIGGER account_profile_no_update BEFORE UPDATE ON client_financial_accounts FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PROFILE_HISTORY'; END//
CREATE TRIGGER account_profile_no_delete BEFORE DELETE ON client_financial_accounts FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PROFILE_HISTORY'; END//
CREATE TRIGGER ledger_profile_before_insert BEFORE INSERT ON client_ledger_entries FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'finance.ledger.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PROFILE_WRITE_FORBIDDEN'; END IF;
 IF NEW.reverses_entry_id IS NOT NULL AND NOT EXISTS(SELECT 1 FROM client_ledger_entries WHERE organization_id=NEW.organization_id AND case_id=NEW.case_id AND client_id=NEW.client_id AND account_id=NEW.account_id AND entry_id=NEW.reverses_entry_id AND amount_minor=-NEW.amount_minor AND currency=NEW.currency) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='LEDGER_REVERSAL_INVALID'; END IF;
END//
CREATE TRIGGER ledger_profile_no_update BEFORE UPDATE ON client_ledger_entries FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PROFILE_HISTORY'; END//
CREATE TRIGGER ledger_profile_no_delete BEFORE DELETE ON client_ledger_entries FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PROFILE_HISTORY'; END//
CREATE TRIGGER position_profile_before_insert BEFORE INSERT ON client_financial_position_versions FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'finance.ledger.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PROFILE_WRITE_FORBIDDEN'; END IF;
 
END//
CREATE TRIGGER position_profile_no_update BEFORE UPDATE ON client_financial_position_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PROFILE_HISTORY'; END//
CREATE TRIGGER position_profile_no_delete BEFORE DELETE ON client_financial_position_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PROFILE_HISTORY'; END//

-- Sensitive read entry point; no direct SELECT grants for application accounts.
CREATE PROCEDURE get_case_health_profile(IN p_org CHAR(36),IN p_case CHAR(36),IN p_actor CHAR(36),IN p_as_of DATE)
SQL SECURITY DEFINER
BEGIN
 IF p_as_of IS NULL OR NOT fact_has_permission(p_org,p_case,p_actor,'health.read') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='HEALTH_READ_FORBIDDEN'; END IF;
 SELECT x.* FROM client_health_condition_versions x WHERE x.organization_id=p_org AND x.case_id=p_case AND x.valid_from<=p_as_of AND NOT EXISTS (SELECT 1 FROM client_health_condition_versions y WHERE y.organization_id=x.organization_id AND y.case_id=x.case_id AND y.client_id=x.client_id AND y.record_id=x.record_id AND y.valid_from<=p_as_of AND (y.valid_from>x.valid_from OR (y.valid_from=x.valid_from AND y.revision>x.revision))) AND (x.valid_until IS NULL OR x.valid_until>=p_as_of);
 SELECT x.* FROM client_disability_decision_versions x WHERE x.organization_id=p_org AND x.case_id=p_case AND x.valid_from<=p_as_of AND NOT EXISTS (SELECT 1 FROM client_disability_decision_versions y WHERE y.organization_id=x.organization_id AND y.case_id=x.case_id AND y.client_id=x.client_id AND y.record_id=x.record_id AND y.valid_from<=p_as_of AND (y.valid_from>x.valid_from OR (y.valid_from=x.valid_from AND y.revision>x.revision))) AND (x.valid_until IS NULL OR x.valid_until>=p_as_of);
 SELECT x.* FROM client_care_grade_versions x WHERE x.organization_id=p_org AND x.case_id=p_case AND x.valid_from<=p_as_of AND NOT EXISTS (SELECT 1 FROM client_care_grade_versions y WHERE y.organization_id=x.organization_id AND y.case_id=x.case_id AND y.client_id=x.client_id AND y.record_id=x.record_id AND y.valid_from<=p_as_of AND (y.valid_from>x.valid_from OR (y.valid_from=x.valid_from AND y.revision>x.revision))) AND (x.valid_until IS NULL OR x.valid_until>=p_as_of);
 SELECT x.* FROM client_network_versions x WHERE x.organization_id=p_org AND x.case_id=p_case AND x.valid_from<=p_as_of AND NOT EXISTS (SELECT 1 FROM client_network_versions y WHERE y.organization_id=x.organization_id AND y.case_id=x.case_id AND y.client_id=x.client_id AND y.record_id=x.record_id AND y.valid_from<=p_as_of AND (y.valid_from>x.valid_from OR (y.valid_from=x.valid_from AND y.revision>x.revision))) AND (x.valid_until IS NULL OR x.valid_until>=p_as_of) AND EXISTS(SELECT 1 FROM client_network_role_types r WHERE r.role_code=x.role_code AND r.health_sensitive=1);
 SELECT m.* FROM client_disability_decision_marks m JOIN client_disability_decision_versions x ON m.organization_id=x.organization_id AND m.case_id=x.case_id AND m.client_id=x.client_id AND m.record_id=x.record_id AND m.revision=x.revision WHERE x.organization_id=p_org AND x.case_id=p_case AND x.valid_from<=p_as_of AND NOT EXISTS (SELECT 1 FROM client_disability_decision_versions y WHERE y.organization_id=x.organization_id AND y.case_id=x.case_id AND y.client_id=x.client_id AND y.record_id=x.record_id AND y.valid_from<=p_as_of AND (y.valid_from>x.valid_from OR (y.valid_from=x.valid_from AND y.revision>x.revision))) AND (x.valid_until IS NULL OR x.valid_until>=p_as_of);
END//
DELIMITER ;
