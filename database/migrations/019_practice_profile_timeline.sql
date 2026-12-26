-- BetreuungsSystem | MySQL 8.4 / InnoDB | Profile, health, substitution, visits, report periods and distinct timelines
-- Additive migration; no real data, DROP or UPDATE of existing tables.
-- Trusted backend must bind recorded_by to authenticated actor; no direct end-user SQL access.
SET NAMES utf8mb4;
SET time_zone='+00:00';

CREATE TABLE practice_emergency_contacts (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 record_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 network_record_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 network_revision BIGINT UNSIGNED NOT NULL,
 priority_no SMALLINT UNSIGNED NOT NULL,
 contact_note VARCHAR(500) NULL,
 CHECK (priority_no>0),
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
 FOREIGN KEY (organization_id,case_id,client_id,record_id,predecessor_revision) REFERENCES practice_emergency_contacts (organization_id,case_id,client_id,record_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,case_id,client_id,network_record_id,network_revision) REFERENCES client_network_versions (organization_id,case_id,client_id,record_id,revision)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_emergency_contacts_bi BEFORE INSERT ON practice_emergency_contacts FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'profile.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_practice_emergency_contacts_bu BEFORE UPDATE ON practice_emergency_contacts FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_emergency_contacts_bd BEFORE DELETE ON practice_emergency_contacts FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE practice_guardian_substitutions (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 record_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 order_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 order_revision INT UNSIGNED NOT NULL,
 substitute_membership_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 substitution_status ENUM('proposed','confirmed','ended') NOT NULL,
 reason VARCHAR(500) NOT NULL,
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
 FOREIGN KEY (organization_id,case_id,client_id,record_id,predecessor_revision) REFERENCES practice_guardian_substitutions (organization_id,case_id,client_id,record_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,client_id,order_id,order_revision,case_id) REFERENCES court_order_revisions (organization_id,client_id,order_id,revision,case_id),
 FOREIGN KEY (organization_id,substitute_membership_id) REFERENCES memberships (organization_id,membership_id)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_guardian_substitutions_bi BEFORE INSERT ON practice_guardian_substitutions FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'guardianship.verify') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_practice_guardian_substitutions_bu BEFORE UPDATE ON practice_guardian_substitutions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_guardian_substitutions_bd BEFORE DELETE ON practice_guardian_substitutions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE practice_report_periods (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 period_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 report_kind VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 period_from DATE NOT NULL,
 period_until DATE NOT NULL,
 due_at DATE NULL,
 period_status ENUM('open','draft','submitted','closed') NOT NULL,
 CHECK (period_until>=period_from),
 CHECK (due_at IS NULL OR due_at>=period_from),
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
 PRIMARY KEY (organization_id,case_id,client_id,period_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,case_id,client_id,period_id,predecessor_revision) REFERENCES practice_report_periods (organization_id,case_id,client_id,period_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_report_periods_bi BEFORE INSERT ON practice_report_periods FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'workflow.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_practice_report_periods_bu BEFORE UPDATE ON practice_report_periods FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_report_periods_bd BEFORE DELETE ON practice_report_periods FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE practice_medication_versions (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 record_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 medication_label VARCHAR(240) NOT NULL,
 dose_description VARCHAR(240) NULL,
 schedule_description VARCHAR(240) NULL,
 evidence_kind ENUM('self_reported','documented','unknown') NOT NULL,
 prescriber_record_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NULL,
 prescriber_revision BIGINT UNSIGNED NULL,
 medication_status ENUM('current','stopped','unknown') NOT NULL,
 CHECK ((prescriber_record_id IS NULL AND prescriber_revision IS NULL) OR (prescriber_record_id IS NOT NULL AND prescriber_revision IS NOT NULL)),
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
 FOREIGN KEY (organization_id,case_id,client_id,record_id,predecessor_revision) REFERENCES practice_medication_versions (organization_id,case_id,client_id,record_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,case_id,client_id,prescriber_record_id,prescriber_revision) REFERENCES client_network_versions (organization_id,case_id,client_id,record_id,revision)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_medication_versions_bi BEFORE INSERT ON practice_medication_versions FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'health.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_practice_medication_versions_bu BEFORE UPDATE ON practice_medication_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_medication_versions_bd BEFORE DELETE ON practice_medication_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE practice_aid_versions (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 record_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 aid_label VARCHAR(240) NOT NULL,
 aid_status ENUM('requested','approved','provided','returned','unknown') NOT NULL,
 review_due DATE NULL,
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
 FOREIGN KEY (organization_id,case_id,client_id,record_id,predecessor_revision) REFERENCES practice_aid_versions (organization_id,case_id,client_id,record_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_aid_versions_bi BEFORE INSERT ON practice_aid_versions FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'health.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_practice_aid_versions_bu BEFORE UPDATE ON practice_aid_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_aid_versions_bd BEFORE DELETE ON practice_aid_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE practice_visit_policies (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 policy_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 interval_days SMALLINT UNSIGNED NOT NULL,
 enabled_flag BOOLEAN NOT NULL DEFAULT TRUE,
 CHECK (interval_days>0),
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
 PRIMARY KEY (organization_id,case_id,client_id,policy_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,case_id,client_id,policy_id,predecessor_revision) REFERENCES practice_visit_policies (organization_id,case_id,client_id,policy_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_visit_policies_bi BEFORE INSERT ON practice_visit_policies FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'workflow.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_practice_visit_policies_bu BEFORE UPDATE ON practice_visit_policies FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_visit_policies_bd BEFORE DELETE ON practice_visit_policies FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE practice_visit_events (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 visit_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 visit_status ENUM('planned','completed','cancelled','missed') NOT NULL,
 starts_at DATETIME(6) NOT NULL,
 ends_at DATETIME(6) NULL,
 work_record_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NULL,
 work_revision BIGINT UNSIGNED NULL,
 CHECK (ends_at IS NULL OR ends_at>=starts_at),
 CHECK (visit_status<>'completed' OR ends_at IS NOT NULL),
 CHECK ((work_record_id IS NULL AND work_revision IS NULL) OR (work_record_id IS NOT NULL AND work_revision IS NOT NULL)),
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
 PRIMARY KEY (organization_id,case_id,client_id,visit_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,case_id,client_id,visit_id,predecessor_revision) REFERENCES practice_visit_events (organization_id,case_id,client_id,visit_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,case_id,client_id,work_record_id,work_revision) REFERENCES case_work_item_versions (organization_id,case_id,client_id,record_id,revision)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_visit_events_bi BEFORE INSERT ON practice_visit_events FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'workflow.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_practice_visit_events_bu BEFORE UPDATE ON practice_visit_events FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_visit_events_bd BEFORE DELETE ON practice_visit_events FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE SQL SECURITY INVOKER VIEW practice_calendar_latest AS SELECT w.* FROM case_work_item_versions w WHERE w.item_kind='appointment' AND NOT EXISTS(SELECT 1 FROM case_work_item_versions n WHERE n.organization_id=w.organization_id AND n.case_id=w.case_id AND n.client_id=w.client_id AND n.record_id=w.record_id AND n.revision>w.revision);

CREATE SQL SECURITY INVOKER VIEW practice_timeline_latest AS SELECT a.organization_id,a.case_id,a.client_id,'benefit' AS item_kind,a.record_id AS item_id,a.revision,a.valid_from AS period_from,a.valid_until AS period_until FROM client_benefit_versions a WHERE NOT EXISTS(SELECT 1 FROM client_benefit_versions n WHERE n.organization_id=a.organization_id AND n.case_id=a.case_id AND n.client_id=a.client_id AND n.record_id=a.record_id AND n.revision>a.revision)
UNION ALL
SELECT a.organization_id,a.case_id,a.client_id,'contract' AS item_kind,a.record_id AS item_id,a.revision,a.valid_from AS period_from,a.valid_until AS period_until FROM client_contract_versions a WHERE NOT EXISTS(SELECT 1 FROM client_contract_versions n WHERE n.organization_id=a.organization_id AND n.case_id=a.case_id AND n.client_id=a.client_id AND n.record_id=a.record_id AND n.revision>a.revision)
UNION ALL
SELECT a.organization_id,a.case_id,a.client_id,'report' AS item_kind,a.period_id AS item_id,a.revision,a.period_from AS period_from,a.period_until AS period_until FROM practice_report_periods a WHERE NOT EXISTS(SELECT 1 FROM practice_report_periods n WHERE n.organization_id=a.organization_id AND n.case_id=a.case_id AND n.client_id=a.client_id AND n.period_id=a.period_id AND n.revision>a.revision)
UNION ALL
SELECT a.organization_id,a.case_id,a.client_id,'initiative' AS item_kind,a.initiative_id AS item_id,a.revision,a.valid_from AS period_from,a.valid_until AS period_until FROM initiative_revisions a WHERE NOT EXISTS(SELECT 1 FROM initiative_revisions n WHERE n.organization_id=a.organization_id AND n.case_id=a.case_id AND n.client_id=a.client_id AND n.initiative_id=a.initiative_id AND n.revision>a.revision);
