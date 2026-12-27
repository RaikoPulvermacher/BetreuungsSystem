-- Migration 026, Phase 2B. Additive only; no raw signatures or credentials in SQL.
-- Trusted confidential renderer and authenticated actor binding required; no end-user SQL.
SET NAMES utf8mb4;
SET time_zone='+00:00';
CALL db_assert_integrity(TRUE);

CREATE TABLE signature_assets (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 asset_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 protected_storage_ref VARCHAR(250) NOT NULL,
 asset_sha256 BINARY(32) NOT NULL,
 capture_evidence_document_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (organization_id,case_id,client_id,asset_id),
 CHECK (CHAR_LENGTH(TRIM(protected_storage_ref))>0),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases(organization_id,case_id,client_id),
  FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships(organization_id,membership_id),
  FOREIGN KEY (organization_id,case_id,capture_evidence_document_id) REFERENCES documents(organization_id,case_id,document_id)
) ENGINE=InnoDB;

CREATE TABLE signature_asset_revocations (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 asset_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 revoked_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 reason VARCHAR(500) NOT NULL,
 recorded_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (organization_id,case_id,client_id,asset_id),
 CHECK (CHAR_LENGTH(TRIM(reason))>0),
  FOREIGN KEY (organization_id,case_id,client_id,asset_id) REFERENCES signature_assets(organization_id,case_id,client_id,asset_id),
  FOREIGN KEY (organization_id,revoked_by) REFERENCES memberships(organization_id,membership_id)
) ENGINE=InnoDB;

CREATE TABLE signature_requests (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 request_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 asset_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 document_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 document_sha256 BINARY(32) NOT NULL,
 purpose ENUM('power_of_attorney','privacy_consent','application','other') NOT NULL,
 recipient_label VARCHAR(240) NOT NULL,
 purpose_detail VARCHAR(1000) NOT NULL,
 signature_method ENUM('graphical','qualified','unassessed') NOT NULL,
 policy_evidence_document_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NULL,
 expires_at DATETIME(6) NOT NULL,
 requested_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 requested_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (organization_id,case_id,client_id,request_id),
 CHECK (CHAR_LENGTH(TRIM(recipient_label))>0 AND CHAR_LENGTH(TRIM(purpose_detail))>0),
 CHECK (expires_at>requested_at AND expires_at<=TIMESTAMPADD(DAY,7,requested_at)),
 CHECK (signature_method<>'graphical' OR policy_evidence_document_id IS NOT NULL),
  FOREIGN KEY (organization_id,case_id,client_id,asset_id) REFERENCES signature_assets(organization_id,case_id,client_id,asset_id),
  FOREIGN KEY (organization_id,case_id,document_id) REFERENCES documents(organization_id,case_id,document_id),
  FOREIGN KEY (organization_id,case_id,policy_evidence_document_id) REFERENCES documents(organization_id,case_id,document_id),
  FOREIGN KEY (organization_id,requested_by) REFERENCES memberships(organization_id,membership_id)
) ENGINE=InnoDB;

CREATE TABLE signature_decisions (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 request_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 revision TINYINT UNSIGNED NOT NULL,
 decision ENUM('approved','declined','revoked') NOT NULL,
 document_sha256 BINARY(32) NOT NULL,
 decided_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 PRIMARY KEY (organization_id,case_id,client_id,request_id,revision),
 CHECK (revision IN (1,2)),
  FOREIGN KEY (organization_id,case_id,client_id,request_id) REFERENCES signature_requests(organization_id,case_id,client_id,request_id),
  FOREIGN KEY (organization_id,decided_by) REFERENCES memberships(organization_id,membership_id)
) ENGINE=InnoDB;

