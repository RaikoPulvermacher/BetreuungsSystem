-- Migration 006: Gerichtliche Aufgabenbereiche, Unterstützung und Modulfreigaben
-- Court-assigned duties, practical support and module activation (no automatic legal/technical rights).
SET NAMES utf8mb4;
SET time_zone='+00:00';

CREATE TABLE guardianship_scope_types (
 scope_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 label_de VARCHAR(240) NOT NULL,
 label_en VARCHAR(240) NOT NULL,
 express_order_required BOOLEAN NOT NULL DEFAULT FALSE,
 active BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;
INSERT INTO guardianship_scope_types(scope_code,label_de,label_en,express_order_required) VALUES
 ('assets','Vermögenssorge','Asset management',0),
 ('banking','Bank- und Kontoangelegenheiten','Banking matters',0),
 ('health','Gesundheitssorge','Health matters',0),
 ('housing','Wohnungsangelegenheiten','Housing matters',0),
 ('residence','Aufenthaltsbestimmung','Determination of residence',0),
 ('authorities','Behörden- und Sozialleistungsangelegenheiten','Authorities and social benefits',0),
 ('insurance','Versicherungsangelegenheiten','Insurance matters',0),
 ('legal','Rechtsangelegenheiten','Legal matters',0),
 ('contracts','Vertragsangelegenheiten','Contracts',0),
 ('custodial_placement','Freiheitsentziehende Unterbringung','Custodial placement',1),
 ('liberty_restrictions','Freiheitsentziehende Maßnahmen','Liberty-restricting measures',1),
 ('residence_abroad','Gewöhnlicher Aufenthalt im Ausland','Habitual residence abroad',1),
 ('personal_contacts','Bestimmung des Umgangs','Determination of personal contacts',1),
 ('telecommunications','Telekommunikation und elektronische Kommunikation','Telecommunications and electronic communication',1),
 ('postal_control','Entgegennahme, Öffnen und Anhalten der Post','Receipt, opening and withholding of mail',1),
 ('control_attorney','Kontrollbetreuung','Supervision of attorney-in-fact',0),
 ('other','Sonstiger ausdrücklich angeordneter Bereich','Other expressly ordered area',0);

CREATE TABLE module_catalog (
 module_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 label_de VARCHAR(240) NOT NULL,
 label_en VARCHAR(240) NOT NULL,
 portal_eligible BOOLEAN NOT NULL DEFAULT FALSE,
 active BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;
INSERT INTO module_catalog(module_code,label_de,label_en,portal_eligible) VALUES
 ('client_records','Stammdaten und Kontakte','Client records and contacts',0),
 ('court_orders','Gerichtsbeschlüsse und Aufgabenkreise','Court orders and assigned duties',0),
 ('documents','Digitale Akte und Dokumente','Digital file and documents',1),
 ('applications','Anträge, Bescheide und Status','Applications, decisions and status',1),
 ('authority_contacts','Behörden und Institutionen','Authorities and institutions',1),
 ('finance_overview','Finanzübersicht','Financial overview',1),
 ('funds_requests','Geldanfragen','Funds requests',1),
 ('bank_accounts','Konten und Buchungen','Bank accounts and transactions',1),
 ('assets_inventory','Vermögensverzeichnis','Asset inventory',1),
 ('accounting','Rechnungslegung und Belege','Accounting and receipts',0),
 ('health','Gesundheitsangelegenheiten','Health matters',1),
 ('insurance','Kranken-, Pflege- und andere Versicherungen','Health, care and other insurance',1),
 ('housing','Wohnen und Mietangelegenheiten','Housing and tenancy',1),
 ('contracts','Verträge und Verbindlichkeiten','Contracts and liabilities',1),
 ('appointments','Termine, Fristen und Wiedervorlagen','Appointments, deadlines and reminders',1),
 ('communication','Nachrichten und Korrespondenz','Messages and correspondence',1),
 ('reports','Anfangs-, Jahres- und Abschlussberichte','Initial, annual and final reports',0),
 ('remuneration','Betreuervergütung und Abrechnung','Guardian remuneration and billing',0),
 ('care_network','Hilfenetz und Ansprechpartner','Support network and contacts',1),
 ('activity_log','Tätigkeitsdokumentation','Activity documentation',0),
 ('secure_court_mail','Sichere gerichtliche Kommunikation (eBO-Adapter)','Secure court communication (eBO adapter)',0),
 ('assistant','KI-Statusauskunft','AI status assistant',1),
 ('mobile_portal','Mobiles Portal / PWA','Mobile portal / PWA',1),
 ('export','Datenexport und Auskunft','Data export and access',1);

-- Person and case must agree; the source document belongs to the same case.
ALTER TABLE cases ADD UNIQUE KEY uq_case_client (organization_id,case_id,client_id);

CREATE TABLE court_order_revisions (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 order_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 revision INT UNSIGNED NOT NULL,
 guardian_membership_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 court_authority_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 source_document_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 court_reference VARCHAR(150) NOT NULL,
 decision_kind ENUM('appointment','amendment','termination') NOT NULL,
 decision_date DATE NOT NULL,
 effective_from DATE NOT NULL,
 effective_until DATE,
 review_due DATE,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 PRIMARY KEY (organization_id,client_id,order_id,revision),
 UNIQUE KEY uq_order_case (organization_id,client_id,order_id,revision,case_id),
 CHECK (revision>0 AND CHAR_LENGTH(TRIM(court_reference))>0),
 CHECK (effective_until IS NULL OR effective_until>=effective_from),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases(organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,case_id,source_document_id) REFERENCES documents(organization_id,case_id,document_id),
 FOREIGN KEY (court_authority_id) REFERENCES authorities(authority_id),
 FOREIGN KEY (organization_id,guardian_membership_id) REFERENCES memberships(organization_id,membership_id),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships(organization_id,membership_id)
) ENGINE=InnoDB;

CREATE TABLE court_order_scopes (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 order_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 revision INT UNSIGNED NOT NULL,
 scope_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 ordered_wording TEXT NOT NULL,
 consent_reservation ENUM('unknown','not_ordered','ordered') NOT NULL DEFAULT 'unknown',
 reservation_wording TEXT,
 PRIMARY KEY (organization_id,client_id,order_id,revision,scope_code),
 CHECK (CHAR_LENGTH(TRIM(ordered_wording))>0),
 CHECK ((consent_reservation='ordered' AND reservation_wording IS NOT NULL AND CHAR_LENGTH(TRIM(reservation_wording))>0) OR (consent_reservation<>'ordered' AND reservation_wording IS NULL)),
 FOREIGN KEY (organization_id,client_id,order_id,revision) REFERENCES court_order_revisions(organization_id,client_id,order_id,revision),
 FOREIGN KEY (scope_code) REFERENCES guardianship_scope_types(scope_code)
) ENGINE=InnoDB;

-- Verified snapshot seal; not a new court decision, not a technical permission.
CREATE TABLE court_order_verifications (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 order_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 revision INT UNSIGNED NOT NULL,
 verified_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 verified_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 PRIMARY KEY (organization_id,client_id,order_id,revision),
 FOREIGN KEY (organization_id,client_id,order_id,revision) REFERENCES court_order_revisions(organization_id,client_id,order_id,revision),
 FOREIGN KEY (organization_id,verified_by) REFERENCES memberships(organization_id,membership_id)
) ENGINE=InnoDB;

-- Practical arrangements, not legal capacity. Explicit unknown and version history.
CREATE TABLE client_support_profiles (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 scope_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 revision BIGINT UNSIGNED NOT NULL,
 support_mode ENUM('unknown','self_managed','assisted','guardian_handles_tasks') NOT NULL,
 client_wishes TEXT,
 agreed_arrangement TEXT,
 effective_from DATE NOT NULL,
 review_due DATE,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 PRIMARY KEY (organization_id,client_id,scope_code,revision),
 CHECK (revision>0),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases(organization_id,case_id,client_id),
 FOREIGN KEY (scope_code) REFERENCES guardianship_scope_types(scope_code),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships(organization_id,membership_id)
) ENGINE=InnoDB;

-- Explicit activation per client/case. No row = disabled. No permission grants here.
CREATE TABLE client_module_events (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 module_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 revision BIGINT UNSIGNED NOT NULL,
 office_enabled BOOLEAN NOT NULL,
 portal_enabled BOOLEAN NOT NULL,
 reason VARCHAR(500) NOT NULL,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 PRIMARY KEY (organization_id,client_id,case_id,module_code,revision),
 CHECK (revision>0 AND office_enabled IN (0,1) AND portal_enabled IN (0,1) AND portal_enabled<=office_enabled AND CHAR_LENGTH(TRIM(reason))>0),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases(organization_id,case_id,client_id),
 FOREIGN KEY (module_code) REFERENCES module_catalog(module_code),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships(organization_id,membership_id)
) ENGINE=InnoDB;

DELIMITER //
-- Serialize verification and scope insertion by locking the parent order.
CREATE TRIGGER order_scope_before_insert BEFORE INSERT ON court_order_scopes FOR EACH ROW
BEGIN
 DECLARE k VARCHAR(20);
 SELECT decision_kind INTO k FROM court_order_revisions WHERE organization_id=NEW.organization_id AND client_id=NEW.client_id AND order_id=NEW.order_id AND revision=NEW.revision FOR UPDATE;
 IF k='termination' OR EXISTS(SELECT 1 FROM court_order_verifications WHERE organization_id=NEW.organization_id AND client_id=NEW.client_id AND order_id=NEW.order_id AND revision=NEW.revision) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='ORDER_SCOPE_CLOSED'; END IF;
END//
CREATE TRIGGER order_verify_before_insert BEFORE INSERT ON court_order_verifications FOR EACH ROW
BEGIN
 DECLARE k VARCHAR(20);
 DECLARE c CHAR(36);
 SELECT decision_kind,case_id INTO k,c FROM court_order_revisions WHERE organization_id=NEW.organization_id AND client_id=NEW.client_id AND order_id=NEW.order_id AND revision=NEW.revision FOR UPDATE;
 IF k IS NULL OR (k<>'termination' AND NOT EXISTS(SELECT 1 FROM court_order_scopes WHERE organization_id=NEW.organization_id AND client_id=NEW.client_id AND order_id=NEW.order_id AND revision=NEW.revision)) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='ORDER_INCOMPLETE'; END IF;
 IF NOT EXISTS(SELECT 1 FROM case_permissions p JOIN memberships m ON m.organization_id=p.organization_id AND m.membership_id=p.membership_id JOIN users u ON u.user_id=m.user_id WHERE p.organization_id=NEW.organization_id AND p.case_id=c AND p.membership_id=NEW.verified_by AND p.permission_code='guardianship.verify' AND p.revoked_at IS NULL AND p.valid_from<=UTC_TIMESTAMP(6) AND (p.valid_until IS NULL OR p.valid_until>UTC_TIMESTAMP(6)) AND u.is_active=1) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='ORDER_VERIFY_FORBIDDEN'; END IF;
END//
CREATE TRIGGER module_event_before_insert BEFORE INSERT ON client_module_events FOR EACH ROW
BEGIN
 IF NOT EXISTS(SELECT 1 FROM case_permissions p JOIN memberships m ON m.organization_id=p.organization_id AND m.membership_id=p.membership_id JOIN users u ON u.user_id=m.user_id WHERE p.organization_id=NEW.organization_id AND p.case_id=NEW.case_id AND p.membership_id=NEW.recorded_by AND p.permission_code='module.configure' AND p.revoked_at IS NULL AND p.valid_from<=UTC_TIMESTAMP(6) AND (p.valid_until IS NULL OR p.valid_until>UTC_TIMESTAMP(6)) AND u.is_active=1) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='MODULE_CONFIGURE_FORBIDDEN'; END IF;
 IF NEW.office_enabled=1 AND NOT EXISTS(SELECT 1 FROM module_catalog WHERE module_code=NEW.module_code AND active=1 AND (NEW.portal_enabled=0 OR portal_eligible=1)) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='MODULE_NOT_AVAILABLE'; END IF;
END//
CREATE TRIGGER order_rev_no_update BEFORE UPDATE ON court_order_revisions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_GUARDIANSHIP_HISTORY'; END//
CREATE TRIGGER order_rev_no_delete BEFORE DELETE ON court_order_revisions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_GUARDIANSHIP_HISTORY'; END//
CREATE TRIGGER order_scope_no_update BEFORE UPDATE ON court_order_scopes FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_GUARDIANSHIP_HISTORY'; END//
CREATE TRIGGER order_scope_no_delete BEFORE DELETE ON court_order_scopes FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_GUARDIANSHIP_HISTORY'; END//
CREATE TRIGGER order_verify_no_update BEFORE UPDATE ON court_order_verifications FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_GUARDIANSHIP_HISTORY'; END//
CREATE TRIGGER order_verify_no_delete BEFORE DELETE ON court_order_verifications FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_GUARDIANSHIP_HISTORY'; END//
CREATE TRIGGER support_profile_no_update BEFORE UPDATE ON client_support_profiles FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_GUARDIANSHIP_HISTORY'; END//
CREATE TRIGGER support_profile_no_delete BEFORE DELETE ON client_support_profiles FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_GUARDIANSHIP_HISTORY'; END//
CREATE TRIGGER module_event_no_update BEFORE UPDATE ON client_module_events FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_GUARDIANSHIP_HISTORY'; END//
CREATE TRIGGER module_event_no_delete BEFORE DELETE ON client_module_events FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_GUARDIANSHIP_HISTORY'; END//
DELIMITER ;
