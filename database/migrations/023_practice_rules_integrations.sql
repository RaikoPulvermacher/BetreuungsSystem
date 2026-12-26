-- BetreuungsSystem | MySQL 8.4 / InnoDB | Rule package staging, assistance sessions, integrations and controlled exchange
-- Additive migration; no real data, DROP or UPDATE of existing tables.
-- Trusted backend must bind recorded_by to authenticated actor; no direct end-user SQL access.
SET NAMES utf8mb4;
SET time_zone='+00:00';

CREATE TABLE practice_rule_packages (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 package_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 schema_version VARCHAR(20) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 package_code VARCHAR(100) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 source_reference VARCHAR(1000) NOT NULL,
 package_hash BINARY(32) NOT NULL,
 region_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NULL,
 protected_storage_ref VARCHAR(250) NOT NULL,
 valid_from DATE NOT NULL,
 valid_until DATE NULL,
 CHECK (valid_until IS NULL OR valid_until>=valid_from),
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 revision BIGINT UNSIGNED NOT NULL,
 predecessor_revision BIGINT UNSIGNED NULL,
 PRIMARY KEY (organization_id,package_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,package_id,predecessor_revision) REFERENCES practice_rule_packages (organization_id,package_id,revision),
 FOREIGN KEY (organization_id) REFERENCES organizations (organization_id),
 FOREIGN KEY (region_id) REFERENCES regions (region_id)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_rule_packages_bi BEFORE INSERT ON practice_rule_packages FOR EACH ROW
BEGIN
 IF NOT practice_has_office_permission(NEW.organization_id,NEW.recorded_by,'rules.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_OFFICE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_practice_rule_packages_bu BEFORE UPDATE ON practice_rule_packages FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_rule_packages_bd BEFORE DELETE ON practice_rule_packages FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE practice_rule_package_reviews (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 package_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 package_revision BIGINT UNSIGNED NOT NULL,
 review_state ENUM('approved','rejected','revoked') NOT NULL,
 reason VARCHAR(500) NOT NULL,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 revision BIGINT UNSIGNED NOT NULL,
 predecessor_revision BIGINT UNSIGNED NULL,
 PRIMARY KEY (organization_id,package_id,package_revision,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,package_id,package_revision,predecessor_revision) REFERENCES practice_rule_package_reviews (organization_id,package_id,package_revision,revision),
 FOREIGN KEY (organization_id,package_id,package_revision) REFERENCES practice_rule_packages (organization_id,package_id,revision)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_rule_package_reviews_bi BEFORE INSERT ON practice_rule_package_reviews FOR EACH ROW
BEGIN
 IF NOT practice_has_office_permission(NEW.organization_id,NEW.recorded_by,'rules.approve') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_OFFICE_FORBIDDEN'; END IF;
 IF NEW.revision=1 AND NEW.review_state='revoked' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_RULE_INITIAL_REVIEW'; END IF;
END//

CREATE TRIGGER bp_practice_rule_package_reviews_bu BEFORE UPDATE ON practice_rule_package_reviews FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_rule_package_reviews_bd BEFORE DELETE ON practice_rule_package_reviews FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE practice_rule_items (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 package_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 package_revision BIGINT UNSIGNED NOT NULL,
 rule_key VARCHAR(100) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 rule_kind ENUM('workflow','evidence','question','life_situation','legal_information','ai_hint') NOT NULL,
 form_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NULL,
 data_key VARCHAR(100) CHARACTER SET ascii COLLATE ascii_bin NULL,
 type_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NULL,
 type_revision BIGINT UNSIGNED NULL,
 declarative_rule JSON NOT NULL,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 PRIMARY KEY (organization_id,package_id,package_revision,rule_key),
 CHECK (JSON_TYPE(declarative_rule)='OBJECT'),
 CHECK ((type_id IS NULL AND type_revision IS NULL) OR (type_id IS NOT NULL AND type_revision IS NOT NULL)),
 FOREIGN KEY (organization_id,package_id,package_revision) REFERENCES practice_rule_packages (organization_id,package_id,revision),
 FOREIGN KEY (form_code) REFERENCES form_families (form_code),
 FOREIGN KEY (data_key) REFERENCES form_data_fields (data_key),
 FOREIGN KEY (organization_id,type_id,type_revision) REFERENCES initiative_type_versions (organization_id,type_id,revision)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_rule_items_bi BEFORE INSERT ON practice_rule_items FOR EACH ROW
BEGIN
 IF NOT practice_has_office_permission(NEW.organization_id,NEW.recorded_by,'rules.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_OFFICE_FORBIDDEN'; END IF;
 IF EXISTS(SELECT 1 FROM practice_rule_package_reviews r WHERE r.organization_id=NEW.organization_id AND r.package_id=NEW.package_id AND r.package_revision=NEW.package_revision) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_RULE_PACKAGE_SEALED'; END IF;
END//

CREATE TRIGGER bp_practice_rule_items_bu BEFORE UPDATE ON practice_rule_items FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_rule_items_bd BEFORE DELETE ON practice_rule_items FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE SQL SECURITY INVOKER VIEW practice_approved_rules AS SELECT i.* FROM practice_rule_items i JOIN practice_rule_package_reviews r ON r.organization_id=i.organization_id AND r.package_id=i.package_id AND r.package_revision=i.package_revision JOIN practice_rule_packages p ON p.organization_id=i.organization_id AND p.package_id=i.package_id AND p.revision=i.package_revision WHERE r.review_state='approved' AND p.valid_from<=UTC_DATE() AND (p.valid_until IS NULL OR p.valid_until>=UTC_DATE()) AND NOT EXISTS(SELECT 1 FROM practice_rule_package_reviews n WHERE n.organization_id=r.organization_id AND n.package_id=r.package_id AND n.package_revision=r.package_revision AND n.revision>r.revision);

CREATE TABLE practice_assistance_sessions (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 session_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 entry_mode ENUM('needs','renewal') NOT NULL,
 initiative_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NULL,
 application_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NULL,
 form_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NULL,
 session_state ENUM('draft','review','confirmed','closed') NOT NULL,
 CHECK (entry_mode<>'renewal' OR (initiative_id IS NOT NULL AND form_code IS NOT NULL)),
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
 PRIMARY KEY (organization_id,case_id,client_id,session_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,case_id,client_id,session_id,predecessor_revision) REFERENCES practice_assistance_sessions (organization_id,case_id,client_id,session_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,case_id,client_id,initiative_id) REFERENCES initiatives (organization_id,case_id,client_id,initiative_id),
 FOREIGN KEY (organization_id,case_id,application_id) REFERENCES applications (organization_id,case_id,application_id),
 FOREIGN KEY (form_code) REFERENCES form_families (form_code)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_assistance_sessions_bi BEFORE INSERT ON practice_assistance_sessions FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'benefits.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_practice_assistance_sessions_bu BEFORE UPDATE ON practice_assistance_sessions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_assistance_sessions_bd BEFORE DELETE ON practice_assistance_sessions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE practice_assistance_answers (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 answer_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 session_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 session_revision BIGINT UNSIGNED NOT NULL,
 package_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 package_revision BIGINT UNSIGNED NOT NULL,
 rule_key VARCHAR(100) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 answer_state ENUM('unknown','answered','skipped','needs_review') NOT NULL,
 candidate_value JSON NULL,
 CHECK ((answer_state='answered' AND candidate_value IS NOT NULL) OR (answer_state<>'answered' AND candidate_value IS NULL)),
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
 PRIMARY KEY (organization_id,case_id,client_id,answer_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,case_id,client_id,answer_id,predecessor_revision) REFERENCES practice_assistance_answers (organization_id,case_id,client_id,answer_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,case_id,client_id,session_id,session_revision) REFERENCES practice_assistance_sessions (organization_id,case_id,client_id,session_id,revision),
 FOREIGN KEY (organization_id,package_id,package_revision,rule_key) REFERENCES practice_rule_items (organization_id,package_id,package_revision,rule_key)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_assistance_answers_bi BEFORE INSERT ON practice_assistance_answers FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'benefits.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
 IF NOT EXISTS(SELECT 1 FROM practice_approved_rules a WHERE a.organization_id=NEW.organization_id AND a.package_id=NEW.package_id AND a.package_revision=NEW.package_revision AND a.rule_key=NEW.rule_key AND a.rule_kind='question') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_RULE_NOT_APPROVED'; END IF;
END//

CREATE TRIGGER bp_practice_assistance_answers_bu BEFORE UPDATE ON practice_assistance_answers FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_assistance_answers_bd BEFORE DELETE ON practice_assistance_answers FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE practice_connector_versions (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 connector_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 connector_kind VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 provider_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 connector_state ENUM('configured','enabled','disabled','revoked') NOT NULL,
 secret_reference VARCHAR(150) NULL,
 configuration_json JSON NOT NULL,
 CHECK (JSON_TYPE(configuration_json)='OBJECT'),
 valid_from DATE NOT NULL,
 valid_until DATE NULL,
 CHECK (valid_until IS NULL OR valid_until>=valid_from),
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 revision BIGINT UNSIGNED NOT NULL,
 predecessor_revision BIGINT UNSIGNED NULL,
 PRIMARY KEY (organization_id,connector_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,connector_id,predecessor_revision) REFERENCES practice_connector_versions (organization_id,connector_id,revision),
 FOREIGN KEY (organization_id) REFERENCES organizations (organization_id)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_connector_versions_bi BEFORE INSERT ON practice_connector_versions FOR EACH ROW
BEGIN
 IF NOT practice_has_office_permission(NEW.organization_id,NEW.recorded_by,'connector.configure') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_OFFICE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_practice_connector_versions_bu BEFORE UPDATE ON practice_connector_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_connector_versions_bd BEFORE DELETE ON practice_connector_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE practice_calendar_sync_events (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 sync_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 connector_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 connector_revision BIGINT UNSIGNED NOT NULL,
 work_record_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 work_revision BIGINT UNSIGNED NOT NULL,
 external_event_ref VARCHAR(150) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 sync_state ENUM('pending','synced','conflict','failed','deleted') NOT NULL,
 external_version VARCHAR(100) CHARACTER SET ascii COLLATE ascii_bin NULL,
 sync_at DATETIME(6) NOT NULL,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 revision BIGINT UNSIGNED NOT NULL,
 predecessor_revision BIGINT UNSIGNED NULL,
 PRIMARY KEY (organization_id,case_id,client_id,sync_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,case_id,client_id,sync_id,predecessor_revision) REFERENCES practice_calendar_sync_events (organization_id,case_id,client_id,sync_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,connector_id,connector_revision) REFERENCES practice_connector_versions (organization_id,connector_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id,work_record_id,work_revision) REFERENCES case_work_item_versions (organization_id,case_id,client_id,record_id,revision)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_calendar_sync_events_bi BEFORE INSERT ON practice_calendar_sync_events FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'workflow.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
 IF NOT practice_has_office_permission(NEW.organization_id,NEW.recorded_by,'connector.use') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_OFFICE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_practice_calendar_sync_events_bu BEFORE UPDATE ON practice_calendar_sync_events FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_calendar_sync_events_bd BEFORE DELETE ON practice_calendar_sync_events FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE practice_route_plans (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 route_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 plan_date DATE NOT NULL,
 route_state ENUM('draft','reviewed','cancelled') NOT NULL,
 estimated_travel_minutes INT UNSIGNED NULL,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 revision BIGINT UNSIGNED NOT NULL,
 predecessor_revision BIGINT UNSIGNED NULL,
 PRIMARY KEY (organization_id,route_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,route_id,predecessor_revision) REFERENCES practice_route_plans (organization_id,route_id,revision),
 FOREIGN KEY (organization_id) REFERENCES organizations (organization_id)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_route_plans_bi BEFORE INSERT ON practice_route_plans FOR EACH ROW
BEGIN
 IF NOT practice_has_office_permission(NEW.organization_id,NEW.recorded_by,'route.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_OFFICE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_practice_route_plans_bu BEFORE UPDATE ON practice_route_plans FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_route_plans_bd BEFORE DELETE ON practice_route_plans FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE practice_route_stops (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 route_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 visit_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 route_revision BIGINT UNSIGNED NOT NULL,
 visit_revision BIGINT UNSIGNED NOT NULL,
 stop_no SMALLINT UNSIGNED NOT NULL,
 estimated_arrival DATETIME(6) NULL,
 estimated_travel_minutes INT UNSIGNED NULL,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 PRIMARY KEY (organization_id,route_id,route_revision,stop_no),
 CHECK (stop_no>0),
 FOREIGN KEY (organization_id,route_id,route_revision) REFERENCES practice_route_plans (organization_id,route_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id,visit_id,visit_revision) REFERENCES practice_visit_events (organization_id,case_id,client_id,visit_id,revision)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_route_stops_bi BEFORE INSERT ON practice_route_stops FOR EACH ROW
BEGIN
 IF NOT practice_has_office_permission(NEW.organization_id,NEW.recorded_by,'route.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_OFFICE_FORBIDDEN'; END IF;
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'workflow.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_practice_route_stops_bu BEFORE UPDATE ON practice_route_stops FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_route_stops_bd BEFORE DELETE ON practice_route_stops FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE practice_exchange_jobs (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 job_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 exchange_kind ENUM('import','export','archive','restore') NOT NULL,
 job_state ENUM('candidate','reviewed','completed','rejected','failed') NOT NULL,
 manifest_hash BINARY(32) NULL,
 protected_manifest_ref VARCHAR(250) NULL,
 purpose VARCHAR(500) NOT NULL,
 CHECK (job_state NOT IN ('reviewed','completed') OR (manifest_hash IS NOT NULL AND protected_manifest_ref IS NOT NULL)),
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 revision BIGINT UNSIGNED NOT NULL,
 predecessor_revision BIGINT UNSIGNED NULL,
 PRIMARY KEY (organization_id,case_id,client_id,job_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,case_id,client_id,job_id,predecessor_revision) REFERENCES practice_exchange_jobs (organization_id,case_id,client_id,job_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_exchange_jobs_bi BEFORE INSERT ON practice_exchange_jobs FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'exchange.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
 IF NEW.job_state IN ('reviewed','completed') AND NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'exchange.approve') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_EXCHANGE_REVIEW_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_practice_exchange_jobs_bu BEFORE UPDATE ON practice_exchange_jobs FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_exchange_jobs_bd BEFORE DELETE ON practice_exchange_jobs FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE practice_exchange_documents (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 job_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 document_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 job_revision BIGINT UNSIGNED NOT NULL,
 content_hash BINARY(32) NOT NULL,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 PRIMARY KEY (organization_id,case_id,client_id,job_id,job_revision,document_id),
 FOREIGN KEY (organization_id,case_id,client_id,job_id,job_revision) REFERENCES practice_exchange_jobs (organization_id,case_id,client_id,job_id,revision),
 FOREIGN KEY (organization_id,case_id,document_id) REFERENCES documents (organization_id,case_id,document_id)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_exchange_documents_bi BEFORE INSERT ON practice_exchange_documents FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'exchange.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_practice_exchange_documents_bu BEFORE UPDATE ON practice_exchange_documents FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_exchange_documents_bd BEFORE DELETE ON practice_exchange_documents FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;