CREATE TABLE signature_uses (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 request_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 actual_document_sha256 BINARY(32) NOT NULL,
 purpose ENUM('power_of_attorney','privacy_consent','application','other') NOT NULL,
 recipient_label VARCHAR(240) NOT NULL,
 output_document_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 output_sha256 BINARY(32) NOT NULL,
 used_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (organization_id,case_id,client_id,request_id),
 UNIQUE KEY uq_sig_output (organization_id,case_id,output_document_id),
  FOREIGN KEY (organization_id,case_id,client_id,request_id) REFERENCES signature_requests(organization_id,case_id,client_id,request_id),
  FOREIGN KEY (organization_id,case_id,output_document_id) REFERENCES documents(organization_id,case_id,document_id),
  FOREIGN KEY (organization_id,used_by) REFERENCES memberships(organization_id,membership_id)
) ENGINE=InnoDB;

DELIMITER //
CREATE TRIGGER bs_guard_t171_bi BEFORE INSERT ON signature_assets FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T171-V000-E001: integrity checks disabled'; END IF;
 SET NEW.recorded_at=UTC_TIMESTAMP(6);
 IF NOT practice_is_client_actor(NEW.organization_id,NEW.case_id,NEW.client_id,NEW.recorded_by) OR NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'signature.asset') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T171-V008-E012: only verified client may register asset'; END IF;
END//

CREATE TRIGGER bs_guard_t171_bu BEFORE UPDATE ON signature_assets FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T171-V000-E001: integrity checks disabled'; END IF;
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T171-V004-E012: immutable signature history';
END//

CREATE TRIGGER bs_guard_t171_bd BEFORE DELETE ON signature_assets FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T171-V000-E001: integrity checks disabled'; END IF;
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T171-V004-E012: immutable signature history';
END//

CREATE TRIGGER bs_guard_t172_bi BEFORE INSERT ON signature_asset_revocations FOR EACH ROW
BEGIN
 DECLARE v_asset CHAR(36);
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T172-V000-E001: integrity checks disabled'; END IF;
 SELECT asset_id INTO v_asset FROM signature_assets a WHERE a.organization_id=NEW.organization_id AND a.case_id=NEW.case_id AND a.client_id=NEW.client_id AND a.asset_id=NEW.asset_id FOR UPDATE;
 SET NEW.recorded_at=UTC_TIMESTAMP(6);
 IF v_asset IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T172-V004-E009: asset unavailable'; END IF;
 IF NOT practice_is_client_actor(NEW.organization_id,NEW.case_id,NEW.client_id,NEW.revoked_by) OR NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.revoked_by,'signature.asset') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T172-V005-E012: only verified client may revoke asset'; END IF;
END//

CREATE TRIGGER bs_guard_t172_bu BEFORE UPDATE ON signature_asset_revocations FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T172-V000-E001: integrity checks disabled'; END IF;
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T172-V004-E012: immutable signature history';
END//

CREATE TRIGGER bs_guard_t172_bd BEFORE DELETE ON signature_asset_revocations FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T172-V000-E001: integrity checks disabled'; END IF;
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T172-V004-E012: immutable signature history';
END//

