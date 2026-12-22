-- Migration 014: Logical case addresses and authenticated QR references.
-- Logische Falladressen und authentifizierte QR-Referenzen. No personal data in QR payload.
SET NAMES utf8mb4;
SET time_zone='+00:00';

CREATE TABLE case_logical_addresses (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_number VARCHAR(40) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 PRIMARY KEY (organization_id,case_id,client_id),
 UNIQUE KEY uq_logical_case_number (organization_id,case_number),
 CHECK (CHAR_LENGTH(case_number)>0),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases(organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships(organization_id,membership_id)
) ENGINE=InnoDB;

-- An address denotes an exact object, not a network/IP address or authorization.
CREATE TABLE qr_data_targets (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 target_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 address_path VARCHAR(100) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 target_kind ENUM('case_overview','application','fact','contract') NOT NULL,
 revision_mode ENUM('current','pinned') NOT NULL,
 application_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 fact_series_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 contract_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 pinned_application_revision BIGINT UNSIGNED,
 pinned_fact_revision BIGINT UNSIGNED,
 pinned_contract_revision BIGINT UNSIGNED,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 PRIMARY KEY (organization_id,case_id,client_id,target_id),
 UNIQUE KEY uq_qr_address (organization_id,case_id,client_id,address_path),
 CHECK (CHAR_LENGTH(address_path)>0),
 CHECK ((target_kind='case_overview' AND revision_mode='current' AND application_id IS NULL AND fact_series_id IS NULL AND contract_id IS NULL)
 OR (target_kind='application' AND application_id IS NOT NULL AND fact_series_id IS NULL AND contract_id IS NULL)
 OR (target_kind='fact' AND application_id IS NULL AND fact_series_id IS NOT NULL AND contract_id IS NULL)
 OR (target_kind='contract' AND application_id IS NULL AND fact_series_id IS NULL AND contract_id IS NOT NULL)),
 CHECK ((revision_mode='current' AND pinned_application_revision IS NULL AND pinned_fact_revision IS NULL AND pinned_contract_revision IS NULL)
 OR (revision_mode='pinned' AND ((target_kind='application' AND pinned_application_revision IS NOT NULL AND pinned_fact_revision IS NULL AND pinned_contract_revision IS NULL)
 OR (target_kind='fact' AND pinned_fact_revision IS NOT NULL AND pinned_application_revision IS NULL AND pinned_contract_revision IS NULL)
 OR (target_kind='contract' AND pinned_contract_revision IS NOT NULL AND pinned_application_revision IS NULL AND pinned_fact_revision IS NULL)))),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases(organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships(organization_id,membership_id),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES case_logical_addresses(organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,case_id,application_id) REFERENCES applications(organization_id,case_id,application_id),
 FOREIGN KEY (organization_id,client_id,fact_series_id) REFERENCES client_fact_series(organization_id,client_id,series_id),
 FOREIGN KEY (organization_id,case_id,application_id,pinned_application_revision) REFERENCES application_versions(organization_id,case_id,application_id,revision),
 FOREIGN KEY (organization_id,client_id,fact_series_id,pinned_fact_revision) REFERENCES client_fact_revisions(organization_id,client_id,series_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id,contract_id,pinned_contract_revision) REFERENCES client_contract_versions(organization_id,case_id,client_id,record_id,revision)
) ENGINE=InnoDB;

-- Store only SHA-256 of a 256-bit random token, never its cleartext or QR image.
CREATE TABLE qr_access_links (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 link_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 target_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 token_sha256 BINARY(32) NOT NULL,
 recipient_membership_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 purpose ENUM('view','request_update') NOT NULL,
 expires_at DATETIME(6) NOT NULL,
 max_redemptions SMALLINT UNSIGNED NOT NULL,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 PRIMARY KEY (organization_id,case_id,client_id,link_id),
 UNIQUE KEY uq_qr_token (token_sha256),
 CHECK (max_redemptions BETWEEN 1 AND 100),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases(organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships(organization_id,membership_id),
 FOREIGN KEY (organization_id,recipient_membership_id) REFERENCES memberships(organization_id,membership_id),
 FOREIGN KEY (organization_id,case_id,client_id,target_id) REFERENCES qr_data_targets(organization_id,case_id,client_id,target_id)
) ENGINE=InnoDB;

CREATE TABLE qr_link_revocations (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 link_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 reason VARCHAR(1000) NOT NULL,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 PRIMARY KEY (organization_id,case_id,client_id,link_id),
 CHECK (CHAR_LENGTH(TRIM(reason))>0),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases(organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships(organization_id,membership_id),
 FOREIGN KEY (organization_id,case_id,client_id,link_id) REFERENCES qr_access_links(organization_id,case_id,client_id,link_id)
) ENGINE=InnoDB;

CREATE TABLE qr_access_events (
 event_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 link_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 outcome ENUM('redeemed','denied') NOT NULL,
 resolved_revision BIGINT UNSIGNED,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 CHECK ((outcome='redeemed' AND resolved_revision IS NOT NULL) OR (outcome='denied' AND resolved_revision IS NULL)),
 INDEX ix_qr_link_count (organization_id,case_id,client_id,link_id,outcome),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases(organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships(organization_id,membership_id),
 FOREIGN KEY (organization_id,case_id,client_id,link_id) REFERENCES qr_access_links(organization_id,case_id,client_id,link_id)
) ENGINE=InnoDB;

DELIMITER //
CREATE TRIGGER logical_case_before_insert BEFORE INSERT ON case_logical_addresses FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'qr.target.manage') OR NOT REGEXP_LIKE(NEW.case_number,'^[0-9]{1,40}$','c') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='QR_TARGET_FORBIDDEN'; END IF;
END//
CREATE TRIGGER qr_target_before_insert BEFORE INSERT ON qr_data_targets FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'qr.target.manage') OR NOT REGEXP_LIKE(NEW.address_path,'^[0-9]+([.][0-9]+)*$','c') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='QR_TARGET_FORBIDDEN'; END IF;
 IF NEW.target_kind='contract' AND NOT EXISTS(SELECT 1 FROM client_contract_versions WHERE organization_id=NEW.organization_id AND case_id=NEW.case_id AND client_id=NEW.client_id AND record_id=NEW.contract_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='QR_TARGET_INVALID'; END IF;
 IF NEW.target_kind='fact' AND NOT EXISTS(SELECT 1 FROM client_fact_series WHERE organization_id=NEW.organization_id AND client_id=NEW.client_id AND series_id=NEW.fact_series_id AND (reuse_scope='client' OR case_id=NEW.case_id)) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='QR_TARGET_INVALID'; END IF;
END//
CREATE TRIGGER logical_case_no_update BEFORE UPDATE ON case_logical_addresses FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_QR_HISTORY'; END//
CREATE TRIGGER logical_case_no_delete BEFORE DELETE ON case_logical_addresses FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_QR_HISTORY'; END//
CREATE TRIGGER qr_target_no_update BEFORE UPDATE ON qr_data_targets FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_QR_HISTORY'; END//
CREATE TRIGGER qr_target_no_delete BEFORE DELETE ON qr_data_targets FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_QR_HISTORY'; END//
CREATE TRIGGER qr_link_no_update BEFORE UPDATE ON qr_access_links FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_QR_HISTORY'; END//
CREATE TRIGGER qr_link_no_delete BEFORE DELETE ON qr_access_links FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_QR_HISTORY'; END//
CREATE TRIGGER qr_revoke_no_update BEFORE UPDATE ON qr_link_revocations FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_QR_HISTORY'; END//
CREATE TRIGGER qr_revoke_no_delete BEFORE DELETE ON qr_link_revocations FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_QR_HISTORY'; END//
CREATE TRIGGER qr_event_no_update BEFORE UPDATE ON qr_access_events FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_QR_HISTORY'; END//
CREATE TRIGGER qr_event_no_delete BEFORE DELETE ON qr_access_events FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_QR_HISTORY'; END//

-- Returns only revision identity, not record contents; 0 means case overview.
-- Check every call, including source case and domain rights.
CREATE FUNCTION qr_resolvable_revision(p_org CHAR(36),p_case CHAR(36),p_client CHAR(36),p_target CHAR(36),p_actor CHAR(36))
RETURNS BIGINT UNSIGNED READS SQL DATA SQL SECURITY DEFINER
main: BEGIN
 DECLARE k VARCHAR(20);
 DECLARE mode_value VARCHAR(20);
 DECLARE app CHAR(36);
 DECLARE fact CHAR(36);
 DECLARE contract_ref CHAR(36);
 DECLARE pin BIGINT UNSIGNED;
 DECLARE rev BIGINT UNSIGNED;
 DECLARE source_case CHAR(36);
 DECLARE state_value VARCHAR(20);
 DECLARE until_value DATE;
 DECLARE fact_app CHAR(36);
 SELECT target_kind,revision_mode,application_id,fact_series_id,contract_id,COALESCE(pinned_application_revision,pinned_fact_revision,pinned_contract_revision)
 INTO k,mode_value,app,fact,contract_ref,pin FROM qr_data_targets WHERE organization_id=p_org AND case_id=p_case AND client_id=p_client AND target_id=p_target;
 IF k IS NULL OR (mode_value='pinned' AND NOT fact_has_permission(p_org,p_case,p_actor,'qr.history.read')) THEN RETURN NULL; END IF;
 IF k='case_overview' THEN
  IF fact_has_permission(p_org,p_case,p_actor,'profile.read') THEN RETURN 0; END IF;
 ELSEIF k='application' THEN
  IF NOT fact_has_permission(p_org,p_case,p_actor,'application.read') THEN RETURN NULL; END IF;
  IF mode_value='pinned' THEN RETURN pin; END IF;
  SELECT v.revision INTO rev FROM application_versions v JOIN changes c ON c.organization_id=v.organization_id AND c.case_id=v.case_id AND c.application_id=v.application_id AND c.change_id=v.change_id
  WHERE v.organization_id=p_org AND v.case_id=p_case AND v.application_id=app AND c.effective_from<=UTC_DATE() ORDER BY c.effective_from DESC,v.revision DESC LIMIT 1;
  RETURN rev;
 ELSEIF k='fact' THEN
  IF NOT fact_has_permission(p_org,p_case,p_actor,'facts.read') OR NOT EXISTS(SELECT 1 FROM client_fact_series s JOIN form_reuse_policies p ON p.data_key=s.data_key AND p.active=1 WHERE s.organization_id=p_org AND s.client_id=p_client AND s.series_id=fact AND (s.reuse_scope='client' OR s.case_id=p_case)) THEN RETURN NULL; END IF;
  SELECT application_id INTO fact_app FROM client_fact_series WHERE organization_id=p_org AND client_id=p_client AND series_id=fact;
  IF fact_app IS NOT NULL AND NOT fact_has_permission(p_org,p_case,p_actor,'application.read') THEN RETURN NULL; END IF;
  SELECT revision,source_case_id,fact_status,effective_until INTO rev,source_case,state_value,until_value FROM client_fact_revisions
   WHERE organization_id=p_org AND client_id=p_client AND series_id=fact AND ((mode_value='pinned' AND revision=pin AND effective_from<=UTC_DATE()) OR (mode_value='current' AND effective_from<=UTC_DATE()))
   ORDER BY effective_from DESC,revision DESC LIMIT 1;
  IF rev IS NULL OR state_value<>'confirmed' OR (mode_value='current' AND until_value IS NOT NULL AND until_value<UTC_DATE()) OR NOT fact_has_permission(p_org,source_case,p_actor,'facts.read')
  OR (mode_value='pinned' AND NOT fact_has_permission(p_org,source_case,p_actor,'qr.history.read'))
  OR (EXISTS(SELECT 1 FROM client_fact_series s JOIN form_data_fields f ON f.data_key=s.data_key WHERE s.organization_id=p_org AND s.client_id=p_client AND s.series_id=fact AND f.sensitive_flag=1) AND (NOT fact_has_permission(p_org,p_case,p_actor,'qr.sensitive.read') OR NOT fact_has_permission(p_org,source_case,p_actor,'qr.sensitive.read'))) THEN RETURN NULL; END IF;
  RETURN rev;
 ELSEIF k='contract' THEN
  IF NOT fact_has_permission(p_org,p_case,p_actor,'contracts.read') THEN RETURN NULL; END IF;
  SELECT revision,valid_until INTO rev,until_value FROM client_contract_versions WHERE organization_id=p_org AND case_id=p_case AND client_id=p_client AND record_id=contract_ref AND ((mode_value='pinned' AND revision=pin AND valid_from<=UTC_DATE()) OR (mode_value='current' AND valid_from<=UTC_DATE())) ORDER BY valid_from DESC,revision DESC LIMIT 1;
  IF mode_value='current' AND until_value IS NOT NULL AND until_value<UTC_DATE() THEN RETURN NULL; END IF;
  RETURN rev;
 END IF;
 RETURN NULL;
END//

-- Only trusted server may invoke routines; actor from authenticated session.
-- Current targets may be revisited; pinned targets never follow later revisions.
CREATE PROCEDURE issue_qr_reference(
 IN p_org CHAR(36),IN p_case CHAR(36),IN p_client CHAR(36),IN p_target CHAR(36),IN p_link CHAR(36),
 IN p_actor CHAR(36),IN p_recipient CHAR(36),IN p_purpose VARCHAR(20),IN p_expires DATETIME(6),IN p_max SMALLINT UNSIGNED
)
SQL SECURITY DEFINER
BEGIN
 DECLARE token_text CHAR(64);
 DECLARE mode_value VARCHAR(20);
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
 START TRANSACTION;
 IF p_expires IS NULL OR p_expires<=UTC_TIMESTAMP(6) OR p_expires>UTC_TIMESTAMP(6)+INTERVAL 30 DAY OR p_max IS NULL OR p_max NOT BETWEEN 1 AND 100 OR p_purpose IS NULL OR p_purpose NOT IN ('view','request_update')
 OR NOT fact_has_permission(p_org,p_case,p_actor,'qr.issue') OR NOT fact_has_permission(p_org,p_case,p_recipient,'qr.use')
 OR qr_resolvable_revision(p_org,p_case,p_client,p_target,p_actor) IS NULL OR qr_resolvable_revision(p_org,p_case,p_client,p_target,p_recipient) IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='QR_ISSUE_FORBIDDEN'; END IF;
 SELECT revision_mode INTO mode_value FROM qr_data_targets WHERE organization_id=p_org AND case_id=p_case AND client_id=p_client AND target_id=p_target;
 IF p_purpose='request_update' AND mode_value<>'current' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='QR_ISSUE_FORBIDDEN'; END IF;
 SET token_text=HEX(RANDOM_BYTES(32));
 INSERT INTO qr_access_links(organization_id,case_id,client_id,link_id,target_id,token_sha256,recipient_membership_id,purpose,expires_at,max_redemptions,recorded_by)
 VALUES(p_org,p_case,p_client,p_link,p_target,UNHEX(SHA2(UNHEX(token_text),256)),p_recipient,p_purpose,p_expires,p_max,p_actor);
 INSERT INTO audit_log(organization_id,case_id,actor_membership_id,action_code,result_code) VALUES(p_org,p_case,p_actor,'qr.issue','accepted');
 COMMIT;
 SELECT token_text AS token_once;
END//

CREATE PROCEDURE redeem_qr_reference(IN p_org CHAR(36),IN p_actor CHAR(36),IN p_token VARCHAR(128))
SQL SECURITY DEFINER
main: BEGIN
 DECLARE c CHAR(36);
 DECLARE cl CHAR(36);
 DECLARE l CHAR(36);
 DECLARE t CHAR(36);
 DECLARE recipient CHAR(36);
 DECLARE issuer CHAR(36);
 DECLARE purpose_value VARCHAR(20);
 DECLARE expires_value DATETIME(6);
 DECLARE limit_value INT;
 DECLARE uses_value INT;
 DECLARE rev BIGINT UNSIGNED;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
 START TRANSACTION;
 IF p_token IS NULL OR NOT REGEXP_LIKE(p_token,'^[0-9A-Fa-f]{64}$','c') THEN COMMIT; SELECT 'DENIED' AS outcome; LEAVE main; END IF;
 SELECT case_id,client_id,link_id,target_id,recipient_membership_id,recorded_by,purpose,expires_at,max_redemptions
 INTO c,cl,l,t,recipient,issuer,purpose_value,expires_value,limit_value FROM qr_access_links WHERE organization_id=p_org AND token_sha256=UNHEX(SHA2(UNHEX(p_token),256)) FOR UPDATE;
 IF l IS NULL OR NOT (recipient<=>p_actor) THEN COMMIT; SELECT 'DENIED' AS outcome; LEAVE main; END IF;
 SELECT COUNT(*) INTO uses_value FROM qr_access_events WHERE organization_id=p_org AND case_id=c AND client_id=cl AND link_id=l AND outcome='redeemed' FOR UPDATE;
 IF expires_value<=UTC_TIMESTAMP(6) OR uses_value>=limit_value OR EXISTS(SELECT 1 FROM qr_link_revocations WHERE organization_id=p_org AND case_id=c AND client_id=cl AND link_id=l FOR UPDATE)
 OR NOT fact_has_permission(p_org,c,p_actor,'qr.use') OR NOT fact_has_permission(p_org,c,issuer,'qr.issue') OR qr_resolvable_revision(p_org,c,cl,t,issuer) IS NULL THEN
  SET rev=NULL;
 ELSE
  SET rev=qr_resolvable_revision(p_org,c,cl,t,p_actor);
 END IF;
 IF rev IS NULL THEN
  INSERT INTO qr_access_events(organization_id,case_id,client_id,link_id,outcome,recorded_by) VALUES(p_org,c,cl,l,'denied',p_actor);
  COMMIT; SELECT 'DENIED' AS outcome; LEAVE main;
 END IF;
 INSERT INTO qr_access_events(organization_id,case_id,client_id,link_id,outcome,resolved_revision,recorded_by) VALUES(p_org,c,cl,l,'redeemed',rev,p_actor);
 INSERT INTO audit_log(organization_id,case_id,actor_membership_id,action_code,result_code) VALUES(p_org,c,p_actor,'qr.redeem','accepted');
 COMMIT;
 -- Not a grant, only an authenticated routing result. Subsequent API calls re-check rights.
 SELECT 'RESOLVED' AS outcome,c AS case_id,cl AS client_id,t AS target_id,purpose_value AS purpose,rev AS resolved_revision;
END//

CREATE PROCEDURE revoke_qr_reference(IN p_org CHAR(36),IN p_case CHAR(36),IN p_client CHAR(36),IN p_link CHAR(36),IN p_actor CHAR(36),IN p_reason VARCHAR(1000))
SQL SECURITY DEFINER
BEGIN
 DECLARE l CHAR(36);
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
 START TRANSACTION;
 IF p_reason IS NULL OR CHAR_LENGTH(TRIM(p_reason))=0 OR NOT fact_has_permission(p_org,p_case,p_actor,'qr.revoke') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='QR_REVOKE_FORBIDDEN'; END IF;
 SELECT link_id INTO l FROM qr_access_links WHERE organization_id=p_org AND case_id=p_case AND client_id=p_client AND link_id=p_link FOR UPDATE;
 IF l IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='QR_REVOKE_FORBIDDEN'; END IF;
 INSERT INTO qr_link_revocations(organization_id,case_id,client_id,link_id,reason,recorded_by) VALUES(p_org,p_case,p_client,p_link,p_reason,p_actor);
 INSERT INTO audit_log(organization_id,case_id,actor_membership_id,action_code,result_code) VALUES(p_org,p_case,p_actor,'qr.revoke','accepted');
 COMMIT;
END//
DELIMITER ;
