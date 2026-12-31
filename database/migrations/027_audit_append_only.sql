-- REV-20261231-003: additive audit protection; no historical migration changed.
-- Audit records remain append-only for ordinary DML. Privileged retention,
-- TRUNCATE/DDL protection and production grants require a separate design.
SET NAMES utf8mb4;
SET time_zone='+00:00';
CALL db_assert_integrity(TRUE);

DELIMITER //
CREATE TRIGGER audit_log_no_update BEFORE UPDATE ON audit_log FOR EACH ROW
 FOLLOWS bs_guard_t016_bu
BEGIN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T016-V000-E012: audit log is append-only';
END//
CREATE TRIGGER audit_log_no_delete BEFORE DELETE ON audit_log FOR EACH ROW
 FOLLOWS bs_guard_t016_bd
BEGIN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T016-V000-E012: audit log is append-only';
END//
DELIMITER ;

-- Only register the two new objects; do not rebaseline existing definitions.
INSERT INTO db_integrity_objects
 SELECT object_kind,object_scope,object_name,definition_hash
 FROM db_integrity_live_objects
 WHERE object_kind='TRIGGER' AND object_scope='audit_log'
 AND object_name IN ('audit_log_no_update','audit_log_no_delete');
CALL db_assert_integrity(TRUE);
