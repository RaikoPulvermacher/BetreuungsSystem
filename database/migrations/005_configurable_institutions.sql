-- Migration 005 · Institutionen und konfigurierbare Zusatzfelder
-- Institutions and configurable custom fields. MySQL 8.4 / InnoDB.
-- Bestehende Tabellen und Zuordnungen bleiben erhalten / preserves existing tables and assignments.
SET NAMES utf8mb4;
SET time_zone='+00:00';

-- Neue Typen per Datenkonfiguration statt ENUM-/Code-Umbau.
-- Add categories as data instead of changing an ENUM or application code.
CREATE TABLE institution_types (
 type_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 label_de VARCHAR(200) NOT NULL,
 label_en VARCHAR(200) NOT NULL,
 active BOOLEAN NOT NULL DEFAULT TRUE,
 CHECK (CHAR_LENGTH(TRIM(type_code))>0 AND CHAR_LENGTH(TRIM(label_de))>0 AND CHAR_LENGTH(TRIM(label_en))>0)
) ENGINE=InnoDB;

INSERT INTO institution_types(type_code,label_de,label_en) VALUES
 ('jobcenter','Jobcenter','Jobcenter'),
 ('social_welfare_office','Sozialamt / Sozialleistungsstelle','Social welfare office'),
 ('employment_agency','Arbeitsagentur','Employment agency'),
 ('local_government','Kommunalverwaltung','Local government'),
 ('other','Sonstige Institution','Other institution'),
 ('health_insurer','Krankenkasse','Health insurer'),
 ('long_term_care_insurer','Pflegekasse','Long-term care insurer'),
 ('medical_service','Medizinischer Dienst','Medical service'),
 ('pension_insurance','Rentenversicherung','Pension insurance'),
 ('guardianship_court','Betreuungsgericht','Guardianship court'),
 ('social_court','Sozialgericht','Social court'),
 ('other_court','Sonstiges Gericht','Other court'),
 ('guardianship_authority','Betreuungsbehörde','Guardianship authority'),
 ('citizens_office','Bürgeramt','Citizens office'),
 ('registry_office','Standesamt','Registry office'),
 ('disability_authority','Versorgungsamt','Disability benefits authority'),
 ('participation_services','Eingliederungshilfeträger','Participation services provider'),
 ('tax_office','Finanzamt','Tax office'),
 ('bank','Bank / Sparkasse','Bank'),
 ('debt_counseling','Schuldnerberatung','Debt counseling'),
 ('housing_benefit_office','Wohngeldstelle','Housing benefit office'),
 ('landlord','Vermietung / Wohnungsbaugesellschaft','Landlord / housing company'),
 ('medical_practice','Arztpraxis','Medical practice'),
 ('hospital','Krankenhaus / Klinik','Hospital / clinic'),
 ('psychotherapy_practice','Psychotherapeutische Praxis','Psychotherapy practice'),
 ('insurance_other','Andere Versicherung','Other insurance'),
 ('counseling','Beratungsstelle','Counseling service'),
 ('utility_provider','Versorgungsunternehmen','Utility provider');

-- Kompatibilität mit alten authority_id/authority_type-Referenzen bewahren.
-- Retain compatibility with existing authority_id/authority_type references.
ALTER TABLE authorities MODIFY authority_type VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL;
ALTER TABLE authorities ADD CONSTRAINT fk_authorities_institution_type FOREIGN KEY (authority_type) REFERENCES institution_types(type_code),
 ADD UNIQUE KEY uq_authority_type (authority_id,authority_type);
ALTER TABLE case_authorities ADD UNIQUE KEY uq_case_assignment_authority (organization_id,case_id,assignment_id,authority_id);

-- Felddefinitionen versionieren; nur deklarative unterstützte Feldarten.
-- Version field definitions; declarative supported field kinds only.
CREATE TABLE institution_field_definitions (
 type_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 field_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 definition_revision INT UNSIGNED NOT NULL,
 field_scope ENUM('case','application') NOT NULL,
 value_type ENUM('text','integer','date','boolean','choice') NOT NULL,
 label_de VARCHAR(200) NOT NULL,
 label_en VARCHAR(200) NOT NULL,
 help_de VARCHAR(500),
 help_en VARCHAR(500),
 required_flag BOOLEAN NOT NULL DEFAULT FALSE,
 sensitive_flag BOOLEAN NOT NULL DEFAULT TRUE,
 display_order INT UNSIGNED NOT NULL DEFAULT 100,
 active BOOLEAN NOT NULL DEFAULT TRUE,
 PRIMARY KEY (type_code,field_code,definition_revision),
 UNIQUE KEY uq_definition_shape (type_code,field_code,definition_revision,field_scope,value_type),
 CHECK (definition_revision>0),
 CHECK (CHAR_LENGTH(TRIM(field_code))>0 AND CHAR_LENGTH(TRIM(label_de))>0 AND CHAR_LENGTH(TRIM(label_en))>0),
 FOREIGN KEY (type_code) REFERENCES institution_types(type_code)
) ENGINE=InnoDB;

