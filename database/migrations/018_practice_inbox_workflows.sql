-- BetreuungsSystem | MySQL 8.4 / InnoDB | Office intake, task triage, evidence, correspondence and workflow suggestions
-- Additive migration; no real data, DROP or UPDATE of existing tables.
-- Trusted backend must bind recorded_by to authenticated actor; no direct end-user SQL access.
SET NAMES utf8mb4;
SET time_zone='+00:00';

CREATE TABLE office_intake_items (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 intake_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 channel_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 source_system VARCHAR(80) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 external_ref VARCHAR(150) CHARACTER SET ascii COLLATE ascii_bin NULL,
 received_at DATETIME(6) NOT NULL,
 payload_hash BINARY(32) NOT NULL,
 protected_storage_ref VARCHAR(250) NOT NULL,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 PRIMARY KEY (organization_id,intake_id),
 UNIQUE (organization_id,source_system,external_ref),
 FOREIGN KEY (organization_id) REFERENCES organizations (organization_id)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_office_intake_items_bi BEFORE INSERT ON office_intake_items FOR EACH ROW
BEGIN
 IF NOT practice_has_office_permission(NEW.organization_id,NEW.recorded_by,'intake.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_OFFICE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_office_intake_items_bu BEFORE UPDATE ON office_intake_items FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_office_intake_items_bd BEFORE DELETE ON office_intake_items FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE office_intake_events (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 intake_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 intake_state ENUM('unassigned','assigned','reopened','rejected') NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NULL,
 document_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NULL,
 reason VARCHAR(500) NOT NULL,
 CHECK ((intake_state='assigned' AND case_id IS NOT NULL AND document_id IS NOT NULL) OR (intake_state<>'assigned' AND case_id IS NULL AND document_id IS NULL)),
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 revision BIGINT UNSIGNED NOT NULL,
 predecessor_revision BIGINT UNSIGNED NULL,
 PRIMARY KEY (organization_id,intake_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,intake_id,predecessor_revision) REFERENCES office_intake_events (organization_id,intake_id,revision),
 FOREIGN KEY (organization_id) REFERENCES organizations (organization_id),
 FOREIGN KEY (organization_id,intake_id) REFERENCES office_intake_items (organization_id,intake_id),
 FOREIGN KEY (organization_id,case_id,document_id) REFERENCES documents (organization_id,case_id,document_id)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_office_intake_events_bi BEFORE INSERT ON office_intake_events FOR EACH ROW
BEGIN
 IF NOT practice_has_office_permission(NEW.organization_id,NEW.recorded_by,'intake.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_OFFICE_FORBIDDEN'; END IF;
 IF NEW.intake_state='assigned' AND NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'correspondence.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
 IF NEW.revision=1 AND NEW.intake_state<>'unassigned' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_INITIAL_INTAKE_STATE'; END IF;
END//

CREATE TRIGGER bp_office_intake_events_bu BEFORE UPDATE ON office_intake_events FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_office_intake_events_bd BEFORE DELETE ON office_intake_events FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE SQL SECURITY INVOKER VIEW office_intake_latest AS SELECT e.* FROM office_intake_events e WHERE NOT EXISTS(SELECT 1 FROM office_intake_events n WHERE n.organization_id=e.organization_id AND n.intake_id=e.intake_id AND n.revision>e.revision);

CREATE TABLE practice_work_item_details (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 record_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 work_item_revision BIGINT UNSIGNED NOT NULL,
 priority_code ENUM('low','normal','high','critical') NOT NULL,
 priority_reason VARCHAR(500) NOT NULL,
 blocked_flag BOOLEAN NOT NULL DEFAULT FALSE,
 parent_record_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NULL,
 parent_revision BIGINT UNSIGNED NULL,
 CHECK ((parent_record_id IS NULL AND parent_revision IS NULL) OR (parent_record_id IS NOT NULL AND parent_revision IS NOT NULL AND parent_record_id<>record_id)),
 valid_from DATE NOT NULL,
 valid_until DATE NULL,
 CHECK (valid_until IS NULL OR valid_until>=valid_from),
 source_document_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NULL,
 FOREIGN KEY (organization_id,case_id,source_document_id) REFERENCES documents (organization_id,case_id,document_id),
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 revision BIGINT UNSIGNED NOT NULL,
 predecessor_revision BIGINT UNSIGNED NULL,
 PRIMARY KEY (organization_id,case_id,client_id,record_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,case_id,client_id,record_id,predecessor_revision) REFERENCES practice_work_item_details (organization_id,case_id,client_id,record_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,case_id,client_id,record_id,work_item_revision) REFERENCES case_work_item_versions (organization_id,case_id,client_id,record_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id,parent_record_id,parent_revision) REFERENCES case_work_item_versions (organization_id,case_id,client_id,record_id,revision)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_work_item_details_bi BEFORE INSERT ON practice_work_item_details FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'workflow.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_practice_work_item_details_bu BEFORE UPDATE ON practice_work_item_details FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_work_item_details_bd BEFORE DELETE ON practice_work_item_details FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE practice_evidence_requirements (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 requirement_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 work_record_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 work_revision BIGINT UNSIGNED NOT NULL,
 label VARCHAR(240) NOT NULL,
 evidence_status ENUM('required','requested','received','verified','waived','missing') NOT NULL,
 due_at DATETIME(6) NULL,
 reason VARCHAR(500) NULL,
 CHECK (evidence_status NOT IN ('verified','waived') OR reason IS NOT NULL),
 valid_from DATE NOT NULL,
 valid_until DATE NULL,
 CHECK (valid_until IS NULL OR valid_until>=valid_from),
 source_document_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NULL,
 FOREIGN KEY (organization_id,case_id,source_document_id) REFERENCES documents (organization_id,case_id,document_id),
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 revision BIGINT UNSIGNED NOT NULL,
 predecessor_revision BIGINT UNSIGNED NULL,
 PRIMARY KEY (organization_id,case_id,client_id,requirement_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,case_id,client_id,requirement_id,predecessor_revision) REFERENCES practice_evidence_requirements (organization_id,case_id,client_id,requirement_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,case_id,client_id,work_record_id,work_revision) REFERENCES case_work_item_versions (organization_id,case_id,client_id,record_id,revision)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_evidence_requirements_bi BEFORE INSERT ON practice_evidence_requirements FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'workflow.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_practice_evidence_requirements_bu BEFORE UPDATE ON practice_evidence_requirements FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_evidence_requirements_bd BEFORE DELETE ON practice_evidence_requirements FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE practice_evidence_document_links (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 link_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 requirement_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 requirement_revision BIGINT UNSIGNED NOT NULL,
 document_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 link_status ENUM('linked','withdrawn') NOT NULL,
 valid_from DATE NOT NULL,
 valid_until DATE NULL,
 CHECK (valid_until IS NULL OR valid_until>=valid_from),
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 revision BIGINT UNSIGNED NOT NULL,
 predecessor_revision BIGINT UNSIGNED NULL,
 PRIMARY KEY (organization_id,case_id,client_id,link_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,case_id,client_id,link_id,predecessor_revision) REFERENCES practice_evidence_document_links (organization_id,case_id,client_id,link_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,case_id,client_id,requirement_id,requirement_revision) REFERENCES practice_evidence_requirements (organization_id,case_id,client_id,requirement_id,revision),
 FOREIGN KEY (organization_id,case_id,document_id) REFERENCES documents (organization_id,case_id,document_id)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_evidence_document_links_bi BEFORE INSERT ON practice_evidence_document_links FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'workflow.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_practice_evidence_document_links_bu BEFORE UPDATE ON practice_evidence_document_links FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_evidence_document_links_bd BEFORE DELETE ON practice_evidence_document_links FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE practice_workflow_versions (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 workflow_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 trigger_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 label_de VARCHAR(240) NOT NULL,
 label_en VARCHAR(240) NOT NULL,
 interval_days INT UNSIGNED NULL,
 rule_json JSON NOT NULL,
 review_state ENUM('draft','approved','retired') NOT NULL,
 CHECK (interval_days IS NULL OR interval_days>0),
 CHECK (JSON_TYPE(rule_json)='OBJECT'),
 valid_from DATE NOT NULL,
 valid_until DATE NULL,
 CHECK (valid_until IS NULL OR valid_until>=valid_from),
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 revision BIGINT UNSIGNED NOT NULL,
 predecessor_revision BIGINT UNSIGNED NULL,
 PRIMARY KEY (organization_id,workflow_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,workflow_id,predecessor_revision) REFERENCES practice_workflow_versions (organization_id,workflow_id,revision),
 FOREIGN KEY (organization_id) REFERENCES organizations (organization_id)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_workflow_versions_bi BEFORE INSERT ON practice_workflow_versions FOR EACH ROW
BEGIN
 IF NOT practice_has_office_permission(NEW.organization_id,NEW.recorded_by,'workflow.configure') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_OFFICE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_practice_workflow_versions_bu BEFORE UPDATE ON practice_workflow_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_workflow_versions_bd BEFORE DELETE ON practice_workflow_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE practice_case_events (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 event_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 event_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 idempotency_key VARCHAR(150) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 occurred_at DATETIME(6) NOT NULL,
 source_document_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NULL,
 FOREIGN KEY (organization_id,case_id,source_document_id) REFERENCES documents (organization_id,case_id,document_id),
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 PRIMARY KEY (organization_id,case_id,client_id,event_id),
 UNIQUE (organization_id,case_id,client_id,event_code,idempotency_key),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_case_events_bi BEFORE INSERT ON practice_case_events FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'workflow.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_practice_case_events_bu BEFORE UPDATE ON practice_case_events FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_case_events_bd BEFORE DELETE ON practice_case_events FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE practice_workflow_suggestions (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 suggestion_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 event_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 workflow_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 workflow_revision BIGINT UNSIGNED NOT NULL,
 step_key VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 suggested_title VARCHAR(240) NOT NULL,
 suggested_due_at DATETIME(6) NULL,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 PRIMARY KEY (organization_id,case_id,client_id,suggestion_id),
 UNIQUE (organization_id,case_id,client_id,event_id,workflow_id,workflow_revision,step_key),
 FOREIGN KEY (organization_id,case_id,client_id,event_id) REFERENCES practice_case_events (organization_id,case_id,client_id,event_id),
 FOREIGN KEY (organization_id,workflow_id,workflow_revision) REFERENCES practice_workflow_versions (organization_id,workflow_id,revision)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_workflow_suggestions_bi BEFORE INSERT ON practice_workflow_suggestions FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'workflow.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
 IF NOT EXISTS(SELECT 1 FROM practice_workflow_versions w WHERE w.organization_id=NEW.organization_id AND w.workflow_id=NEW.workflow_id AND w.revision=NEW.workflow_revision AND w.review_state='approved' AND NOT EXISTS(SELECT 1 FROM practice_workflow_versions n WHERE n.organization_id=w.organization_id AND n.workflow_id=w.workflow_id AND n.revision>w.revision)) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_WORKFLOW_NOT_APPROVED'; END IF;
END//

CREATE TRIGGER bp_practice_workflow_suggestions_bu BEFORE UPDATE ON practice_workflow_suggestions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_workflow_suggestions_bd BEFORE DELETE ON practice_workflow_suggestions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE practice_suggestion_decisions (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 suggestion_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 decision ENUM('accepted','rejected','deferred') NOT NULL,
 work_record_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NULL,
 work_revision BIGINT UNSIGNED NULL,
 reason VARCHAR(500) NOT NULL,
 CHECK ((decision='accepted' AND work_record_id IS NOT NULL AND work_revision IS NOT NULL) OR (decision<>'accepted' AND work_record_id IS NULL AND work_revision IS NULL)),
 valid_from DATE NOT NULL,
 valid_until DATE NULL,
 CHECK (valid_until IS NULL OR valid_until>=valid_from),
 source_document_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NULL,
 FOREIGN KEY (organization_id,case_id,source_document_id) REFERENCES documents (organization_id,case_id,document_id),
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 revision BIGINT UNSIGNED NOT NULL,
 predecessor_revision BIGINT UNSIGNED NULL,
 PRIMARY KEY (organization_id,case_id,client_id,suggestion_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,case_id,client_id,suggestion_id,predecessor_revision) REFERENCES practice_suggestion_decisions (organization_id,case_id,client_id,suggestion_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,case_id,client_id,suggestion_id) REFERENCES practice_workflow_suggestions (organization_id,case_id,client_id,suggestion_id),
 FOREIGN KEY (organization_id,case_id,client_id,work_record_id,work_revision) REFERENCES case_work_item_versions (organization_id,case_id,client_id,record_id,revision)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_suggestion_decisions_bi BEFORE INSERT ON practice_suggestion_decisions FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'workflow.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_practice_suggestion_decisions_bu BEFORE UPDATE ON practice_suggestion_decisions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_suggestion_decisions_bd BEFORE DELETE ON practice_suggestion_decisions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE practice_correspondence_context (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 record_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 correspondence_revision BIGINT UNSIGNED NOT NULL,
 channel_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 thread_ref VARCHAR(150) CHARACTER SET ascii COLLATE ascii_bin NULL,
 reply_to_record_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NULL,
 reply_to_revision BIGINT UNSIGNED NULL,
 CHECK ((reply_to_record_id IS NULL AND reply_to_revision IS NULL) OR (reply_to_record_id IS NOT NULL AND reply_to_revision IS NOT NULL AND reply_to_record_id<>record_id)),
 valid_from DATE NOT NULL,
 valid_until DATE NULL,
 CHECK (valid_until IS NULL OR valid_until>=valid_from),
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 revision BIGINT UNSIGNED NOT NULL,
 predecessor_revision BIGINT UNSIGNED NULL,
 PRIMARY KEY (organization_id,case_id,client_id,record_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,case_id,client_id,record_id,predecessor_revision) REFERENCES practice_correspondence_context (organization_id,case_id,client_id,record_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,case_id,client_id,record_id,correspondence_revision) REFERENCES case_correspondence_versions (organization_id,case_id,client_id,record_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id,reply_to_record_id,reply_to_revision) REFERENCES case_correspondence_versions (organization_id,case_id,client_id,record_id,revision)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_correspondence_context_bi BEFORE INSERT ON practice_correspondence_context FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'correspondence.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_practice_correspondence_context_bu BEFORE UPDATE ON practice_correspondence_context FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_correspondence_context_bd BEFORE DELETE ON practice_correspondence_context FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE practice_dispatch_events (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 dispatch_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 correspondence_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 correspondence_revision BIGINT UNSIGNED NOT NULL,
 channel_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 dispatch_state ENUM('draft','approved','sent','failed','cancelled') NOT NULL,
 transmission_ref VARCHAR(150) NULL,
 event_at DATETIME(6) NOT NULL,
 CHECK (dispatch_state<>'sent' OR transmission_ref IS NOT NULL),
 valid_from DATE NOT NULL,
 valid_until DATE NULL,
 CHECK (valid_until IS NULL OR valid_until>=valid_from),
 source_document_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NULL,
 FOREIGN KEY (organization_id,case_id,source_document_id) REFERENCES documents (organization_id,case_id,document_id),
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 revision BIGINT UNSIGNED NOT NULL,
 predecessor_revision BIGINT UNSIGNED NULL,
 PRIMARY KEY (organization_id,case_id,client_id,dispatch_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,case_id,client_id,dispatch_id,predecessor_revision) REFERENCES practice_dispatch_events (organization_id,case_id,client_id,dispatch_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,case_id,client_id,correspondence_id,correspondence_revision) REFERENCES case_correspondence_versions (organization_id,case_id,client_id,record_id,revision)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_dispatch_events_bi BEFORE INSERT ON practice_dispatch_events FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'correspondence.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
 IF NEW.dispatch_state IN ('approved','sent') AND NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'correspondence.dispatch') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_DISPATCH_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_practice_dispatch_events_bu BEFORE UPDATE ON practice_dispatch_events FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_dispatch_events_bd BEFORE DELETE ON practice_dispatch_events FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;
