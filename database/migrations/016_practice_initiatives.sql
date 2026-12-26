-- BetreuungsSystem | MySQL 8.4 / InnoDB | Practice foundation and configurable initiatives
-- Additive migration; no real data, DROP or UPDATE of existing tables.
-- Trusted backend must bind recorded_by to authenticated actor; no direct end-user SQL access.
SET NAMES utf8mb4;
SET time_zone='+00:00';

CREATE TABLE practice_office_permissions (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 grant_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 membership_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 permission_code VARCHAR(40) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 valid_from DATETIME(6) NOT NULL,
 valid_until DATETIME(6) NULL,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 PRIMARY KEY (organization_id,grant_id),
 CHECK (valid_until IS NULL OR valid_until>valid_from),
 FOREIGN KEY (organization_id) REFERENCES organizations (organization_id),
 FOREIGN KEY (organization_id,membership_id) REFERENCES memberships (organization_id,membership_id)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_office_permissions_bu BEFORE UPDATE ON practice_office_permissions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_office_permissions_bd BEFORE DELETE ON practice_office_permissions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE practice_office_permission_revocations (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 grant_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 PRIMARY KEY (organization_id,grant_id),
 FOREIGN KEY (organization_id,grant_id) REFERENCES practice_office_permissions (organization_id,grant_id)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_office_permission_revocations_bu BEFORE UPDATE ON practice_office_permission_revocations FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_office_permission_revocations_bd BEFORE DELETE ON practice_office_permission_revocations FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

DELIMITER //
CREATE FUNCTION practice_has_office_permission(p_org CHAR(36),p_actor CHAR(36),p_perm VARCHAR(40)) RETURNS BOOLEAN READS SQL DATA SQL SECURITY DEFINER
BEGIN
 RETURN EXISTS(SELECT 1 FROM practice_office_permissions p JOIN memberships m ON m.organization_id=p.organization_id AND m.membership_id=p.membership_id JOIN users u ON u.user_id=m.user_id LEFT JOIN practice_office_permission_revocations r ON r.organization_id=p.organization_id AND r.grant_id=p.grant_id WHERE p.organization_id=p_org AND p.membership_id=p_actor AND p.permission_code=p_perm AND p.valid_from<=UTC_TIMESTAMP(6) AND (p.valid_until IS NULL OR p.valid_until>UTC_TIMESTAMP(6)) AND r.grant_id IS NULL AND u.is_active=1);
END//
DELIMITER ;

CREATE TABLE initiative_types (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 type_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 type_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 PRIMARY KEY (organization_id,type_id),
 UNIQUE (organization_id,type_code),
 FOREIGN KEY (organization_id) REFERENCES organizations (organization_id)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_initiative_types_bi BEFORE INSERT ON initiative_types FOR EACH ROW
BEGIN
 IF NOT practice_has_office_permission(NEW.organization_id,NEW.recorded_by,'initiative.configure') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_OFFICE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_initiative_types_bu BEFORE UPDATE ON initiative_types FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_initiative_types_bd BEFORE DELETE ON initiative_types FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE initiative_type_versions (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 type_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 label_de VARCHAR(240) NOT NULL,
 label_en VARCHAR(240) NOT NULL,
 active BOOLEAN NOT NULL DEFAULT TRUE,
 valid_from DATE NOT NULL,
 valid_until DATE NULL,
 CHECK (valid_until IS NULL OR valid_until>=valid_from),
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 revision BIGINT UNSIGNED NOT NULL,
 predecessor_revision BIGINT UNSIGNED NULL,
 PRIMARY KEY (organization_id,type_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,type_id,predecessor_revision) REFERENCES initiative_type_versions (organization_id,type_id,revision),
 FOREIGN KEY (organization_id) REFERENCES organizations (organization_id),
 FOREIGN KEY (organization_id,type_id) REFERENCES initiative_types (organization_id,type_id)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_initiative_type_versions_bi BEFORE INSERT ON initiative_type_versions FOR EACH ROW
BEGIN
 IF NOT practice_has_office_permission(NEW.organization_id,NEW.recorded_by,'initiative.configure') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_OFFICE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_initiative_type_versions_bu BEFORE UPDATE ON initiative_type_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_initiative_type_versions_bd BEFORE DELETE ON initiative_type_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE initiative_field_definitions (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 type_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 field_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 type_revision BIGINT UNSIGNED NOT NULL,
 field_key VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 field_type ENUM('text','integer','date','boolean','choice') NOT NULL,
 label_de VARCHAR(240) NOT NULL,
 label_en VARCHAR(240) NOT NULL,
 required_flag BOOLEAN NOT NULL DEFAULT FALSE,
 sensitive_flag BOOLEAN NOT NULL DEFAULT TRUE,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 PRIMARY KEY (organization_id,type_id,type_revision,field_id),
 UNIQUE (organization_id,type_id,type_revision,field_key),
 FOREIGN KEY (organization_id,type_id,type_revision) REFERENCES initiative_type_versions (organization_id,type_id,revision)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_initiative_field_definitions_bi BEFORE INSERT ON initiative_field_definitions FOR EACH ROW
BEGIN
 IF NOT practice_has_office_permission(NEW.organization_id,NEW.recorded_by,'initiative.configure') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_OFFICE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_initiative_field_definitions_bu BEFORE UPDATE ON initiative_field_definitions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_initiative_field_definitions_bd BEFORE DELETE ON initiative_field_definitions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE initiatives (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 initiative_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 type_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 type_revision BIGINT UNSIGNED NOT NULL,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 PRIMARY KEY (organization_id,case_id,client_id,initiative_id),
 UNIQUE (organization_id,case_id,client_id,initiative_id,type_id,type_revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,type_id,type_revision) REFERENCES initiative_type_versions (organization_id,type_id,revision)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_initiatives_bi BEFORE INSERT ON initiatives FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'initiative.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_initiatives_bu BEFORE UPDATE ON initiatives FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_initiatives_bd BEFORE DELETE ON initiatives FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE initiative_revisions (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 initiative_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 title VARCHAR(240) NOT NULL,
 initiative_status ENUM('open','waiting','active','closed','cancelled') NOT NULL,
 summary TEXT NULL,
 CHECK (CHAR_LENGTH(TRIM(title))>0),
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
 PRIMARY KEY (organization_id,case_id,client_id,initiative_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,case_id,client_id,initiative_id,predecessor_revision) REFERENCES initiative_revisions (organization_id,case_id,client_id,initiative_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,case_id,client_id,initiative_id) REFERENCES initiatives (organization_id,case_id,client_id,initiative_id)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_initiative_revisions_bi BEFORE INSERT ON initiative_revisions FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'initiative.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_initiative_revisions_bu BEFORE UPDATE ON initiative_revisions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_initiative_revisions_bd BEFORE DELETE ON initiative_revisions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE initiative_field_values (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 initiative_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 type_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 field_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 type_revision BIGINT UNSIGNED NOT NULL,
 initiative_revision BIGINT UNSIGNED NOT NULL,
 value_json JSON NOT NULL,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 PRIMARY KEY (organization_id,case_id,client_id,initiative_id,initiative_revision,field_id),
 FOREIGN KEY (organization_id,case_id,client_id,initiative_id,type_id,type_revision) REFERENCES initiatives (organization_id,case_id,client_id,initiative_id,type_id,type_revision),
 FOREIGN KEY (organization_id,case_id,client_id,initiative_id,initiative_revision) REFERENCES initiative_revisions (organization_id,case_id,client_id,initiative_id,revision),
 FOREIGN KEY (organization_id,type_id,type_revision,field_id) REFERENCES initiative_field_definitions (organization_id,type_id,type_revision,field_id)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_initiative_field_values_bi BEFORE INSERT ON initiative_field_values FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'initiative.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
 IF NOT EXISTS(SELECT 1 FROM initiative_field_definitions d WHERE d.organization_id=NEW.organization_id AND d.type_id=NEW.type_id AND d.type_revision=NEW.type_revision AND d.field_id=NEW.field_id AND ((d.field_type IN ('text','choice','date') AND JSON_TYPE(NEW.value_json)='STRING') OR (d.field_type='integer' AND JSON_TYPE(NEW.value_json)='INTEGER') OR (d.field_type='boolean' AND JSON_TYPE(NEW.value_json)='BOOLEAN'))) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_FIELD_TYPE'; END IF;
END//

CREATE TRIGGER bp_initiative_field_values_bu BEFORE UPDATE ON initiative_field_values FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_initiative_field_values_bd BEFORE DELETE ON initiative_field_values FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE SQL SECURITY INVOKER VIEW initiative_latest AS SELECT r.* FROM initiative_revisions r WHERE NOT EXISTS(SELECT 1 FROM initiative_revisions n WHERE n.organization_id=r.organization_id AND n.case_id=r.case_id AND n.client_id=r.client_id AND n.initiative_id=r.initiative_id AND n.revision>r.revision);
