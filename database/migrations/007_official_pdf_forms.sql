-- Migration 007: Versionierte amtliche PDF-Vorlagen und Feldzuordnungen
-- Versioned official PDF templates and mappings. No actual personal data or PDF bytes in repository.
SET NAMES utf8mb4;
SET time_zone='+00:00';

CREATE TABLE form_families (
 form_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 institution_type VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 label_de VARCHAR(240) NOT NULL,
 label_en VARCHAR(240) NOT NULL,
 source_catalog_url VARCHAR(1000),
 active BOOLEAN NOT NULL DEFAULT TRUE,
 FOREIGN KEY (institution_type) REFERENCES institution_types(type_code)
) ENGINE=InnoDB;
INSERT INTO form_families(form_code,institution_type,label_de,label_en,source_catalog_url) VALUES
 ('sgb2_ha','jobcenter','SGB II – Hauptantrag','SGB II – initial application','https://www.arbeitsagentur.de/arbeitslos-arbeit-finden/downloads-arbeitslos-arbeit-finden'),
 ('sgb2_wba','jobcenter','SGB II – Weiterbewilligungsantrag','SGB II – renewal application','https://www.arbeitsagentur.de/arbeitslos-arbeit-finden/downloads-arbeitslos-arbeit-finden'),
 ('sgb2_vaem','jobcenter','SGB II – Veränderungsmitteilung','SGB II – change notification','https://www.arbeitsagentur.de/arbeitslos-arbeit-finden/downloads-arbeitslos-arbeit-finden'),
 ('sgb2_kdu','jobcenter','SGB II – Unterkunft und Heizung','SGB II – housing and heating','https://www.arbeitsagentur.de/arbeitslos-arbeit-finden/downloads-arbeitslos-arbeit-finden'),
 ('sgb2_ek','jobcenter','SGB II – Einkommen','SGB II – income','https://www.arbeitsagentur.de/arbeitslos-arbeit-finden/downloads-arbeitslos-arbeit-finden'),
 ('sgb2_vm','jobcenter','SGB II – Vermögen','SGB II – assets','https://www.arbeitsagentur.de/arbeitslos-arbeit-finden/downloads-arbeitslos-arbeit-finden'),
 ('sgb2_ki','jobcenter','SGB II – Kind','SGB II – child','https://www.arbeitsagentur.de/arbeitslos-arbeit-finden/downloads-arbeitslos-arbeit-finden'),
 ('sgb2_wep','jobcenter','SGB II – weitere Person','SGB II – additional person','https://www.arbeitsagentur.de/arbeitslos-arbeit-finden/downloads-arbeitslos-arbeit-finden'),
 ('sgb2_hg','jobcenter','SGB II – Haushaltsgemeinschaft','SGB II – household community','https://www.arbeitsagentur.de/arbeitslos-arbeit-finden/downloads-arbeitslos-arbeit-finden'),
 ('sgb12_basic','social_welfare_office','SGB XII – Grundsicherung im Alter und bei Erwerbsminderung','SGB XII – basic income in old age and reduced earning capacity',NULL),
 ('sgb12_living','social_welfare_office','SGB XII – Hilfe zum Lebensunterhalt','SGB XII – subsistence assistance',NULL),
 ('housing_benefit','housing_benefit_office','Wohngeldantrag','Housing benefit application',NULL),
 ('pension_r0100','pension_insurance','R0100 – Versichertenrente','R0100 – insured person''s pension','https://www.deutsche-rentenversicherung.de/SharedDocs/Formulare/DE/_pdf/R0100.html?groupName_str=formulare'),
 ('pension_v0100','pension_insurance','V0100 – Kontenklärung','V0100 – pension account clarification','https://www.deutsche-rentenversicherung.de/SharedDocs/Formulare/DE/_pdf/V0100.html'),
 ('health_cost','health_insurer','Antrag auf Kostenübernahme','Application for coverage of costs',NULL),
 ('care_benefits','long_term_care_insurer','Antrag auf Pflegeleistungen','Application for long-term care benefits',NULL),
 ('disability','disability_authority','Antrag zur Feststellung der Behinderung','Application for disability assessment',NULL),
 ('court_report','guardianship_court','Betreuungsbericht','Guardianship report',NULL);

