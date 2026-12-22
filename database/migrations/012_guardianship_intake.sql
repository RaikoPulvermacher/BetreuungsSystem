-- Migration 012: Aufnahme / Intake and review of necessary disclosures.
-- No automated legal determination, disclosure or actual transmission.
SET NAMES utf8mb4;
SET time_zone='+00:00';

CREATE TABLE intake_question_catalog (
 question_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 label_de VARCHAR(250) NOT NULL,
 label_en VARCHAR(250) NOT NULL,
 health_sensitive BOOLEAN NOT NULL DEFAULT TRUE,
 active BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;
INSERT INTO intake_question_catalog(question_code,label_de,label_en,health_sensitive) VALUES
 ('identity','Stammdaten bestätigen','Confirm personal details',0),
 ('contact','Telefon, E-Mail, bevorzugter Kontaktweg','Phone, email, preferred contact channel',0),
 ('housing','Wohnung, Wohnform und Haushalt','Housing, living arrangement and household',0),
 ('support','Gewünschte Hilfe und selbst erledigte Aufgaben','Desired support and self-managed tasks',0),
 ('benefits','Laufende Leistungen, Bescheide und Anträge','Current benefits, decisions and applications',0),
 ('employment','Arbeit, Ausbildung und Rentenstatus','Employment, training and pension status',0),
 ('health_network','Ärzte, Therapie und medizinische Einrichtungen','Doctors, therapy and medical providers',1),
 ('support_network','Betreuungseinrichtungen und Vertrauenspersonen','Support facilities and trusted contacts',1),
 ('health_conditions','Relevante Diagnosen, Einschränkungen und Hilfebedarf','Relevant diagnoses, impairments and support needs',1),
 ('disability','GdB, Merkzeichen und Feststellungsbescheid','Disability degree, marks and official decision',1),
 ('care_grade','Pflegegrad und Pflegebescheid','Care grade and official decision',1),
 ('insurance','Versicherungen und Mitgliedsnummern','Insurance and membership numbers',0),
 ('banking','Konten und gewünschte Unterstützung, keine Zugangsdaten','Accounts and desired assistance, no login credentials',0),
 ('contracts','Miete, Verträge und Fristen','Rent, contracts and deadlines',0),
 ('documents','Noch benötigte Nachweise','Outstanding evidence',0),
 ('other','Weitere fallbezogene Frage','Other case-specific question',1);

-- OCR/manual extraction candidate: never an active court order or confirmed fact.
CREATE TABLE court_extraction_candidates (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 candidate_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 revision BIGINT UNSIGNED NOT NULL,
 source_document_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 document_kind ENUM('order','appointment_certificate','restricted_certificate','other') NOT NULL,
 extraction_method ENUM('manual','pdf_text','ocr','other') NOT NULL,
 candidate_fields JSON NOT NULL,
 status ENUM('pending','reviewed','rejected') NOT NULL,
 review_note VARCHAR(1000),
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 PRIMARY KEY (organization_id,case_id,client_id,candidate_id,revision),
 CHECK (revision>0 AND JSON_TYPE(candidate_fields)='OBJECT'),
 CHECK (status='pending' OR (review_note IS NOT NULL AND CHAR_LENGTH(TRIM(review_note))>0)),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases(organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships(organization_id,membership_id),
 FOREIGN KEY (organization_id,case_id,source_document_id) REFERENCES documents(organization_id,case_id,document_id)
) ENGINE=InnoDB;

-- The intake collects only missing/uncertain items. Answer is kept in the canonical
-- domain record after review, not duplicated in this checklist. PDF output is private.
CREATE TABLE case_intake_question_versions (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 item_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 revision BIGINT UNSIGNED NOT NULL,
 question_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 status ENUM('missing','needs_confirmation','provided','reviewed','not_applicable','declined') NOT NULL,
 collection_channel ENUM('conversation','private_pdf','portal','office','other') NOT NULL,
 reason VARCHAR(500) NOT NULL,
 source_document_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 PRIMARY KEY (organization_id,case_id,client_id,item_id,revision),
 CHECK (revision>0 AND CHAR_LENGTH(TRIM(reason))>0),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases(organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships(organization_id,membership_id),
 FOREIGN KEY (organization_id,case_id,source_document_id) REFERENCES documents(organization_id,case_id,document_id),
 FOREIGN KEY (question_code) REFERENCES intake_question_catalog(question_code)
) ENGINE=InnoDB;

-- A proposal is never permission. Only a verified applicable court revision
-- and expressly checked necessity can support an approved or documented notice.
CREATE TABLE case_guardian_notice_versions (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 notice_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 revision BIGINT UNSIGNED NOT NULL,
 authority_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 order_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 order_revision INT UNSIGNED NOT NULL,
 scope_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 proof_document_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 proof_kind ENUM('none','restricted_certificate','appointment_certificate','other') NOT NULL DEFAULT 'none',
 purpose VARCHAR(500) NOT NULL,
 necessity_reason VARCHAR(1000),
 data_minimization_reviewed BOOLEAN NOT NULL DEFAULT FALSE,
 status ENUM('proposed','not_needed','approved','sent','cancelled') NOT NULL,
 transmission_reference VARCHAR(250),
 sent_at DATETIME(6),
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 PRIMARY KEY (organization_id,case_id,client_id,notice_id,revision),
 CHECK (revision>0 AND CHAR_LENGTH(TRIM(purpose))>0),
 CHECK ((proof_kind='none' AND proof_document_id IS NULL) OR (proof_kind<>'none' AND proof_document_id IS NOT NULL)),
 CHECK (status NOT IN ('approved','sent') OR (necessity_reason IS NOT NULL AND CHAR_LENGTH(TRIM(necessity_reason))>0 AND data_minimization_reviewed=1)),
 CHECK ((status='sent' AND sent_at IS NOT NULL AND transmission_reference IS NOT NULL AND CHAR_LENGTH(TRIM(transmission_reference))>0) OR (status<>'sent' AND sent_at IS NULL AND transmission_reference IS NULL)),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases(organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships(organization_id,membership_id),
 FOREIGN KEY (organization_id,client_id,order_id,order_revision,case_id) REFERENCES court_order_revisions(organization_id,client_id,order_id,revision,case_id),
 FOREIGN KEY (organization_id,case_id,proof_document_id) REFERENCES documents(organization_id,case_id,document_id),
 FOREIGN KEY (authority_id) REFERENCES authorities(authority_id),
 FOREIGN KEY (organization_id,client_id,order_id,order_revision,scope_code) REFERENCES court_order_scopes(organization_id,client_id,order_id,revision,scope_code)
) ENGINE=InnoDB;

DELIMITER //
CREATE TRIGGER extraction_intake_insert BEFORE INSERT ON court_extraction_candidates FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'guardianship.intake.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='INTAKE_WRITE_FORBIDDEN'; END IF;
 IF NEW.status='reviewed' AND NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'guardianship.verify') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='INTAKE_REVIEW_FORBIDDEN'; END IF;
END//
CREATE TRIGGER question_intake_insert BEFORE INSERT ON case_intake_question_versions FOR EACH ROW
BEGIN
 DECLARE s BOOLEAN DEFAULT NULL;
 SELECT health_sensitive INTO s FROM intake_question_catalog WHERE question_code=NEW.question_code AND active=1;
 IF s IS NULL OR NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'guardianship.intake.write') OR (s=1 AND NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'health.write')) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='INTAKE_WRITE_FORBIDDEN'; END IF;
END//
CREATE TRIGGER notice_intake_insert BEFORE INSERT ON case_guardian_notice_versions FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'guardianship.intake.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='INTAKE_WRITE_FORBIDDEN'; END IF;
 IF NEW.status IN ('approved','sent') THEN
  IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'guardianship.notice.approve') OR NOT EXISTS (
   SELECT 1 FROM court_order_revisions o JOIN court_order_verifications v ON v.organization_id=o.organization_id AND v.client_id=o.client_id AND v.order_id=o.order_id AND v.revision=o.revision
   WHERE o.organization_id=NEW.organization_id AND o.case_id=NEW.case_id AND o.client_id=NEW.client_id AND o.order_id=NEW.order_id AND o.revision=NEW.order_revision
   AND o.decision_kind<>'termination' AND o.effective_from<=UTC_DATE() AND (o.effective_until IS NULL OR o.effective_until>=UTC_DATE())
   AND NOT EXISTS (SELECT 1 FROM court_order_revisions n WHERE n.organization_id=o.organization_id AND n.client_id=o.client_id AND n.order_id=o.order_id AND n.effective_from<=UTC_DATE() AND (n.effective_from>o.effective_from OR (n.effective_from=o.effective_from AND n.revision>o.revision)))
  ) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='NOTICE_APPROVAL_FORBIDDEN'; END IF;
 END IF;
 IF NEW.status='sent' AND NOT EXISTS (
  SELECT 1 FROM case_guardian_notice_versions a WHERE a.organization_id=NEW.organization_id AND a.case_id=NEW.case_id AND a.client_id=NEW.client_id AND a.notice_id=NEW.notice_id AND a.revision=NEW.revision-1 AND a.status='approved' AND a.authority_id=NEW.authority_id AND a.order_id=NEW.order_id AND a.order_revision=NEW.order_revision AND a.scope_code=NEW.scope_code AND a.proof_kind=NEW.proof_kind AND (a.proof_document_id <=> NEW.proof_document_id) AND a.purpose=NEW.purpose AND a.necessity_reason=NEW.necessity_reason
 ) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='NOTICE_PRIOR_APPROVAL_REQUIRED'; END IF;
END//
CREATE TRIGGER extraction_intake_no_update BEFORE UPDATE ON court_extraction_candidates FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_INTAKE_HISTORY'; END//
CREATE TRIGGER extraction_intake_no_delete BEFORE DELETE ON court_extraction_candidates FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_INTAKE_HISTORY'; END//
CREATE TRIGGER question_intake_no_update BEFORE UPDATE ON case_intake_question_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_INTAKE_HISTORY'; END//
CREATE TRIGGER question_intake_no_delete BEFORE DELETE ON case_intake_question_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_INTAKE_HISTORY'; END//
CREATE TRIGGER notice_intake_no_update BEFORE UPDATE ON case_guardian_notice_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_INTAKE_HISTORY'; END//
CREATE TRIGGER notice_intake_no_delete BEFORE DELETE ON case_guardian_notice_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_INTAKE_HISTORY'; END//
DELIMITER ;
