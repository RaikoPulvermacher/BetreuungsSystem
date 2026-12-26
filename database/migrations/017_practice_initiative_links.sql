-- BetreuungsSystem | MySQL 8.4 / InnoDB | Typed initiative links and effective-dated role assignments
-- Additive migration; no real data, DROP or UPDATE of existing tables.
-- Trusted backend must bind recorded_by to authenticated actor; no direct end-user SQL access.
SET NAMES utf8mb4;
SET time_zone='+00:00';

CREATE TABLE initiative_party_assignments (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 initiative_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 assignment_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 party_role ENUM('funding','provider','contact','other') NOT NULL,
 case_authority_assignment_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 assignment_state ENUM('confirmed','ended','corrected','withdrawn') NOT NULL DEFAULT 'confirmed',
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
 PRIMARY KEY (organization_id,case_id,client_id,initiative_id,assignment_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,case_id,client_id,initiative_id,assignment_id,predecessor_revision) REFERENCES initiative_party_assignments (organization_id,case_id,client_id,initiative_id,assignment_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,case_id,client_id,initiative_id) REFERENCES initiatives (organization_id,case_id,client_id,initiative_id),
 FOREIGN KEY (organization_id,case_id,case_authority_assignment_id) REFERENCES case_authorities (organization_id,case_id,assignment_id)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_initiative_party_assignments_bi BEFORE INSERT ON initiative_party_assignments FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'initiative.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_initiative_party_assignments_bu BEFORE UPDATE ON initiative_party_assignments FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_initiative_party_assignments_bd BEFORE DELETE ON initiative_party_assignments FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE initiative_application_links (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 initiative_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 link_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 application_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 application_revision BIGINT UNSIGNED NULL,
 relation_state ENUM('linked','withdrawn') NOT NULL,
 valid_from DATE NOT NULL,
 valid_until DATE NULL,
 CHECK (valid_until IS NULL OR valid_until>=valid_from),
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 revision BIGINT UNSIGNED NOT NULL,
 predecessor_revision BIGINT UNSIGNED NULL,
 PRIMARY KEY (organization_id,case_id,client_id,initiative_id,link_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,case_id,client_id,initiative_id,link_id,predecessor_revision) REFERENCES initiative_application_links (organization_id,case_id,client_id,initiative_id,link_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,case_id,client_id,initiative_id) REFERENCES initiatives (organization_id,case_id,client_id,initiative_id),
 FOREIGN KEY (organization_id,case_id,application_id) REFERENCES applications (organization_id,case_id,application_id),
 FOREIGN KEY (organization_id,case_id,application_id,application_revision) REFERENCES application_versions (organization_id,case_id,application_id,revision)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_initiative_application_links_bi BEFORE INSERT ON initiative_application_links FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'initiative.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_initiative_application_links_bu BEFORE UPDATE ON initiative_application_links FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_initiative_application_links_bd BEFORE DELETE ON initiative_application_links FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE initiative_document_links (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 initiative_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 link_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 document_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 relation_state ENUM('linked','withdrawn') NOT NULL,
 relation_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 valid_from DATE NOT NULL,
 valid_until DATE NULL,
 CHECK (valid_until IS NULL OR valid_until>=valid_from),
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 revision BIGINT UNSIGNED NOT NULL,
 predecessor_revision BIGINT UNSIGNED NULL,
 PRIMARY KEY (organization_id,case_id,client_id,initiative_id,link_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,case_id,client_id,initiative_id,link_id,predecessor_revision) REFERENCES initiative_document_links (organization_id,case_id,client_id,initiative_id,link_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,case_id,client_id,initiative_id) REFERENCES initiatives (organization_id,case_id,client_id,initiative_id),
 FOREIGN KEY (organization_id,case_id,document_id) REFERENCES documents (organization_id,case_id,document_id)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_initiative_document_links_bi BEFORE INSERT ON initiative_document_links FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'initiative.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_initiative_document_links_bu BEFORE UPDATE ON initiative_document_links FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_initiative_document_links_bd BEFORE DELETE ON initiative_document_links FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE initiative_work_item_links (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 initiative_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 link_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 target_record_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 target_revision BIGINT UNSIGNED NOT NULL,
 relation_state ENUM('linked','withdrawn') NOT NULL,
 relation_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 valid_from DATE NOT NULL,
 valid_until DATE NULL,
 CHECK (valid_until IS NULL OR valid_until>=valid_from),
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 revision BIGINT UNSIGNED NOT NULL,
 predecessor_revision BIGINT UNSIGNED NULL,
 PRIMARY KEY (organization_id,case_id,client_id,initiative_id,link_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,case_id,client_id,initiative_id,link_id,predecessor_revision) REFERENCES initiative_work_item_links (organization_id,case_id,client_id,initiative_id,link_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,case_id,client_id,initiative_id) REFERENCES initiatives (organization_id,case_id,client_id,initiative_id),
 FOREIGN KEY (organization_id,case_id,client_id,target_record_id,target_revision) REFERENCES case_work_item_versions (organization_id,case_id,client_id,record_id,revision)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_initiative_work_item_links_bi BEFORE INSERT ON initiative_work_item_links FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'initiative.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'workflow.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_initiative_work_item_links_bu BEFORE UPDATE ON initiative_work_item_links FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_initiative_work_item_links_bd BEFORE DELETE ON initiative_work_item_links FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE initiative_correspondence_links (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 initiative_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 link_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 target_record_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 target_revision BIGINT UNSIGNED NOT NULL,
 relation_state ENUM('linked','withdrawn') NOT NULL,
 relation_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 valid_from DATE NOT NULL,
 valid_until DATE NULL,
 CHECK (valid_until IS NULL OR valid_until>=valid_from),
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 revision BIGINT UNSIGNED NOT NULL,
 predecessor_revision BIGINT UNSIGNED NULL,
 PRIMARY KEY (organization_id,case_id,client_id,initiative_id,link_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,case_id,client_id,initiative_id,link_id,predecessor_revision) REFERENCES initiative_correspondence_links (organization_id,case_id,client_id,initiative_id,link_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,case_id,client_id,initiative_id) REFERENCES initiatives (organization_id,case_id,client_id,initiative_id),
 FOREIGN KEY (organization_id,case_id,client_id,target_record_id,target_revision) REFERENCES case_correspondence_versions (organization_id,case_id,client_id,record_id,revision)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_initiative_correspondence_links_bi BEFORE INSERT ON initiative_correspondence_links FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'initiative.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'correspondence.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_initiative_correspondence_links_bu BEFORE UPDATE ON initiative_correspondence_links FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_initiative_correspondence_links_bd BEFORE DELETE ON initiative_correspondence_links FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE initiative_benefit_links (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 initiative_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 link_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 target_record_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 target_revision BIGINT UNSIGNED NOT NULL,
 relation_state ENUM('linked','withdrawn') NOT NULL,
 relation_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 valid_from DATE NOT NULL,
 valid_until DATE NULL,
 CHECK (valid_until IS NULL OR valid_until>=valid_from),
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 revision BIGINT UNSIGNED NOT NULL,
 predecessor_revision BIGINT UNSIGNED NULL,
 PRIMARY KEY (organization_id,case_id,client_id,initiative_id,link_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,case_id,client_id,initiative_id,link_id,predecessor_revision) REFERENCES initiative_benefit_links (organization_id,case_id,client_id,initiative_id,link_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,case_id,client_id,initiative_id) REFERENCES initiatives (organization_id,case_id,client_id,initiative_id),
 FOREIGN KEY (organization_id,case_id,client_id,target_record_id,target_revision) REFERENCES client_benefit_versions (organization_id,case_id,client_id,record_id,revision)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_initiative_benefit_links_bi BEFORE INSERT ON initiative_benefit_links FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'initiative.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'benefits.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_initiative_benefit_links_bu BEFORE UPDATE ON initiative_benefit_links FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_initiative_benefit_links_bd BEFORE DELETE ON initiative_benefit_links FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE initiative_contract_links (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 initiative_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 link_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 target_record_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 target_revision BIGINT UNSIGNED NOT NULL,
 relation_state ENUM('linked','withdrawn') NOT NULL,
 relation_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 valid_from DATE NOT NULL,
 valid_until DATE NULL,
 CHECK (valid_until IS NULL OR valid_until>=valid_from),
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 revision BIGINT UNSIGNED NOT NULL,
 predecessor_revision BIGINT UNSIGNED NULL,
 PRIMARY KEY (organization_id,case_id,client_id,initiative_id,link_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,case_id,client_id,initiative_id,link_id,predecessor_revision) REFERENCES initiative_contract_links (organization_id,case_id,client_id,initiative_id,link_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,case_id,client_id,initiative_id) REFERENCES initiatives (organization_id,case_id,client_id,initiative_id),
 FOREIGN KEY (organization_id,case_id,client_id,target_record_id,target_revision) REFERENCES client_contract_versions (organization_id,case_id,client_id,record_id,revision)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_initiative_contract_links_bi BEFORE INSERT ON initiative_contract_links FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'initiative.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'contracts.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_initiative_contract_links_bu BEFORE UPDATE ON initiative_contract_links FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_initiative_contract_links_bd BEFORE DELETE ON initiative_contract_links FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE initiative_position_links (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 initiative_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 link_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 target_record_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 target_revision BIGINT UNSIGNED NOT NULL,
 relation_state ENUM('linked','withdrawn') NOT NULL,
 relation_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 valid_from DATE NOT NULL,
 valid_until DATE NULL,
 CHECK (valid_until IS NULL OR valid_until>=valid_from),
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 revision BIGINT UNSIGNED NOT NULL,
 predecessor_revision BIGINT UNSIGNED NULL,
 PRIMARY KEY (organization_id,case_id,client_id,initiative_id,link_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,case_id,client_id,initiative_id,link_id,predecessor_revision) REFERENCES initiative_position_links (organization_id,case_id,client_id,initiative_id,link_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,case_id,client_id,initiative_id) REFERENCES initiatives (organization_id,case_id,client_id,initiative_id),
 FOREIGN KEY (organization_id,case_id,client_id,target_record_id,target_revision) REFERENCES client_financial_position_versions (organization_id,case_id,client_id,record_id,revision)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_initiative_position_links_bi BEFORE INSERT ON initiative_position_links FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'initiative.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'finance.ledger.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_initiative_position_links_bu BEFORE UPDATE ON initiative_position_links FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_initiative_position_links_bd BEFORE DELETE ON initiative_position_links FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE initiative_dependencies (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 initiative_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 link_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 depends_on_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 dependency_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 relation_state ENUM('linked','withdrawn') NOT NULL,
 CHECK (initiative_id<>depends_on_id),
 valid_from DATE NOT NULL,
 valid_until DATE NULL,
 CHECK (valid_until IS NULL OR valid_until>=valid_from),
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 revision BIGINT UNSIGNED NOT NULL,
 predecessor_revision BIGINT UNSIGNED NULL,
 PRIMARY KEY (organization_id,case_id,client_id,initiative_id,link_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,case_id,client_id,initiative_id,link_id,predecessor_revision) REFERENCES initiative_dependencies (organization_id,case_id,client_id,initiative_id,link_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,case_id,client_id,initiative_id) REFERENCES initiatives (organization_id,case_id,client_id,initiative_id),
 FOREIGN KEY (organization_id,case_id,client_id,depends_on_id) REFERENCES initiatives (organization_id,case_id,client_id,initiative_id)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_initiative_dependencies_bi BEFORE INSERT ON initiative_dependencies FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'initiative.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_initiative_dependencies_bu BEFORE UPDATE ON initiative_dependencies FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_initiative_dependencies_bd BEFORE DELETE ON initiative_dependencies FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;