-- Stable semantic keys, not guessed mappings into actual client records.
CREATE TABLE form_data_fields (
 data_key VARCHAR(100) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 data_type ENUM('text','integer','date','boolean','choice') NOT NULL,
 label_de VARCHAR(240) NOT NULL,
 label_en VARCHAR(240) NOT NULL,
 sensitive_flag BOOLEAN NOT NULL DEFAULT TRUE,
 UNIQUE KEY uq_data_field_type (data_key,data_type)
) ENGINE=InnoDB;
INSERT INTO form_data_fields(data_key,data_type,label_de,label_en) VALUES
 ('person.given_name','text','Vorname','Given name'),
 ('person.family_name','text','Nachname','Family name'),
 ('person.birth_date','date','Geburtsdatum','Date of birth'),
 ('address.street','text','Straße','Street'),
 ('address.house_number','text','Hausnummer','House number'),
 ('address.postal_code','text','Postleitzahl','Postal code'),
 ('address.locality','text','Wohnort','Locality'),
 ('contact.phone','text','Telefon','Telephone'),
 ('contact.email','text','E-Mail','Email'),
 ('case.reference','text','Aktenzeichen','Case reference'),
 ('benefit.bg_number','text','Bedarfsgemeinschaftsnummer','Benefit household number'),
 ('benefit.period_end','date','Ende Bewilligungszeitraum','Benefit period end'),
 ('finance.iban','text','IBAN','IBAN'),
 ('finance.income_minor','integer','Einkommen in Cent','Income in cents'),
 ('housing.rent_minor','integer','Miete in Cent','Rent in cents'),
 ('housing.lives_alone','boolean','Allein wohnend','Living alone'),
 ('insurance.member_number','text','Versichertennummer','Insurance member number');

CREATE TABLE form_template_versions (
 template_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 form_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 version_label VARCHAR(120) NOT NULL,
 mapping_revision INT UNSIGNED NOT NULL DEFAULT 1,
 issuer_authority_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 region_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 source_pdf_url VARCHAR(1000) NOT NULL,
 pdf_storage_ref VARCHAR(250) NOT NULL,
 pdf_sha256 BINARY(32) NOT NULL,
 fetched_at DATETIME(6) NOT NULL,
 effective_from DATE,
 effective_until DATE,
 page_count INT UNSIGNED NOT NULL,
 render_mode ENUM('acroform','overlay','unsupported') NOT NULL,
 UNIQUE KEY uq_form_pdf_mapping (form_code,pdf_sha256,mapping_revision),
 UNIQUE KEY uq_template_mode (template_id,render_mode),
 CHECK (mapping_revision>0 AND page_count>0 AND CHAR_LENGTH(TRIM(version_label))>0 AND CHAR_LENGTH(TRIM(source_pdf_url))>0 AND CHAR_LENGTH(TRIM(pdf_storage_ref))>0),
 CHECK (effective_until IS NULL OR effective_from IS NULL OR effective_until>=effective_from),
 FOREIGN KEY (form_code) REFERENCES form_families(form_code),
 FOREIGN KEY (issuer_authority_id) REFERENCES authorities(authority_id),
 FOREIGN KEY (region_id) REFERENCES regions(region_id)
) ENGINE=InnoDB;

-- Each applicant field is mapped by actual PDF field name OR verified page rectangle in points.
-- Rectangles are relative to normalized PDF page coordinates, lower-left origin.
CREATE TABLE form_template_fields (
 template_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 field_code VARCHAR(100) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 render_mode ENUM('acroform','overlay','unsupported') NOT NULL,
 data_key VARCHAR(100) CHARACTER SET ascii COLLATE ascii_bin,
 data_type ENUM('text','integer','date','boolean','choice') NOT NULL,
 label_de VARCHAR(240) NOT NULL,
 label_en VARCHAR(240) NOT NULL,
 field_owner ENUM('applicant','authority','signature') NOT NULL DEFAULT 'applicant',
 required_flag BOOLEAN NOT NULL DEFAULT FALSE,
 pdf_field_name VARCHAR(500),
 page_no INT UNSIGNED,
 x_pt DECIMAL(10,3),
 y_pt DECIMAL(10,3),
 width_pt DECIMAL(10,3),
 height_pt DECIMAL(10,3),
 option_mapping JSON,
 display_order INT UNSIGNED NOT NULL DEFAULT 100,
 PRIMARY KEY (template_id,field_code),
 CHECK (CHAR_LENGTH(TRIM(field_code))>0),
 CHECK ((render_mode='acroform' AND pdf_field_name IS NOT NULL AND CHAR_LENGTH(TRIM(pdf_field_name))>0 AND page_no IS NULL AND x_pt IS NULL AND y_pt IS NULL AND width_pt IS NULL AND height_pt IS NULL)
 OR (render_mode='overlay' AND pdf_field_name IS NULL AND page_no IS NOT NULL AND page_no>0 AND x_pt IS NOT NULL AND x_pt>=0 AND y_pt IS NOT NULL AND y_pt>=0 AND width_pt IS NOT NULL AND width_pt>0 AND height_pt IS NOT NULL AND height_pt>0)),
 CHECK (field_owner='applicant' OR (data_key IS NULL AND required_flag=FALSE)),
 CHECK (option_mapping IS NULL OR JSON_TYPE(option_mapping)='OBJECT'),
 FOREIGN KEY (template_id,render_mode) REFERENCES form_template_versions(template_id,render_mode),
 FOREIGN KEY (data_key,data_type) REFERENCES form_data_fields(data_key,data_type)
) ENGINE=InnoDB;

