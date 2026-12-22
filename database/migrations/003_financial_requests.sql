-- Phase 2 · Finanzmodul / Financial module
-- MySQL 8.4. Nur Datenstruktur und geprüfte Schreiboperationen; kein Bankzugriff.
-- MySQL 8.4. Data structure and checked write operations only; no bank access.
SET NAMES utf8mb4;
SET time_zone='+00:00';

-- Freigegebene, datierte Finanzübersichten / Dated, released financial snapshots.
CREATE TABLE financial_snapshots (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 snapshot_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 currency CHAR(3) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT 'EUR',
 balance_minor BIGINT,
 available_minor BIGINT,
 as_of DATETIME(6) NOT NULL,
 source_label VARCHAR(200) NOT NULL,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 released_at DATETIME(6),
 PRIMARY KEY(organization_id,case_id,snapshot_id),
 INDEX (organization_id,case_id,as_of,released_at),
 CHECK (currency='EUR'),
 CHECK (balance_minor IS NOT NULL OR available_minor IS NOT NULL),
 FOREIGN KEY (organization_id,case_id) REFERENCES cases(organization_id,case_id),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships(organization_id,membership_id)
) ENGINE=InnoDB;

-- Anfragen sind keine Zahlungsaufträge / Requests are not bank payment orders.
CREATE TABLE funds_requests (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 request_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 requested_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 amount_minor BIGINT UNSIGNED NOT NULL,
 currency CHAR(3) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT 'EUR',
 reason VARCHAR(2000) NOT NULL,
 requested_for DATE,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 PRIMARY KEY(organization_id,case_id,request_id),
 CHECK (amount_minor>0),
 CHECK (currency='EUR'),
 CHECK (CHAR_LENGTH(TRIM(reason))>0),
 FOREIGN KEY (organization_id,case_id) REFERENCES cases(organization_id,case_id),
 FOREIGN KEY (organization_id,requested_by) REFERENCES memberships(organization_id,membership_id)
) ENGINE=InnoDB;

-- Statushistorie / Status history.
CREATE TABLE funds_request_events (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 request_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 sequence_no BIGINT UNSIGNED NOT NULL,
 status_code ENUM('submitted','under_review','inquiry','approved','rejected','payment_confirmed','withdrawn') NOT NULL,
 actor_membership_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 note VARCHAR(2000),
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 PRIMARY KEY(organization_id,case_id,request_id,sequence_no),
 CHECK (sequence_no>0),
 FOREIGN KEY (organization_id,case_id,request_id) REFERENCES funds_requests(organization_id,case_id,request_id),
 FOREIGN KEY (organization_id,actor_membership_id) REFERENCES memberships(organization_id,membership_id)
) ENGINE=InnoDB;

INSERT INTO labels(domain_code,item_code,locale,label) VALUES
 ('funds_status','submitted','de','Eingereicht'),('funds_status','submitted','en','Submitted'),
 ('funds_status','under_review','de','In Prüfung'),('funds_status','under_review','en','Under review'),
 ('funds_status','inquiry','de','Rückfrage'),('funds_status','inquiry','en','Inquiry'),
 ('funds_status','approved','de','Genehmigt'),('funds_status','approved','en','Approved'),
 ('funds_status','rejected','de','Abgelehnt'),('funds_status','rejected','en','Rejected'),
 ('funds_status','payment_confirmed','de','Auszahlung bestätigt'),('funds_status','payment_confirmed','en','Payment confirmed'),
 ('funds_status','withdrawn','de','Zurückgezogen'),('funds_status','withdrawn','en','Withdrawn');

DELIMITER //
-- Aufrufer muss echte Mitgliedschaft authentifizieren / Caller must authenticate real membership.
-- PROCs own transaction; no direct DML grant to portal users in future.
CREATE PROCEDURE submit_funds_request(
 IN p_org CHAR(36), IN p_case CHAR(36), IN p_id CHAR(36), IN p_actor CHAR(36),
 IN p_amount BIGINT, IN p_reason VARCHAR(2000), IN p_for DATE
)
SQL SECURITY DEFINER
BEGIN
 DECLARE v_permission INT DEFAULT 0;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
 START TRANSACTION;
 SELECT COUNT(*) INTO v_permission FROM case_permissions cp
 JOIN memberships m ON m.organization_id=cp.organization_id AND m.membership_id=cp.membership_id
 JOIN users u ON u.user_id=m.user_id
 WHERE cp.organization_id=p_org AND cp.case_id=p_case AND cp.membership_id=p_actor
 AND cp.permission_code='finance.request' AND cp.revoked_at IS NULL
 AND cp.valid_from<=UTC_TIMESTAMP(6) AND (cp.valid_until IS NULL OR cp.valid_until>UTC_TIMESTAMP(6)) AND u.is_active=TRUE;
 IF v_permission=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='FORBIDDEN'; END IF;
 IF p_amount IS NULL OR p_amount<=0 OR p_reason IS NULL OR CHAR_LENGTH(TRIM(p_reason))=0 THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='INVALID_FUNDS_REQUEST'; END IF;
 INSERT INTO funds_requests(organization_id,case_id,request_id,requested_by,amount_minor,reason,requested_for)
 VALUES(p_org,p_case,p_id,p_actor,p_amount,p_reason,p_for);
 INSERT INTO funds_request_events(organization_id,case_id,request_id,sequence_no,status_code,actor_membership_id)
 VALUES(p_org,p_case,p_id,1,'submitted',p_actor);
 INSERT INTO audit_log(organization_id,case_id,actor_membership_id,action_code,result_code)
 VALUES(p_org,p_case,p_actor,'finance.request','submitted');
 COMMIT;
