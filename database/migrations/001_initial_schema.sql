-- BetreuungsSystem · Phase 2 · MySQL 8.4 / InnoDB
-- Initialmigration für eine NEUE Datenbank. Kein DROP, keine Echtdaten.
-- Initial migration for a NEW database. No DROP, no real data.
SET NAMES utf8mb4;
SET time_zone = '+00:00';

CREATE TABLE organizations (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 name VARCHAR(200) NOT NULL
) ENGINE=InnoDB;
CREATE TABLE users (
 user_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 login_name VARCHAR(254) NOT NULL UNIQUE,
 preferred_locale ENUM('de','en') NOT NULL DEFAULT 'de',
 is_active BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;
CREATE TABLE memberships (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 membership_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 user_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 role_code VARCHAR(40) NOT NULL,
 PRIMARY KEY (organization_id,membership_id),
 UNIQUE (organization_id,user_id),
 FOREIGN KEY (organization_id) REFERENCES organizations(organization_id),
 FOREIGN KEY (user_id) REFERENCES users(user_id)
) ENGINE=InnoDB;
CREATE TABLE clients (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 display_name VARCHAR(200) NOT NULL,
 PRIMARY KEY (organization_id,client_id),
 FOREIGN KEY (organization_id) REFERENCES organizations(organization_id)
) ENGINE=InnoDB;
CREATE TABLE cases (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 title VARCHAR(240) NOT NULL,
 case_status VARCHAR(40) NOT NULL DEFAULT 'open',
 PRIMARY KEY (organization_id,case_id),
 FOREIGN KEY (organization_id,client_id) REFERENCES clients(organization_id,client_id)
) ENGINE=InnoDB;
CREATE TABLE case_permissions (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 membership_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 permission_code VARCHAR(40) NOT NULL,
 valid_from DATETIME(6) NOT NULL,
 valid_until DATETIME(6),
 revoked_at DATETIME(6),
 PRIMARY KEY (organization_id,case_id,membership_id,permission_code,valid_from),
 CHECK (valid_until IS NULL OR valid_until > valid_from),
 FOREIGN KEY (organization_id,case_id) REFERENCES cases(organization_id,case_id),
 FOREIGN KEY (organization_id,membership_id) REFERENCES memberships(organization_id,membership_id)
) ENGINE=InnoDB;
CREATE TABLE case_references (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 reference_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 authority VARCHAR(240) NOT NULL,
 file_reference VARCHAR(150) NOT NULL,
 valid_from DATE NOT NULL,
 valid_until DATE,
 PRIMARY KEY (organization_id,case_id,reference_id),
 CHECK (valid_until IS NULL OR valid_until >= valid_from),
 FOREIGN KEY (organization_id,case_id) REFERENCES cases(organization_id,case_id)
) ENGINE=InnoDB;
CREATE TABLE applications (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 application_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 application_type VARCHAR(40) NOT NULL,
 schema_version SMALLINT UNSIGNED NOT NULL,
 period_from DATE,
 period_until DATE,
 PRIMARY KEY (organization_id,case_id,application_id),
 CHECK (schema_version > 0),
 CHECK (period_until IS NULL OR period_from IS NULL OR period_until >= period_from),
 FOREIGN KEY (organization_id,case_id) REFERENCES cases(organization_id,case_id)
) ENGINE=InnoDB;

-- Nur bestätigte Ereignisse gelangen in changes; ungeklärte Eingänge bleiben in import_items.
-- Only confirmed events enter changes. Unresolved incoming data stays in import_items.
-- Im ersten Inkrement enthält jedes Ereignis einen vollständigen Antragsstand.
-- Each confirmed event stores a full snapshot of the application in this first increment.
CREATE TABLE changes (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 application_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 change_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 predecessor_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 predecessor_key CHAR(36) CHARACTER SET ascii COLLATE ascii_bin
   GENERATED ALWAYS AS (COALESCE(predecessor_id,'00000000-0000-0000-0000-000000000000')) STORED,
 reference_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 effective_from DATE NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 snapshot JSON NOT NULL,
 snapshot_hash BINARY(32) NOT NULL,
 PRIMARY KEY (organization_id,case_id,application_id,change_id),
 UNIQUE (organization_id,case_id,application_id,predecessor_key),
 UNIQUE (organization_id,case_id,application_id,effective_from),
 CHECK (change_id <> '00000000-0000-0000-0000-000000000000'),
 CHECK (JSON_TYPE(snapshot) = 'OBJECT'),
 FOREIGN KEY (organization_id,case_id,application_id) REFERENCES applications(organization_id,case_id,application_id),
 FOREIGN KEY (organization_id,case_id,reference_id) REFERENCES case_references(organization_id,case_id,reference_id),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships(organization_id,membership_id),
 FOREIGN KEY (organization_id,case_id,application_id,predecessor_id)
   REFERENCES changes(organization_id,case_id,application_id,change_id)
) ENGINE=InnoDB;
CREATE TABLE application_versions (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 application_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 revision BIGINT UNSIGNED NOT NULL,
 change_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 created_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 PRIMARY KEY (organization_id,case_id,application_id,revision),
 UNIQUE (organization_id,case_id,application_id,change_id),
 FOREIGN KEY (organization_id,case_id,application_id,change_id)
   REFERENCES changes(organization_id,case_id,application_id,change_id)
) ENGINE=InnoDB;
CREATE TABLE imports (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 import_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 imported_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 file_hash BINARY(32) NOT NULL,
 PRIMARY KEY (organization_id,import_id),
 FOREIGN KEY (organization_id) REFERENCES organizations(organization_id)
) ENGINE=InnoDB;
CREATE TABLE import_items (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 import_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 item_no INT UNSIGNED NOT NULL,
 claimed_case_id VARCHAR(128),
 claimed_application_id VARCHAR(128),
 claimed_change_id VARCHAR(128),
 claimed_predecessor_id VARCHAR(128),
 payload_hash BINARY(32),
 -- Wartende Inhalte bleiben außerhalb der bestätigten Historie; ggf. geschützte Ablage nutzen.
 -- Pending content is NOT stored as a confirmed event; use protected storage if needed.
 protected_payload_ref VARCHAR(250),
 outcome ENUM('pending','accepted','duplicate','conflict','rejected') NOT NULL,
 reason_code VARCHAR(80),
 confirmed_case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 confirmed_application_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 confirmed_change_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 PRIMARY KEY (organization_id,import_id,item_no),
 CHECK ((confirmed_case_id IS NULL AND confirmed_application_id IS NULL AND confirmed_change_id IS NULL)
 OR (confirmed_case_id IS NOT NULL AND confirmed_application_id IS NOT NULL AND confirmed_change_id IS NOT NULL)),
 FOREIGN KEY (organization_id,import_id) REFERENCES imports(organization_id,import_id),
 FOREIGN KEY (organization_id,confirmed_case_id,confirmed_application_id,confirmed_change_id)
 REFERENCES changes(organization_id,case_id,application_id,change_id)
) ENGINE=InnoDB;
CREATE TABLE status_events (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 application_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 status_event_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 status_code VARCHAR(40) NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 PRIMARY KEY (organization_id,case_id,application_id,status_event_id),
 FOREIGN KEY (organization_id,case_id,application_id) REFERENCES applications(organization_id,case_id,application_id)
) ENGINE=InnoDB;
CREATE TABLE documents (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 document_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 application_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 revision BIGINT UNSIGNED,
 storage_ref VARCHAR(250) NOT NULL,
 released_at TIMESTAMP(6),
 PRIMARY KEY (organization_id,case_id,document_id),
 CHECK ((application_id IS NULL AND revision IS NULL) OR (application_id IS NOT NULL AND revision IS NOT NULL)),
 FOREIGN KEY (organization_id,case_id) REFERENCES cases(organization_id,case_id),
 FOREIGN KEY (organization_id,case_id,application_id,revision)
 REFERENCES application_versions(organization_id,case_id,application_id,revision)
) ENGINE=InnoDB;
CREATE TABLE messages (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 message_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 sender_membership_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 body TEXT NOT NULL,
 visibility ENUM('internal','released') NOT NULL DEFAULT 'internal',
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 PRIMARY KEY (organization_id,case_id,message_id),
 FOREIGN KEY (organization_id,case_id) REFERENCES cases(organization_id,case_id),
 FOREIGN KEY (organization_id,sender_membership_id) REFERENCES memberships(organization_id,membership_id)
) ENGINE=InnoDB;
CREATE TABLE audit_log (
 audit_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 actor_membership_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 action_code VARCHAR(80) NOT NULL,
 result_code VARCHAR(40) NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,case_id) REFERENCES cases(organization_id,case_id),
 FOREIGN KEY (organization_id,actor_membership_id) REFERENCES memberships(organization_id,membership_id)
) ENGINE=InnoDB;