CREATE TRIGGER bs_guard_t173_bi BEFORE INSERT ON signature_requests FOR EACH ROW
BEGIN
 DECLARE v_asset CHAR(36); DECLARE v_revoked CHAR(36);
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T173-V000-E001: integrity checks disabled'; END IF;
 SET NEW.requested_at=UTC_TIMESTAMP(6);
 SELECT asset_id INTO v_asset FROM signature_assets a WHERE a.organization_id=NEW.organization_id AND a.case_id=NEW.case_id AND a.client_id=NEW.client_id AND a.asset_id=NEW.asset_id FOR UPDATE;
 SELECT asset_id INTO v_revoked FROM signature_asset_revocations a WHERE a.organization_id=NEW.organization_id AND a.case_id=NEW.case_id AND a.client_id=NEW.client_id AND a.asset_id=NEW.asset_id FOR UPDATE;
 IF v_asset IS NULL OR v_revoked IS NOT NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T173-V005-E012: signature asset unavailable'; END IF;
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.requested_by,'signature.request') OR practice_is_client_actor(NEW.organization_id,NEW.case_id,NEW.client_id,NEW.requested_by) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T173-V014-E012: request needs authorized guardian actor'; END IF;
 IF NEW.expires_at<=NEW.requested_at OR NEW.expires_at>TIMESTAMPADD(DAY,7,NEW.requested_at) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T173-V013-E008: expiry outside permitted interval'; END IF;
 IF NEW.signature_method='graphical' AND (NEW.policy_evidence_document_id IS NULL OR NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.requested_by,'signature.review')) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T173-V011-E012: graphical method requires reviewed policy evidence'; END IF;
 IF NEW.policy_evidence_document_id=NEW.document_id THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T173-V012-E012: separate policy evidence required'; END IF;
 IF EXISTS(SELECT 1 FROM form_outputs f WHERE f.organization_id=NEW.organization_id AND f.case_id=NEW.case_id AND f.document_id=NEW.document_id AND f.pdf_sha256<>NEW.document_sha256) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T173-V007-E012: document hash differs from sealed form output'; END IF;
END//

CREATE TRIGGER bs_guard_t173_bu BEFORE UPDATE ON signature_requests FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T173-V000-E001: integrity checks disabled'; END IF;
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T173-V004-E012: immutable signature history';
END//

CREATE TRIGGER bs_guard_t173_bd BEFORE DELETE ON signature_requests FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T173-V000-E001: integrity checks disabled'; END IF;
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T173-V004-E012: immutable signature history';
END//

CREATE TRIGGER bs_guard_t174_bi BEFORE INSERT ON signature_decisions FOR EACH ROW
BEGIN
 DECLARE v_hash BINARY(32); DECLARE v_expiry DATETIME(6); DECLARE v_actor CHAR(36); DECLARE v_previous VARCHAR(16);
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T174-V000-E001: integrity checks disabled'; END IF;
 SET NEW.recorded_at=UTC_TIMESTAMP(6);
 SELECT document_sha256,expires_at,requested_by INTO v_hash,v_expiry,v_actor FROM signature_requests r WHERE r.organization_id=NEW.organization_id AND r.case_id=NEW.case_id AND r.client_id=NEW.client_id AND r.request_id=NEW.request_id FOR UPDATE;
 IF v_hash IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T174-V004-E009: request missing'; END IF;
 IF NOT practice_is_client_actor(NEW.organization_id,NEW.case_id,NEW.client_id,NEW.decided_by) OR NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.decided_by,'signature.decide') OR NEW.decided_by=v_actor THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T174-V008-E012: only verified client may decide'; END IF;
 IF NEW.document_sha256<>v_hash THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T174-V007-E012: document version changed'; END IF;
 IF NEW.decision<>'revoked' AND NEW.recorded_at>=v_expiry THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T174-V009-E012: request expired'; END IF;
 SELECT decision INTO v_previous FROM signature_decisions d WHERE d.organization_id=NEW.organization_id AND d.case_id=NEW.case_id AND d.client_id=NEW.client_id AND d.request_id=NEW.request_id AND d.revision=1;
 IF (NEW.revision=1 AND (v_previous IS NOT NULL OR NEW.decision NOT IN ('approved','declined'))) OR (NEW.revision=2 AND (NOT (v_previous<=>'approved') OR NEW.decision<>'revoked')) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T174-V006-E012: decision is not permitted in this state'; END IF;
END//

CREATE TRIGGER bs_guard_t174_bu BEFORE UPDATE ON signature_decisions FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T174-V000-E001: integrity checks disabled'; END IF;
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T174-V004-E012: immutable signature history';
END//

CREATE TRIGGER bs_guard_t174_bd BEFORE DELETE ON signature_decisions FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T174-V000-E001: integrity checks disabled'; END IF;
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T174-V004-E012: immutable signature history';
END//

