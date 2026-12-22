-- Migration 013: privacy evidence, separate insurance policies and checked field reuse.
-- Datenschutz-Nachweise, Einzelverträge und geprüfte Datenübernahme.
SET NAMES utf8mb4;
SET time_zone='+00:00';

-- Scope of consent is not a blanket authorization; informational receipt is not consent.
CREATE TABLE privacy_notice_records (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 notice_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 notice_document_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 version_label VARCHAR(100) NOT NULL,
 delivered_at DATETIME(6) NOT NULL,
 delivery_method ENUM('paper','portal','conversation','other') NOT NULL,
 acknowledgement ENUM('not_requested','acknowledged','declined','unknown') NOT NULL,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 PRIMARY KEY (organization_id,case_id,client_id,notice_id),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases(organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships(organization_id,membership_id),
 FOREIGN KEY (organization_id,case_id,notice_document_id) REFERENCES documents(organization_id,case_id,document_id)
) ENGINE=InnoDB;

-- Human-reviewed evidence only. No automatic authorization, transmission or medical/legal verdict.
CREATE TABLE disclosure_review_versions (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 review_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 revision BIGINT UNSIGNED NOT NULL,
 source_authority_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recipient_authority_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 recipient_office BOOLEAN NOT NULL DEFAULT TRUE,
 purpose VARCHAR(700) NOT NULL,
 data_categories VARCHAR(1000) NOT NULL,
 health_data BOOLEAN NOT NULL DEFAULT TRUE,
 legal_basis_art6 VARCHAR(150),
 legal_basis_art9 VARCHAR(150),
 secrecy_basis ENUM('patient_release','representative_release','statutory','other','unresolved') NOT NULL,
 decision_maker ENUM('client','guardian','statutory','undetermined') NOT NULL,
 decision_capacity ENUM('capable','not_capable_for_this_decision','not_assessed','not_applicable') NOT NULL DEFAULT 'not_assessed',
 capacity_evidence VARCHAR(1000),
 order_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 order_revision INT UNSIGNED,
 scope_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin,
 evidence_document_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 validity_from DATETIME(6) NOT NULL,
 validity_until DATETIME(6),
 status ENUM('pending','reviewed','refused','revoked','expired') NOT NULL,
 review_reason VARCHAR(1000) NOT NULL,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 PRIMARY KEY (organization_id,case_id,client_id,review_id,revision),
 CHECK (revision>0 AND CHAR_LENGTH(TRIM(purpose))>0 AND CHAR_LENGTH(TRIM(data_categories))>0 AND CHAR_LENGTH(TRIM(review_reason))>0),
 CHECK ((recipient_office=1 AND recipient_authority_id IS NULL) OR (recipient_office=0 AND recipient_authority_id IS NOT NULL AND source_authority_id<>recipient_authority_id)),
 CHECK (validity_until IS NULL OR validity_until>validity_from),
 CHECK ((order_id IS NULL AND order_revision IS NULL AND scope_code IS NULL) OR (order_id IS NOT NULL AND order_revision IS NOT NULL AND scope_code IS NOT NULL)),
 CHECK (status<>'reviewed' OR (secrecy_basis<>'unresolved' AND decision_maker<>'undetermined' AND legal_basis_art6 IS NOT NULL AND CHAR_LENGTH(TRIM(legal_basis_art6))>0 AND (health_data=0 OR (legal_basis_art9 IS NOT NULL AND CHAR_LENGTH(TRIM(legal_basis_art9))>0)) AND evidence_document_id IS NOT NULL)),
 CHECK (status<>'reviewed' OR secrecy_basis<>'patient_release' OR (decision_maker='client' AND decision_capacity='capable')),
 CHECK (status<>'reviewed' OR secrecy_basis<>'representative_release' OR (decision_maker='guardian' AND decision_capacity='not_capable_for_this_decision' AND capacity_evidence IS NOT NULL AND CHAR_LENGTH(TRIM(capacity_evidence))>0 AND order_id IS NOT NULL)),
 CHECK (status<>'reviewed' OR decision_maker<>'guardian' OR (decision_capacity='not_capable_for_this_decision' AND capacity_evidence IS NOT NULL AND CHAR_LENGTH(TRIM(capacity_evidence))>0 AND order_id IS NOT NULL)),
 CHECK (status<>'reviewed' OR secrecy_basis<>'statutory' OR decision_maker='statutory'),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases(organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships(organization_id,membership_id),
 FOREIGN KEY (organization_id,case_id,evidence_document_id) REFERENCES documents(organization_id,case_id,document_id),
 FOREIGN KEY (source_authority_id) REFERENCES authorities(authority_id),
 FOREIGN KEY (recipient_authority_id) REFERENCES authorities(authority_id),
 FOREIGN KEY (organization_id,client_id,order_id,order_revision,case_id) REFERENCES court_order_revisions(organization_id,client_id,order_id,revision,case_id),
 FOREIGN KEY (organization_id,client_id,order_id,order_revision,scope_code) REFERENCES court_order_scopes(organization_id,client_id,order_id,revision,scope_code)
) ENGINE=InnoDB;

CREATE TABLE insurance_type_catalog (
 insurance_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 label_de VARCHAR(240) NOT NULL,
 label_en VARCHAR(240) NOT NULL,
 active BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;
INSERT INTO insurance_type_catalog(insurance_code,label_de,label_en) VALUES
 ('personal_liability','Privathaftpflicht','Personal liability'),
 ('pet_owner_liability','Tierhalterhaftpflicht','Pet owner liability'),
 ('pet_health','Tierkrankenversicherung','Pet health insurance'),
 ('household_contents','Hausrat','Household contents'),
 ('legal_expenses','Rechtsschutz','Legal expenses'),
 ('motor_vehicle','Kfz-Versicherung','Motor vehicle insurance'),
 ('health','Krankenversicherung','Health insurance'),
 ('long_term_care','Pflegeversicherung','Long-term care insurance'),
 ('accident','Unfallversicherung','Accident insurance'),
 ('life','Lebensversicherung','Life insurance'),
 ('other','Sonstige Versicherung','Other insurance');

-- One distinctly identified contract and revision, not one policy per insurer.
-- Provider and policy reference live in client_contract_versions; no duplicate copies.
CREATE TABLE insurance_contract_details (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 record_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 revision BIGINT UNSIGNED NOT NULL,
 insurance_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 insured_subject_kind ENUM('person','animal','property','vehicle','other') NOT NULL,
 insured_subject_ref VARCHAR(240) NOT NULL,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 PRIMARY KEY (organization_id,case_id,client_id,record_id,revision),
 CHECK (CHAR_LENGTH(TRIM(insured_subject_ref))>0),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases(organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships(organization_id,membership_id),
 FOREIGN KEY (organization_id,case_id,client_id,record_id,revision) REFERENCES client_contract_versions(organization_id,case_id,client_id,record_id,revision),
 FOREIGN KEY (insurance_code) REFERENCES insurance_type_catalog(insurance_code)
) ENGINE=InnoDB;

-- Authority-only keys cannot distinguish several policies or claims at one insurer.
-- Keep history, disable unsafe generic reuse until explicit policy/claim context exists.
UPDATE form_reuse_policies SET active=0 WHERE data_key IN ('insurance.policy_number','insurance.claim_number');

-- A comparison refers to exact immutable source and target revisions.
CREATE TABLE form_transfer_events (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 event_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 application_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 fill_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 target_revision BIGINT UNSIGNED NOT NULL,
 source_series_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 source_revision BIGINT UNSIGNED NOT NULL,
 field_code VARCHAR(100) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 as_of_date DATE NOT NULL,
 outcome ENUM('copied','matched','conflict_pending','kept_target','used_source') NOT NULL,
 reason VARCHAR(1000),
 result_revision BIGINT UNSIGNED,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 PRIMARY KEY (organization_id,case_id,client_id,event_id),
 CHECK (outcome NOT IN ('kept_target','used_source') OR (reason IS NOT NULL AND CHAR_LENGTH(TRIM(reason))>0)),
 CHECK ((outcome IN ('copied','used_source') AND result_revision IS NOT NULL AND result_revision=target_revision+1) OR (outcome NOT IN ('copied','used_source') AND result_revision IS NULL)),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases(organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships(organization_id,membership_id),
 FOREIGN KEY (organization_id,case_id,application_id,fill_id,target_revision) REFERENCES form_fill_revisions(organization_id,case_id,application_id,fill_id,revision),
 FOREIGN KEY (organization_id,case_id,application_id,fill_id,result_revision) REFERENCES form_fill_revisions(organization_id,case_id,application_id,fill_id,revision),
 FOREIGN KEY (organization_id,client_id,source_series_id,source_revision) REFERENCES client_fact_revisions(organization_id,client_id,series_id,revision)
) ENGINE=InnoDB;

DELIMITER //
CREATE TRIGGER privacy_notice_insert BEFORE INSERT ON privacy_notice_records FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'privacy.record') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRIVACY_FORBIDDEN'; END IF;
END//
CREATE TRIGGER disclosure_review_insert BEFORE INSERT ON disclosure_review_versions FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'privacy.record') OR (NEW.health_data=1 AND NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'health.write')) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRIVACY_FORBIDDEN'; END IF;
 IF NEW.status='reviewed' AND NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'privacy.review') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRIVACY_REVIEW_FORBIDDEN'; END IF;
 IF NEW.status='reviewed' AND NEW.decision_maker='guardian' AND NOT EXISTS (
 SELECT 1 FROM court_order_revisions o JOIN court_order_verifications v ON v.organization_id=o.organization_id AND v.client_id=o.client_id AND v.order_id=o.order_id AND v.revision=o.revision
 WHERE o.organization_id=NEW.organization_id AND o.case_id=NEW.case_id AND o.client_id=NEW.client_id AND o.order_id=NEW.order_id AND o.revision=NEW.order_revision
 AND o.decision_kind<>'termination' AND o.effective_from<=UTC_DATE() AND (o.effective_until IS NULL OR o.effective_until>=UTC_DATE())
 AND (NEW.health_data=0 OR NEW.scope_code='health')
 AND NOT EXISTS (SELECT 1 FROM court_order_revisions n WHERE n.organization_id=o.organization_id AND n.client_id=o.client_id AND n.order_id=o.order_id AND n.effective_from<=UTC_DATE() AND (n.effective_from>o.effective_from OR (n.effective_from=o.effective_from AND n.revision>o.revision)))
 ) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRIVACY_SCOPE_UNVERIFIED'; END IF;
 IF NEW.revision>1 AND NOT EXISTS (SELECT 1 FROM disclosure_review_versions p WHERE p.organization_id=NEW.organization_id AND p.case_id=NEW.case_id AND p.client_id=NEW.client_id AND p.review_id=NEW.review_id AND p.revision=NEW.revision-1 AND p.source_authority_id=NEW.source_authority_id AND p.recipient_office=NEW.recipient_office AND (p.recipient_authority_id<=>NEW.recipient_authority_id) AND BINARY p.purpose=BINARY NEW.purpose AND BINARY p.data_categories=BINARY NEW.data_categories AND p.health_data=NEW.health_data AND p.status NOT IN ('revoked','refused','expired')) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRIVACY_REVIEW_CONTEXT_CHANGED'; END IF;
END//
CREATE TRIGGER insurance_details_insert BEFORE INSERT ON insurance_contract_details FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'contracts.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='INSURANCE_FORBIDDEN'; END IF;
 IF NOT EXISTS (SELECT 1 FROM client_contract_versions c WHERE c.organization_id=NEW.organization_id AND c.case_id=NEW.case_id AND c.client_id=NEW.client_id AND c.record_id=NEW.record_id AND c.revision=NEW.revision AND c.contract_kind='insurance' AND c.authority_id IS NOT NULL)
 OR NOT EXISTS (SELECT 1 FROM insurance_type_catalog WHERE insurance_code=NEW.insurance_code AND active=1) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='INSURANCE_CONTEXT_INVALID'; END IF;
END//
CREATE TRIGGER privacy_notice_no_update BEFORE UPDATE ON privacy_notice_records FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_REVIEW_HISTORY'; END//
CREATE TRIGGER privacy_notice_no_delete BEFORE DELETE ON privacy_notice_records FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_REVIEW_HISTORY'; END//
CREATE TRIGGER disclosure_review_no_update BEFORE UPDATE ON disclosure_review_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_REVIEW_HISTORY'; END//
CREATE TRIGGER disclosure_review_no_delete BEFORE DELETE ON disclosure_review_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_REVIEW_HISTORY'; END//
CREATE TRIGGER insurance_details_no_update BEFORE UPDATE ON insurance_contract_details FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_REVIEW_HISTORY'; END//
CREATE TRIGGER insurance_details_no_delete BEFORE DELETE ON insurance_contract_details FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_REVIEW_HISTORY'; END//
CREATE TRIGGER transfer_event_no_update BEFORE UPDATE ON form_transfer_events FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_REVIEW_HISTORY'; END//
CREATE TRIGGER transfer_event_no_delete BEFORE DELETE ON form_transfer_events FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_REVIEW_HISTORY'; END//

-- Trusted backend actor binding required; no direct raw table INSERT grants to service clients.
-- Only context-free confirmed facts are auto-copied; authority, period and contract contexts
-- need separately verified target bindings (not guessed by field label).
CREATE TRIGGER form_output_transfer_conflicts BEFORE INSERT ON form_outputs FOR EACH ROW
BEGIN
 IF EXISTS (
 SELECT 1 FROM form_transfer_events e
 WHERE e.organization_id=NEW.organization_id AND e.case_id=NEW.case_id AND e.application_id=NEW.application_id AND e.fill_id=NEW.fill_id AND e.target_revision<=NEW.revision AND e.outcome='conflict_pending'
 AND NOT EXISTS (SELECT 1 FROM form_transfer_events n WHERE n.organization_id=e.organization_id AND n.case_id=e.case_id AND n.client_id=e.client_id AND n.application_id=e.application_id AND n.fill_id=e.fill_id AND n.source_series_id=e.source_series_id AND BINARY n.field_code=BINARY e.field_code AND n.target_revision<=NEW.revision AND n.outcome<>'conflict_pending' AND (n.recorded_at>e.recorded_at OR (n.recorded_at=e.recorded_at AND n.event_id>e.event_id)))
 ) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='FORM_TRANSFER_CONFLICT_OPEN'; END IF;
END//
CREATE PROCEDURE transfer_verified_form_field(
 IN p_org CHAR(36), IN p_case CHAR(36), IN p_client CHAR(36), IN p_app CHAR(36), IN p_fill CHAR(36), IN p_target_rev BIGINT UNSIGNED,
 IN p_series CHAR(36), IN p_source_rev BIGINT UNSIGNED, IN p_field VARCHAR(100), IN p_as_of DATE,
 IN p_actor CHAR(36), IN p_event CHAR(36), IN p_action VARCHAR(20), IN p_reason VARCHAR(1000)
)
SQL SECURITY DEFINER
main: BEGIN
 DECLARE v_locked CHAR(36);
 DECLARE v_template CHAR(36);
 DECLARE v_key VARCHAR(100);
 DECLARE v_scope VARCHAR(20);
 DECLARE v_context VARCHAR(20);
 DECLARE v_case CHAR(36);
 DECLARE v_app CHAR(36);
 DECLARE v_source_case CHAR(36);
 DECLARE v_source_rev BIGINT UNSIGNED;
 DECLARE v_latest BIGINT UNSIGNED;
 DECLARE v_status VARCHAR(20);
 DECLARE v_expiry DATE;
 DECLARE v_sensitive BOOLEAN;
 DECLARE v_src JSON;
 DECLARE v_target JSON;
 DECLARE v_existing JSON;
 DECLARE v_outcome VARCHAR(25);
 DECLARE v_result BIGINT UNSIGNED DEFAULT NULL;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
 START TRANSACTION;
 IF p_as_of IS NULL OR p_as_of>UTC_DATE() OR p_action IS NULL OR p_action NOT IN ('auto','keep_target','use_source') OR p_target_rev IS NULL OR p_source_rev IS NULL OR p_field IS NULL OR p_event IS NULL OR NOT EXISTS(SELECT 1 FROM cases WHERE organization_id=p_org AND case_id=p_case AND client_id=p_client)
 OR NOT fact_has_permission(p_org,p_case,p_actor,'facts.read') OR NOT fact_has_permission(p_org,p_case,p_actor,'forms.transfer')
 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='TRANSFER_FORBIDDEN'; END IF;
 SELECT application_id INTO v_locked FROM applications WHERE organization_id=p_org AND case_id=p_case AND application_id=p_app FOR UPDATE;
 IF v_locked IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='TRANSFER_FORBIDDEN'; END IF;
 SELECT MAX(revision) INTO v_latest FROM form_fill_revisions WHERE organization_id=p_org AND case_id=p_case AND application_id=p_app AND fill_id=p_fill;
 IF v_latest IS NULL OR v_latest<>p_target_rev THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='TRANSFER_TARGET_STALE'; END IF;
 SELECT template_id,field_values INTO v_template,v_target FROM form_fill_revisions WHERE organization_id=p_org AND case_id=p_case AND application_id=p_app AND fill_id=p_fill AND revision=p_target_rev FOR UPDATE;
 IF NOT EXISTS(SELECT 1 FROM form_template_approvals WHERE organization_id=p_org AND template_id=v_template AND withdrawn_at IS NULL FOR UPDATE) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='FORM_NOT_APPROVED'; END IF;
 SELECT s.data_key,s.reuse_scope,s.context_kind,s.case_id,s.application_id,f.sensitive_flag
 INTO v_key,v_scope,v_context,v_case,v_app,v_sensitive FROM client_fact_series s JOIN form_reuse_policies p ON p.data_key=s.data_key AND p.active=1 JOIN form_data_fields f ON f.data_key=s.data_key
 WHERE s.organization_id=p_org AND s.client_id=p_client AND s.series_id=p_series FOR UPDATE;
 IF v_key IS NULL OR v_context<>'none' OR (v_scope<>'client' AND NOT (v_case<=>p_case)) OR (v_scope='application' AND NOT (v_app<=>p_app)) OR NOT EXISTS (SELECT 1 FROM form_template_fields f WHERE f.template_id=v_template AND BINARY f.field_code=BINARY p_field AND f.data_key=v_key AND f.field_owner='applicant' AND f.render_mode<>'unsupported') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='TRANSFER_CONTEXT_MISMATCH'; END IF;
 SELECT revision,source_case_id,fact_status,effective_until,value_json INTO v_source_rev,v_source_case,v_status,v_expiry,v_src FROM client_fact_revisions
 WHERE organization_id=p_org AND client_id=p_client AND series_id=p_series AND effective_from<=p_as_of ORDER BY effective_from DESC,revision DESC LIMIT 1;
 IF v_source_rev IS NULL OR v_source_rev<>p_source_rev OR v_status<>'confirmed' OR (v_expiry IS NOT NULL AND v_expiry<p_as_of) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='TRANSFER_SOURCE_STALE'; END IF;
 IF NOT fact_has_permission(p_org,v_source_case,p_actor,'facts.read') OR (v_sensitive=1 AND (NOT fact_has_permission(p_org,p_case,p_actor,'forms.sensitive.transfer') OR NOT fact_has_permission(p_org,v_source_case,p_actor,'forms.sensitive.transfer'))) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='TRANSFER_SOURCE_FORBIDDEN'; END IF;
 SET v_existing=JSON_EXTRACT(v_target,CONCAT('$.',JSON_QUOTE(p_field)));
 IF p_action='auto' THEN
  IF v_existing IS NULL THEN SET v_outcome='copied';
  ELSEIF CAST(v_existing AS CHAR) COLLATE utf8mb4_bin = CAST(v_src AS CHAR) COLLATE utf8mb4_bin THEN SET v_outcome='matched';
  ELSE SET v_outcome='conflict_pending'; END IF;
 ELSE
  IF NOT fact_has_permission(p_org,p_case,p_actor,'forms.transfer.resolve') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='TRANSFER_RESOLUTION_FORBIDDEN'; END IF;
  IF p_reason IS NULL OR CHAR_LENGTH(TRIM(p_reason))=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='TRANSFER_REASON_REQUIRED'; END IF;
  IF v_existing IS NULL OR CAST(v_existing AS CHAR) COLLATE utf8mb4_bin = CAST(v_src AS CHAR) COLLATE utf8mb4_bin OR NOT EXISTS (SELECT 1 FROM form_transfer_events e WHERE e.organization_id=p_org AND e.case_id=p_case AND e.client_id=p_client AND e.application_id=p_app AND e.fill_id=p_fill AND e.target_revision=p_target_rev AND e.source_series_id=p_series AND e.source_revision=p_source_rev AND BINARY e.field_code=BINARY p_field AND e.as_of_date=p_as_of AND e.outcome='conflict_pending')
  OR EXISTS (SELECT 1 FROM form_transfer_events e WHERE e.organization_id=p_org AND e.case_id=p_case AND e.client_id=p_client AND e.application_id=p_app AND e.fill_id=p_fill AND e.target_revision=p_target_rev AND e.source_series_id=p_series AND e.source_revision=p_source_rev AND BINARY e.field_code=BINARY p_field AND e.as_of_date=p_as_of AND e.outcome IN ('kept_target','used_source')) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='TRANSFER_CONFLICT_NOT_OPEN'; END IF;
  SET v_outcome=IF(p_action='keep_target','kept_target','used_source');
 END IF;
 IF v_outcome IN ('copied','used_source') THEN
  SET v_result=p_target_rev+1;
  INSERT INTO form_fill_revisions(organization_id,case_id,application_id,fill_id,revision,template_id,field_values,recorded_by) VALUES(p_org,p_case,p_app,p_fill,v_result,v_template,JSON_SET(v_target,CONCAT('$.',JSON_QUOTE(p_field)),v_src),p_actor);
 END IF;
 INSERT INTO form_transfer_events(organization_id,case_id,client_id,event_id,application_id,fill_id,target_revision,source_series_id,source_revision,field_code,as_of_date,outcome,reason,result_revision,recorded_by)
 VALUES(p_org,p_case,p_client,p_event,p_app,p_fill,p_target_rev,p_series,p_source_rev,p_field,p_as_of,v_outcome,IF(p_action='auto',NULL,p_reason),v_result,p_actor);
 INSERT INTO audit_log(organization_id,case_id,actor_membership_id,action_code,result_code) VALUES(p_org,p_case,p_actor,'forms.transfer',v_outcome);
 COMMIT;
 SELECT v_outcome AS outcome,v_result AS result_revision;
END//
DELIMITER ;