END//
CREATE PROCEDURE transition_funds_request(
 IN p_org CHAR(36), IN p_case CHAR(36), IN p_id CHAR(36), IN p_actor CHAR(36),
 IN p_expected_seq BIGINT, IN p_status VARCHAR(24), IN p_note VARCHAR(2000)
)
SQL SECURITY DEFINER
BEGIN
 DECLARE v_requester CHAR(36) DEFAULT NULL;
 DECLARE v_seq BIGINT DEFAULT NULL;
 DECLARE v_status VARCHAR(24) DEFAULT NULL;
 DECLARE v_permission INT DEFAULT 0;
 DECLARE v_required VARCHAR(40);
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
 START TRANSACTION;
 SELECT requested_by INTO v_requester FROM funds_requests WHERE organization_id=p_org AND case_id=p_case AND request_id=p_id FOR UPDATE;
 IF v_requester IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='UNKNOWN_REQUEST'; END IF;
 SET v_required=CASE WHEN p_status='withdrawn' THEN 'finance.request' ELSE 'finance.decide' END;
 SELECT COUNT(*) INTO v_permission FROM case_permissions cp
 JOIN memberships m ON m.organization_id=cp.organization_id AND m.membership_id=cp.membership_id
 JOIN users u ON u.user_id=m.user_id
 WHERE cp.organization_id=p_org AND cp.case_id=p_case AND cp.membership_id=p_actor
 AND cp.permission_code=v_required AND cp.revoked_at IS NULL
 AND cp.valid_from<=UTC_TIMESTAMP(6) AND (cp.valid_until IS NULL OR cp.valid_until>UTC_TIMESTAMP(6)) AND u.is_active=TRUE;
 IF v_permission=0 OR (p_status='withdrawn' AND p_actor<>v_requester) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='FORBIDDEN'; END IF;
 SELECT sequence_no,status_code INTO v_seq,v_status FROM funds_request_events
 WHERE organization_id=p_org AND case_id=p_case AND request_id=p_id ORDER BY sequence_no DESC LIMIT 1;
 IF v_seq IS NULL OR p_expected_seq IS NULL OR v_seq<>p_expected_seq THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='STATUS_CONFLICT'; END IF;
 IF p_status IS NULL OR NOT (
 (v_status='submitted' AND p_status IN ('under_review','withdrawn')) OR
 (v_status='under_review' AND p_status IN ('inquiry','approved','rejected','withdrawn')) OR
 (v_status='inquiry' AND p_status IN ('under_review','withdrawn')) OR
 (v_status='approved' AND p_status='payment_confirmed')
 ) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='INVALID_STATUS_TRANSITION'; END IF;
 IF p_status IN ('inquiry','rejected','payment_confirmed') AND (p_note IS NULL OR CHAR_LENGTH(TRIM(p_note))=0) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='REASON_REQUIRED'; END IF;
 INSERT INTO funds_request_events(organization_id,case_id,request_id,sequence_no,status_code,actor_membership_id,note)
 VALUES(p_org,p_case,p_id,v_seq+1,p_status,p_actor,p_note);
 INSERT INTO audit_log(organization_id,case_id,actor_membership_id,action_code,result_code)
 VALUES(p_org,p_case,p_actor,'finance.transition',p_status);
 COMMIT;
END//
CREATE TRIGGER funds_request_events_no_update BEFORE UPDATE ON funds_request_events FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_FUNDS_HISTORY'; END//
CREATE TRIGGER funds_request_events_no_delete BEFORE DELETE ON funds_request_events FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_FUNDS_HISTORY'; END//
CREATE TRIGGER funds_requests_no_update BEFORE UPDATE ON funds_requests FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_FUNDS_REQUEST'; END//
CREATE TRIGGER funds_requests_no_delete BEFORE DELETE ON funds_requests FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_FUNDS_REQUEST'; END//
DELIMITER ;
-- Read permissions and released snapshot filtering belong to future authenticated API.
-- Leserechte und Filterung freigegebener Übersichten folgen in der authentifizierten API.