CREATE TRIGGER bs_guard_t175_bi BEFORE INSERT ON signature_uses FOR EACH ROW
BEGIN
 DECLARE v_hash BINARY(32); DECLARE v_asset_id CHAR(36); DECLARE v_asset CHAR(36); DECLARE v_revoked CHAR(36);
 DECLARE v_request_actor CHAR(36); DECLARE v_expiry DATETIME(6); DECLARE v_purpose VARCHAR(24); DECLARE v_recipient VARCHAR(240);
 DECLARE v_method VARCHAR(16); DECLARE v_doc CHAR(36); DECLARE v_decision VARCHAR(16); DECLARE v_decider CHAR(36);
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T175-V000-E001: integrity checks disabled'; END IF;
 SET NEW.recorded_at=UTC_TIMESTAMP(6);
 SELECT asset_id INTO v_asset_id FROM signature_requests r WHERE r.organization_id=NEW.organization_id AND r.case_id=NEW.case_id AND r.client_id=NEW.client_id AND r.request_id=NEW.request_id;
 SELECT asset_id INTO v_asset FROM signature_assets a WHERE a.organization_id=NEW.organization_id AND a.case_id=NEW.case_id AND a.client_id=NEW.client_id AND a.asset_id=v_asset_id FOR UPDATE;
 SELECT asset_id INTO v_revoked FROM signature_asset_revocations a WHERE a.organization_id=NEW.organization_id AND a.case_id=NEW.case_id AND a.client_id=NEW.client_id AND a.asset_id=v_asset_id FOR UPDATE;
 SELECT document_sha256,requested_by,expires_at,purpose,recipient_label,signature_method,document_id
 INTO v_hash,v_request_actor,v_expiry,v_purpose,v_recipient,v_method,v_doc FROM signature_requests r WHERE r.organization_id=NEW.organization_id AND r.case_id=NEW.case_id AND r.client_id=NEW.client_id AND r.request_id=NEW.request_id FOR UPDATE;
 IF v_hash IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T175-V004-E009: request missing'; END IF;
 IF v_asset IS NULL OR v_revoked IS NOT NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T175-V004-E012: signature asset revoked or missing'; END IF;
 IF NEW.used_by<>v_request_actor OR NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.used_by,'signature.apply') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T175-V010-E012: only assigned authorized guardian may use release'; END IF;
 IF NEW.recorded_at>=v_expiry THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T175-V004-E012: release expired'; END IF;
 IF v_method<>'graphical' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T175-V004-E012: graphical signature not authorized for form'; END IF;
 IF NEW.actual_document_sha256<>v_hash THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T175-V005-E012: document changed; new approval required'; END IF;
 IF NEW.purpose<>v_purpose THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T175-V006-E012: purpose differs from release'; END IF;
 IF BINARY NEW.recipient_label<>BINARY v_recipient THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T175-V007-E012: recipient differs from release'; END IF;
 SELECT decision,decided_by INTO v_decision,v_decider FROM signature_decisions d WHERE d.organization_id=NEW.organization_id AND d.case_id=NEW.case_id AND d.client_id=NEW.client_id AND d.request_id=NEW.request_id ORDER BY revision DESC LIMIT 1 FOR UPDATE;
 IF NOT (v_decision<=>'approved') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T175-V004-E012: no active client approval'; END IF;
 IF NOT practice_is_client_actor(NEW.organization_id,NEW.case_id,NEW.client_id,v_decider) OR NOT fact_has_permission(NEW.organization_id,NEW.case_id,v_decider,'signature.decide') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T175-V004-E012: client identity or permission no longer valid'; END IF;
 IF EXISTS(SELECT 1 FROM signature_uses s WHERE s.organization_id=NEW.organization_id AND s.case_id=NEW.case_id AND s.client_id=NEW.client_id AND s.request_id=NEW.request_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T175-V004-E010: release already used'; END IF;
 IF NEW.output_document_id=v_doc OR NEW.output_sha256=v_hash THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T175-V008-E012: output must be a distinct document'; END IF;
 IF NEW.output_sha256=UNHEX(REPEAT('00',32)) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T175-V009-E008: output hash invalid'; END IF;
END//

CREATE TRIGGER bs_guard_t175_bu BEFORE UPDATE ON signature_uses FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T175-V000-E001: integrity checks disabled'; END IF;
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T175-V004-E012: immutable signature history';
END//

CREATE TRIGGER bs_guard_t175_bd BEFORE DELETE ON signature_uses FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T175-V000-E001: integrity checks disabled'; END IF;
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M026-T175-V004-E012: immutable signature history';
END//

DELIMITER ;
INSERT INTO db_integrity_tables(table_id,table_migration,table_name,table_code) VALUES
 (171,26,'signature_assets','BS-M026-T171'),
 (172,26,'signature_asset_revocations','BS-M026-T172'),
 (173,26,'signature_requests','BS-M026-T173'),
 (174,26,'signature_decisions','BS-M026-T174'),
 (175,26,'signature_uses','BS-M026-T175');
CREATE TEMPORARY TABLE bs_026_fields(table_id SMALLINT UNSIGNED,field_id SMALLINT UNSIGNED,field_migration SMALLINT UNSIGNED,column_name VARCHAR(64),field_code VARCHAR(32),PRIMARY KEY(table_id,field_id));
INSERT INTO bs_026_fields VALUES
 (171,1,26,'organization_id','BS-M026-T171-V001'),
 (171,2,26,'case_id','BS-M026-T171-V002'),
 (171,3,26,'client_id','BS-M026-T171-V003'),
 (171,4,26,'asset_id','BS-M026-T171-V004'),
 (171,5,26,'protected_storage_ref','BS-M026-T171-V005'),
 (171,6,26,'asset_sha256','BS-M026-T171-V006'),
 (171,7,26,'capture_evidence_document_id','BS-M026-T171-V007'),
 (171,8,26,'recorded_by','BS-M026-T171-V008'),
 (171,9,26,'recorded_at','BS-M026-T171-V009'),
 (172,1,26,'organization_id','BS-M026-T172-V001'),
 (172,2,26,'case_id','BS-M026-T172-V002'),
 (172,3,26,'client_id','BS-M026-T172-V003'),
 (172,4,26,'asset_id','BS-M026-T172-V004'),
 (172,5,26,'revoked_by','BS-M026-T172-V005'),
 (172,6,26,'reason','BS-M026-T172-V006'),
 (172,7,26,'recorded_at','BS-M026-T172-V007'),
 (173,1,26,'organization_id','BS-M026-T173-V001'),
 (173,2,26,'case_id','BS-M026-T173-V002'),
 (173,3,26,'client_id','BS-M026-T173-V003'),
 (173,4,26,'request_id','BS-M026-T173-V004'),
 (173,5,26,'asset_id','BS-M026-T173-V005'),
 (173,6,26,'document_id','BS-M026-T173-V006'),
 (173,7,26,'document_sha256','BS-M026-T173-V007'),
 (173,8,26,'purpose','BS-M026-T173-V008'),
 (173,9,26,'recipient_label','BS-M026-T173-V009'),
 (173,10,26,'purpose_detail','BS-M026-T173-V010'),
 (173,11,26,'signature_method','BS-M026-T173-V011'),
 (173,12,26,'policy_evidence_document_id','BS-M026-T173-V012'),
 (173,13,26,'expires_at','BS-M026-T173-V013'),
 (173,14,26,'requested_by','BS-M026-T173-V014'),
 (173,15,26,'requested_at','BS-M026-T173-V015'),
 (174,1,26,'organization_id','BS-M026-T174-V001'),
 (174,2,26,'case_id','BS-M026-T174-V002'),
 (174,3,26,'client_id','BS-M026-T174-V003'),
 (174,4,26,'request_id','BS-M026-T174-V004'),
 (174,5,26,'revision','BS-M026-T174-V005'),
 (174,6,26,'decision','BS-M026-T174-V006'),
 (174,7,26,'document_sha256','BS-M026-T174-V007'),
 (174,8,26,'decided_by','BS-M026-T174-V008'),
 (174,9,26,'recorded_at','BS-M026-T174-V009'),
 (175,1,26,'organization_id','BS-M026-T175-V001'),
 (175,2,26,'case_id','BS-M026-T175-V002'),
 (175,3,26,'client_id','BS-M026-T175-V003'),
 (175,4,26,'request_id','BS-M026-T175-V004'),
 (175,5,26,'actual_document_sha256','BS-M026-T175-V005'),
 (175,6,26,'purpose','BS-M026-T175-V006'),
 (175,7,26,'recipient_label','BS-M026-T175-V007'),
 (175,8,26,'output_document_id','BS-M026-T175-V008'),
 (175,9,26,'output_sha256','BS-M026-T175-V009'),
 (175,10,26,'used_by','BS-M026-T175-V010'),
 (175,11,26,'recorded_at','BS-M026-T175-V011');
INSERT INTO db_integrity_fields
 SELECT s.table_id,s.field_id,s.field_migration,s.column_name,s.field_code,l.definition_hash,l.data_type,l.column_type,l.char_length,l.numeric_precision,l.numeric_scale,l.datetime_precision,l.nullable_flag,l.required_on_insert,l.generated_flag
 FROM bs_026_fields s JOIN db_integrity_tables t ON t.table_id=s.table_id
 JOIN db_integrity_live_fields l ON l.table_name=t.table_name AND l.column_name=s.column_name;

INSERT INTO db_integrity_constraint_fields
 SELECT t.table_id,k.CONSTRAINT_NAME,f.field_id,k.ORDINAL_POSITION
 FROM information_schema.KEY_COLUMN_USAGE k JOIN db_integrity_tables t ON t.table_name=k.TABLE_NAME
 JOIN db_integrity_fields f ON f.table_id=t.table_id AND f.column_name=k.COLUMN_NAME
 WHERE k.TABLE_SCHEMA=DATABASE() AND t.table_migration=26;
INSERT INTO db_integrity_constraint_fields
 SELECT t.table_id,tc.CONSTRAINT_NAME,f.field_id,f.field_id
 FROM information_schema.TABLE_CONSTRAINTS tc JOIN information_schema.CHECK_CONSTRAINTS ck ON ck.CONSTRAINT_SCHEMA=tc.CONSTRAINT_SCHEMA AND ck.CONSTRAINT_NAME=tc.CONSTRAINT_NAME
 JOIN db_integrity_tables t ON t.table_name=tc.TABLE_NAME JOIN db_integrity_fields f ON f.table_id=t.table_id
 WHERE tc.TABLE_SCHEMA=DATABASE() AND tc.CONSTRAINT_TYPE='CHECK' AND t.table_migration=26
 AND LOCATE(CONCAT(CHAR(96),f.column_name,CHAR(96)),ck.CHECK_CLAUSE)>0;

-- Capture only objects belonging to the explicitly enumerated new tables.
-- Do not overwrite any previously registered signature. Post-check detects unrelated changes.
INSERT INTO db_integrity_objects
 SELECT l.object_kind,l.object_scope,l.object_name,l.definition_hash
 FROM db_integrity_live_objects l JOIN db_integrity_tables t
 ON t.table_migration=26 AND t.table_name=SUBSTRING_INDEX(l.object_scope,'.',1)
 WHERE l.object_kind IN ('TABLE','TRIGGER','CONSTRAINT','KEY_COLUMN','INDEX_COLUMN');
DROP TEMPORARY TABLE bs_026_fields;
CALL db_assert_integrity(TRUE);