-- Übersetzbare Systembegriffe / Translatable system terms (not personal data).
CREATE TABLE labels (
 domain_code VARCHAR(40) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 item_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 locale ENUM('de','en') NOT NULL,
 label VARCHAR(240) NOT NULL,
 PRIMARY KEY (domain_code,item_code,locale)
) ENGINE=InnoDB;
INSERT INTO labels(domain_code,item_code,locale,label) VALUES
 ('application_type','initial','de','Erstantrag'), ('application_type','initial','en','Initial application'),
 ('application_type','renewal','de','Weiterbewilligungsantrag'), ('application_type','renewal','en','Renewal application'),
 ('application_type','change_notice','de','Veränderungsmitteilung'), ('application_type','change_notice','en','Change notification'),
 ('case_status','open','de','Offen'), ('case_status','open','en','Open'),
 ('case_status','closed','de','Abgeschlossen'), ('case_status','closed','en','Closed'),
 ('import_outcome','pending','de','Wartend'), ('import_outcome','pending','en','Pending'),
 ('import_outcome','accepted','de','Angenommen'), ('import_outcome','accepted','en','Accepted'),
 ('import_outcome','duplicate','de','Duplikat'), ('import_outcome','duplicate','en','Duplicate'),
 ('import_outcome','conflict','de','Konflikt'), ('import_outcome','conflict','en','Conflict'),
 ('import_outcome','rejected','de','Abgelehnt'), ('import_outcome','rejected','en','Rejected'),
 ('application_status','draft','de','Entwurf'), ('application_status','draft','en','Draft'),
 ('application_status','ready_for_review','de','Bereit zur Prüfung'), ('application_status','ready_for_review','en','Ready for review'),
 ('application_status','released','de','Freigegeben'), ('application_status','released','en','Released'),
 ('application_status','sent','de','Versandt'), ('application_status','sent','en','Sent'),
 ('application_status','query_open','de','Rückfrage offen'), ('application_status','query_open','en','Query open'),
 ('application_status','closed','de','Abgeschlossen'), ('application_status','closed','en','Closed');