-- Approval per office; no approval means a template is not usable. Revocation is append-safe.
CREATE TABLE form_template_approvals (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 template_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 approved_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 approved_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 withdrawn_at TIMESTAMP(6),
 PRIMARY KEY (organization_id,template_id),
 CHECK (withdrawn_at IS NULL OR withdrawn_at>=approved_at),
 FOREIGN KEY (organization_id,approved_by) REFERENCES memberships(organization_id,membership_id),
 FOREIGN KEY (template_id) REFERENCES form_template_versions(template_id)
) ENGINE=InnoDB;

-- Draft snapshots keyed by template field_code, not arbitrary cross-client source paths.
-- Required fields, typed values, conditions and rendering validated by future backend.
CREATE TABLE form_fill_revisions (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 application_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 fill_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 revision BIGINT UNSIGNED NOT NULL,
 template_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 field_values JSON NOT NULL,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 PRIMARY KEY (organization_id,case_id,application_id,fill_id,revision),
 CHECK (revision>0 AND JSON_TYPE(field_values)='OBJECT'),
 FOREIGN KEY (organization_id,case_id,application_id) REFERENCES applications(organization_id,case_id,application_id),
 FOREIGN KEY (organization_id,template_id) REFERENCES form_template_approvals(organization_id,template_id),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships(organization_id,membership_id)
) ENGINE=InnoDB;

-- Generated output remains protected by existing case/document access controls.
CREATE TABLE form_outputs (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 application_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 fill_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 revision BIGINT UNSIGNED NOT NULL,
 document_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 pdf_sha256 BINARY(32) NOT NULL,
 generated_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 generated_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 PRIMARY KEY (organization_id,case_id,document_id),
 FOREIGN KEY (organization_id,case_id,application_id,fill_id,revision) REFERENCES form_fill_revisions(organization_id,case_id,application_id,fill_id,revision),
 FOREIGN KEY (organization_id,case_id,document_id) REFERENCES documents(organization_id,case_id,document_id),
 FOREIGN KEY (organization_id,generated_by) REFERENCES memberships(organization_id,membership_id)
) ENGINE=InnoDB;

DELIMITER //
CREATE TRIGGER form_mapping_insert BEFORE INSERT ON form_template_fields FOR EACH ROW
BEGIN
 DECLARE pages INT;
 SELECT page_count INTO pages FROM form_template_versions WHERE template_id=NEW.template_id FOR UPDATE;
 IF NEW.page_no IS NOT NULL AND NEW.page_no>pages THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='FORM_PAGE_OUT_OF_RANGE'; END IF;
 IF EXISTS(SELECT 1 FROM form_template_approvals WHERE template_id=NEW.template_id FOR UPDATE) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='FORM_MAPPING_SEALED'; END IF;
END//
CREATE TRIGGER form_template_approve BEFORE INSERT ON form_template_approvals FOR EACH ROW
BEGIN
 DECLARE mode_value VARCHAR(20);
 SELECT render_mode INTO mode_value FROM form_template_versions WHERE template_id=NEW.template_id FOR UPDATE;
 IF mode_value IS NULL OR mode_value='unsupported' OR NOT EXISTS(SELECT 1 FROM form_template_fields WHERE template_id=NEW.template_id AND field_owner='applicant' FOR UPDATE) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='FORM_TEMPLATE_UNREADY'; END IF;
END//
CREATE TRIGGER form_approval_withdraw BEFORE UPDATE ON form_template_approvals FOR EACH ROW
BEGIN
 IF OLD.withdrawn_at IS NOT NULL OR NEW.withdrawn_at IS NULL OR NOT (OLD.organization_id<=>NEW.organization_id AND OLD.template_id<=>NEW.template_id AND OLD.approved_by<=>NEW.approved_by AND OLD.approved_at<=>NEW.approved_at) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='FORM_APPROVAL_IMMUTABLE'; END IF;