CREATE TABLE institution_field_options (
 type_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 field_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 definition_revision INT UNSIGNED NOT NULL,
 field_scope ENUM('case','application') NOT NULL,
 value_type ENUM('text','integer','date','boolean','choice') NOT NULL DEFAULT 'choice',
 option_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 label_de VARCHAR(200) NOT NULL,
 label_en VARCHAR(200) NOT NULL,
 display_order INT UNSIGNED NOT NULL DEFAULT 100,
 PRIMARY KEY (type_code,field_code,definition_revision,option_code),
 CHECK (value_type='choice'),
 CHECK (CHAR_LENGTH(TRIM(option_code))>0 AND CHAR_LENGTH(TRIM(label_de))>0 AND CHAR_LENGTH(TRIM(label_en))>0),
 FOREIGN KEY (type_code,field_code,definition_revision,field_scope,value_type)
 REFERENCES institution_field_definitions(type_code,field_code,definition_revision,field_scope,value_type)
) ENGINE=InnoDB;

-- Versionierte Zusatzwerte an bestätigten Zuordnungen; keine willkürlichen JSON-Blobs.
-- Versioned custom values attached to confirmed assignments; no unrestricted JSON blobs.
CREATE TABLE institution_field_values (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 assignment_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 authority_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 type_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 field_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 definition_revision INT UNSIGNED NOT NULL,
 field_scope ENUM('case','application') NOT NULL,
 value_type ENUM('text','integer','date','boolean','choice') NOT NULL,
 application_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 app_linked_from DATE,
 application_key CHAR(36) CHARACTER SET ascii COLLATE ascii_bin
 GENERATED ALWAYS AS (COALESCE(application_id,'00000000-0000-0000-0000-000000000000')) STORED,
 value_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 value_revision BIGINT UNSIGNED NOT NULL,
 text_value VARCHAR(2000),
 integer_value BIGINT,
 date_value DATE,
 boolean_value BOOLEAN,
 choice_value VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 UNIQUE KEY uq_field_value_revision (organization_id,case_id,assignment_id,field_scope,application_key,type_code,field_code,definition_revision,value_revision),
 CHECK (value_revision>0),
 CHECK ((field_scope='case' AND application_id IS NULL AND app_linked_from IS NULL)
 OR (field_scope='application' AND application_id IS NOT NULL AND app_linked_from IS NOT NULL)),
 CHECK ((value_type='text' AND text_value IS NOT NULL AND integer_value IS NULL AND date_value IS NULL AND boolean_value IS NULL AND choice_value IS NULL)
 OR (value_type='integer' AND text_value IS NULL AND integer_value IS NOT NULL AND date_value IS NULL AND boolean_value IS NULL AND choice_value IS NULL)
 OR (value_type='date' AND text_value IS NULL AND integer_value IS NULL AND date_value IS NOT NULL AND boolean_value IS NULL AND choice_value IS NULL)
 OR (value_type='boolean' AND text_value IS NULL AND integer_value IS NULL AND date_value IS NULL AND boolean_value IN (0,1) AND boolean_value IS NOT NULL AND choice_value IS NULL)
 OR (value_type='choice' AND text_value IS NULL AND integer_value IS NULL AND date_value IS NULL AND boolean_value IS NULL AND choice_value IS NOT NULL)),
 FOREIGN KEY (organization_id,case_id,assignment_id,authority_id)
 REFERENCES case_authorities(organization_id,case_id,assignment_id,authority_id),
 FOREIGN KEY (authority_id,type_code) REFERENCES authorities(authority_id,authority_type),
 FOREIGN KEY (type_code,field_code,definition_revision,field_scope,value_type)
 REFERENCES institution_field_definitions(type_code,field_code,definition_revision,field_scope,value_type),
 FOREIGN KEY (type_code,field_code,definition_revision,choice_value)
 REFERENCES institution_field_options(type_code,field_code,definition_revision,option_code),
 FOREIGN KEY (organization_id,case_id,application_id,assignment_id,app_linked_from)
 REFERENCES application_authorities(organization_id,case_id,application_id,assignment_id,linked_from),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships(organization_id,membership_id)
) ENGINE=InnoDB;

DELIMITER //
CREATE TRIGGER institution_values_no_update BEFORE UPDATE ON institution_field_values FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_FIELD_VALUE'; END//
CREATE TRIGGER institution_values_no_delete BEFORE DELETE ON institution_field_values FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_FIELD_VALUE'; END//
DELIMITER ;

-- Nur Definitionen, keine Beispiel-Versichertendaten / Definitions only, no sample insured persons.
INSERT INTO institution_field_definitions(type_code,field_code,definition_revision,field_scope,value_type,label_de,label_en,help_de,help_en,required_flag,sensitive_flag,display_order) VALUES
 ('health_insurer','insurance_reference',1,'case','text','Versichertennummer','Insurance member number','Nur bei Bedarf und Berechtigung hinterlegen.','Store only if necessary and authorized.',FALSE,TRUE,10),
 ('long_term_care_insurer','insurance_reference',1,'case','text','Versichertennummer','Insurance member number',NULL,NULL,FALSE,TRUE,10),
 ('pension_insurance','insurance_reference',1,'case','text','Versicherungsnummer','Pension insurance number',NULL,NULL,FALSE,TRUE,10),
 ('health_insurer','request_category',1,'application','choice','Antragskategorie','Application category',NULL,NULL,FALSE,TRUE,20);
INSERT INTO institution_field_options(type_code,field_code,definition_revision,field_scope,option_code,label_de,label_en,display_order) VALUES
 ('health_insurer','request_category',1,'application','cost_coverage','Kostenübernahme','Cost coverage',10),
 ('health_insurer','request_category',1,'application','reimbursement','Kostenerstattung','Reimbursement',20),
 ('health_insurer','request_category',1,'application','other','Sonstiges','Other',30);
