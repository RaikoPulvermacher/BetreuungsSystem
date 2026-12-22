-- 002 · Bestätigte Historie / Confirmed history
-- Diese Prozedur besitzt ihre eigene Transaktion; nicht in einer offenen Transaktion aufrufen.
-- This procedure owns its transaction; do not call within an open transaction.
-- Der spätere API-Dienst prüft Authentifizierung und Eingabeformat und erhält nur gezielte Rechte.
-- The future API service verifies authentication/input format and receives limited privileges.
DELIMITER //
CREATE PROCEDURE append_confirmed_change(
 IN p_org CHAR(36), IN p_case CHAR(36), IN p_app CHAR(36), IN p_id CHAR(36),
 IN p_prev CHAR(36), IN p_reference CHAR(36), IN p_date DATE,
 IN p_actor CHAR(36), IN p_expected_hash BINARY(32), IN p_snapshot JSON
)
SQL SECURITY DEFINER
main: BEGIN
 DECLARE v_app CHAR(36) DEFAULT NULL;
 DECLARE v_prev_date DATE DEFAULT NULL;
 DECLARE v_prev_hash BINARY(32) DEFAULT NULL;
 DECLARE v_hash BINARY(32);
 DECLARE v_revision BIGINT UNSIGNED;
 DECLARE v_existing INT DEFAULT 0;
 DECLARE v_permission INT DEFAULT 0;
 DECLARE v_reference INT DEFAULT 0;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;

 START TRANSACTION;
 -- Ein Transaktionsschloss je Antrag / serialize writers per application.
 SELECT application_id INTO v_app FROM applications
 WHERE organization_id=p_org AND case_id=p_case AND application_id=p_app FOR UPDATE;
 IF v_app IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='UNKNOWN_APPLICATION'; END IF;

 SELECT COUNT(*) INTO v_permission FROM case_permissions cp
 JOIN memberships m ON m.organization_id=cp.organization_id AND m.membership_id=cp.membership_id
 JOIN users u ON u.user_id=m.user_id
 WHERE cp.organization_id=p_org AND cp.case_id=p_case AND cp.membership_id=p_actor
 AND cp.permission_code='application.write' AND cp.revoked_at IS NULL
 AND cp.valid_from<=UTC_TIMESTAMP(6)
 AND (cp.valid_until IS NULL OR cp.valid_until>UTC_TIMESTAMP(6)) AND u.is_active=TRUE;
 IF v_permission=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='FORBIDDEN'; END IF;
 SELECT COUNT(*) INTO v_reference FROM case_references
 WHERE organization_id=p_org AND case_id=p_case AND reference_id=p_reference
 AND valid_from<=p_date AND (valid_until IS NULL OR valid_until>=p_date);
 IF v_reference=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='REFERENCE_CONFLICT'; END IF;
 IF p_snapshot IS NULL OR JSON_TYPE(p_snapshot)<>'OBJECT' OR p_date IS NULL OR p_id IS NULL THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='INVALID_INPUT';
 END IF;
 -- DB-interner Snapshot-Hash / DB-local snapshot hash; not an external canonical signature.
 SET v_hash=UNHEX(SHA2(CAST(p_snapshot AS CHAR CHARACTER SET utf8mb4),256));
 SELECT COUNT(*) INTO v_existing FROM changes
 WHERE organization_id=p_org AND case_id=p_case AND application_id=p_app AND change_id=p_id;
 IF v_existing>0 THEN
  IF EXISTS(SELECT 1 FROM changes WHERE organization_id=p_org AND case_id=p_case
    AND application_id=p_app AND change_id=p_id AND predecessor_id <=> p_prev
    AND reference_id=p_reference AND effective_from=p_date AND snapshot_hash=v_hash)
    AND ((p_prev IS NULL AND p_expected_hash IS NULL) OR EXISTS(SELECT 1 FROM changes
      WHERE organization_id=p_org AND case_id=p_case AND application_id=p_app AND change_id=p_prev AND snapshot_hash=p_expected_hash)) THEN
   COMMIT; SELECT 'duplicate' AS outcome; LEAVE main;
  END IF;
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='EVENT_ID_CONFLICT';
 END IF;
 IF p_prev IS NULL THEN
  IF p_expected_hash IS NOT NULL OR EXISTS(SELECT 1 FROM changes WHERE organization_id=p_org AND case_id=p_case AND application_id=p_app) THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='ROOT_CONFLICT';
  END IF;
 ELSE
  SELECT effective_from,snapshot_hash INTO v_prev_date,v_prev_hash FROM changes
  WHERE organization_id=p_org AND case_id=p_case AND application_id=p_app AND change_id=p_prev;
  IF v_prev_date IS NULL THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PENDING_PREDECESSOR';
  END IF;
  IF p_expected_hash IS NULL OR v_prev_hash<>p_expected_hash THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PREDECESSOR_CONTENT_CONFLICT';
  END IF;
  IF p_date<=v_prev_date OR EXISTS(SELECT 1 FROM changes WHERE organization_id=p_org AND case_id=p_case AND application_id=p_app AND predecessor_id=p_prev) THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='CHRONOLOGY_OR_BRANCH_CONFLICT';
  END IF;
 END IF;
 INSERT INTO changes(organization_id,case_id,application_id,change_id,predecessor_id,reference_id,effective_from,recorded_by,snapshot,snapshot_hash)
 VALUES(p_org,p_case,p_app,p_id,p_prev,p_reference,p_date,p_actor,p_snapshot,v_hash);
 SELECT COALESCE(MAX(revision),0)+1 INTO v_revision FROM application_versions WHERE organization_id=p_org AND case_id=p_case AND application_id=p_app;
 INSERT INTO application_versions(organization_id,case_id,application_id,revision,change_id)
 VALUES(p_org,p_case,p_app,v_revision,p_id);
 INSERT INTO audit_log(organization_id,case_id,actor_membership_id,action_code,result_code)
 VALUES(p_org,p_case,p_actor,'application.append','accepted');
 COMMIT;
 SELECT 'accepted' AS outcome;
END//
CREATE TRIGGER changes_no_update BEFORE UPDATE ON changes FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_HISTORY'; END//
CREATE TRIGGER changes_no_delete BEFORE DELETE ON changes FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_HISTORY'; END//
CREATE TRIGGER versions_no_update BEFORE UPDATE ON application_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_VERSION'; END//
CREATE TRIGGER versions_no_delete BEFORE DELETE ON application_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_VERSION'; END//
DELIMITER ;

-- Gültiger Stand zu einem expliziten Stichtag / Effective snapshot at an explicit date.
-- Parameterized SELECT example for the future API:
-- SELECT change_id, effective_from, snapshot FROM changes
-- WHERE organization_id=? AND case_id=? AND application_id=? AND effective_from<=?
-- ORDER BY effective_from DESC LIMIT 1;