END//
CREATE TRIGGER form_approval_no_delete BEFORE DELETE ON form_template_approvals FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='FORM_APPROVAL_IMMUTABLE'; END//
CREATE TRIGGER form_fill_approved BEFORE INSERT ON form_fill_revisions FOR EACH ROW
BEGIN
 DECLARE approved INT DEFAULT 0;
 SELECT COUNT(*) INTO approved FROM form_template_approvals WHERE organization_id=NEW.organization_id AND template_id=NEW.template_id AND withdrawn_at IS NULL FOR UPDATE;
 IF approved<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='FORM_NOT_APPROVED'; END IF;
 IF EXISTS(SELECT 1 FROM JSON_TABLE(JSON_KEYS(NEW.field_values), '$[*]' COLUMNS (key_name VARCHAR(1024) PATH '
CREATE TRIGGER form_output_approved BEFORE INSERT ON form_outputs FOR EACH ROW
BEGIN
 DECLARE t CHAR(36);
 DECLARE a INT DEFAULT 0;
 SELECT template_id INTO t FROM form_fill_revisions WHERE organization_id=NEW.organization_id AND case_id=NEW.case_id AND application_id=NEW.application_id AND fill_id=NEW.fill_id AND revision=NEW.revision;
 SELECT COUNT(*) INTO a FROM form_template_approvals WHERE organization_id=NEW.organization_id AND template_id=t AND withdrawn_at IS NULL FOR UPDATE;
 IF a<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='FORM_NOT_APPROVED'; END IF;
END//
CREATE TRIGGER form_version_no_update BEFORE UPDATE ON form_template_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_FORM_HISTORY'; END//
CREATE TRIGGER form_version_no_delete BEFORE DELETE ON form_template_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_FORM_HISTORY'; END//
CREATE TRIGGER form_mapping_no_update BEFORE UPDATE ON form_template_fields FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_FORM_HISTORY'; END//
CREATE TRIGGER form_mapping_no_delete BEFORE DELETE ON form_template_fields FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_FORM_HISTORY'; END//
CREATE TRIGGER form_fill_no_update BEFORE UPDATE ON form_fill_revisions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_FORM_HISTORY'; END//
CREATE TRIGGER form_fill_no_delete BEFORE DELETE ON form_fill_revisions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_FORM_HISTORY'; END//
CREATE TRIGGER form_output_no_update BEFORE UPDATE ON form_outputs FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_FORM_HISTORY'; END//
CREATE TRIGGER form_output_no_delete BEFORE DELETE ON form_outputs FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_FORM_HISTORY'; END//
DELIMITER ;
 ERROR ON ERROR)) AS k LEFT JOIN form_template_fields f ON f.template_id=NEW.template_id AND BINARY f.field_code=BINARY k.key_name WHERE f.field_code IS NULL OR f.field_owner<>'applicant' OR JSON_TYPE(JSON_EXTRACT(NEW.field_values,CONCAT('$.',JSON_QUOTE(k.key_name))))<>CASE f.data_type WHEN 'integer' THEN 'INTEGER' WHEN 'boolean' THEN 'BOOLEAN' ELSE 'STRING' END) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='FORM_FIELD_INVALID'; END IF;
END//
CREATE TRIGGER form_output_approved BEFORE INSERT ON form_outputs FOR EACH ROW
BEGIN
 DECLARE t CHAR(36);
 DECLARE a INT DEFAULT 0;
 SELECT template_id INTO t FROM form_fill_revisions WHERE organization_id=NEW.organization_id AND case_id=NEW.case_id AND application_id=NEW.application_id AND fill_id=NEW.fill_id AND revision=NEW.revision;
 SELECT COUNT(*) INTO a FROM form_template_approvals WHERE organization_id=NEW.organization_id AND template_id=t AND withdrawn_at IS NULL FOR UPDATE;
 IF a<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='FORM_NOT_APPROVED'; END IF;
END//
CREATE TRIGGER form_version_no_update BEFORE UPDATE ON form_template_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_FORM_HISTORY'; END//
CREATE TRIGGER form_version_no_delete BEFORE DELETE ON form_template_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_FORM_HISTORY'; END//
CREATE TRIGGER form_mapping_no_update BEFORE UPDATE ON form_template_fields FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_FORM_HISTORY'; END//
CREATE TRIGGER form_mapping_no_delete BEFORE DELETE ON form_template_fields FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_FORM_HISTORY'; END//
CREATE TRIGGER form_fill_no_update BEFORE UPDATE ON form_fill_revisions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_FORM_HISTORY'; END//
CREATE TRIGGER form_fill_no_delete BEFORE DELETE ON form_fill_revisions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_FORM_HISTORY'; END//
CREATE TRIGGER form_output_no_update BEFORE UPDATE ON form_outputs FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_FORM_HISTORY'; END//
CREATE TRIGGER form_output_no_delete BEFORE DELETE ON form_outputs FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_FORM_HISTORY'; END//
DELIMITER ;
