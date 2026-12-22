-- Migration 010: confirmed, reusable semantic facts with scope and provenance.
-- Bestätigte, wiederverwendbare Daten mit Gültigkeit und Herkunft.
SET NAMES utf8mb4;
SET time_zone='+00:00';

CREATE TABLE form_reuse_policies (
 data_key VARCHAR(100) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 reuse_scope ENUM('client','case','application') NOT NULL,
 context_kind ENUM('none','period','authority') NOT NULL,
 active BOOLEAN NOT NULL DEFAULT TRUE,
 UNIQUE KEY uq_reuse_policy_shape (data_key,reuse_scope,context_kind),
 FOREIGN KEY (data_key) REFERENCES form_data_fields(data_key)
) ENGINE=InnoDB;
INSERT INTO form_reuse_policies(data_key,reuse_scope,context_kind) VALUES
 ('person.given_name','client','none'),
 ('person.family_name','client','none'),
 ('person.birth_date','client','none'),
 ('address.street','client','none'),
 ('address.house_number','client','none'),
 ('address.postal_code','client','none'),
 ('address.locality','client','none'),
 ('contact.phone','client','none'),
 ('contact.email','client','none'),
 ('case.reference','case','authority'),
 ('benefit.bg_number','case','authority'),
 ('benefit.period_end','application','none'),
 ('finance.iban','case','none'),
 ('finance.income_minor','case','period'),
 ('housing.rent_minor','case','period'),
 ('housing.lives_alone','case','none'),
 ('insurance.member_number','case','authority'),
 ('tax.id_number','client','none'),
 ('tax.number','case','authority'),
 ('tax.year','application','period'),
 ('tax.gross_wage_minor','application','period'),
 ('tax.wage_tax_minor','application','period'),
 ('tax.solidarity_minor','application','period'),
 ('tax.church_tax_minor','application','period'),
 ('tax.pension_minor','application','period'),
 ('tax.insurance_minor','application','period'),
 ('tax.expenses_minor','application','period'),
 ('insurance.policy_number','case','authority'),
 ('insurance.claim_number','case','authority');

-- Only facts about the actual client, not partners/children/third parties.
CREATE TABLE client_fact_series (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 series_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 data_key VARCHAR(100) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 reuse_scope ENUM('client','case','application') NOT NULL,
 context_kind ENUM('none','period','authority') NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 application_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 authority_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 period_from DATE,
 period_until DATE,
 case_key CHAR(36) CHARACTER SET ascii COLLATE ascii_bin GENERATED ALWAYS AS (COALESCE(case_id,'00000000-0000-0000-0000-000000000000')) STORED,
 app_key CHAR(36) CHARACTER SET ascii COLLATE ascii_bin GENERATED ALWAYS AS (COALESCE(application_id,'00000000-0000-0000-0000-000000000000')) STORED,
 authority_key CHAR(36) CHARACTER SET ascii COLLATE ascii_bin GENERATED ALWAYS AS (COALESCE(authority_id,'00000000-0000-0000-0000-000000000000')) STORED,
 period_start_key DATE GENERATED ALWAYS AS (COALESCE(period_from,'1000-01-01')) STORED,
 period_end_key DATE GENERATED ALWAYS AS (COALESCE(period_until,'1000-01-01')) STORED,
 PRIMARY KEY (organization_id,client_id,series_id),
 UNIQUE KEY uq_fact_context (organization_id,client_id,data_key,case_key,app_key,authority_key,period_start_key,period_end_key),
 CHECK ((reuse_scope='client' AND case_id IS NULL AND application_id IS NULL) OR (reuse_scope='case' AND case_id IS NOT NULL AND application_id IS NULL) OR (reuse_scope='application' AND case_id IS NOT NULL AND application_id IS NOT NULL)),
 CHECK ((context_kind='none' AND period_from IS NULL AND period_until IS NULL AND authority_id IS NULL)
 OR (context_kind='period' AND period_from IS NOT NULL AND period_until IS NOT NULL AND period_until>=period_from AND authority_id IS NULL)
 OR (context_kind='authority' AND authority_id IS NOT NULL AND period_from IS NULL AND period_until IS NULL)),
 FOREIGN KEY (organization_id,client_id) REFERENCES clients(organization_id,client_id),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases(organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,case_id,application_id) REFERENCES applications(organization_id,case_id,application_id),
 FOREIGN KEY (authority_id) REFERENCES authorities(authority_id),
 FOREIGN KEY (data_key,reuse_scope,context_kind) REFERENCES form_reuse_policies(data_key,reuse_scope,context_kind)
) ENGINE=InnoDB;

CREATE TABLE client_fact_revisions (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 series_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 revision BIGINT UNSIGNED NOT NULL,
 effective_from DATE NOT NULL,
 effective_until DATE,
 fact_status ENUM('confirmed','withdrawn') NOT NULL,
 value_json JSON,
 source_kind ENUM('manual','form') NOT NULL,
 source_case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 source_application_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 source_fill_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 source_fill_revision BIGINT UNSIGNED,
 source_field_code VARCHAR(100) CHARACTER SET ascii COLLATE ascii_bin,
 verified_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 PRIMARY KEY (organization_id,client_id,series_id,revision),
 INDEX ix_fact_validity (organization_id,client_id,series_id,effective_from,revision),
 CHECK (revision>0 AND (effective_until IS NULL OR effective_until>=effective_from)),
 CHECK ((fact_status='confirmed' AND value_json IS NOT NULL AND JSON_TYPE(value_json) IN ('STRING','INTEGER','BOOLEAN')) OR (fact_status='withdrawn' AND value_json IS NULL AND effective_until IS NULL)),
 CHECK ((source_kind='manual' AND source_application_id IS NULL AND source_fill_id IS NULL AND source_fill_revision IS NULL AND source_field_code IS NULL) OR
 (source_kind='form' AND fact_status='confirmed' AND source_application_id IS NOT NULL AND source_fill_id IS NOT NULL AND source_fill_revision IS NOT NULL AND source_field_code IS NOT NULL)),
 FOREIGN KEY (organization_id,client_id,series_id) REFERENCES client_fact_series(organization_id,client_id,series_id),
 FOREIGN KEY (organization_id,source_case_id,client_id) REFERENCES cases(organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,source_case_id,source_application_id,source_fill_id,source_fill_revision) REFERENCES form_fill_revisions(organization_id,case_id,application_id,fill_id,revision),
 FOREIGN KEY (organization_id,verified_by) REFERENCES memberships(organization_id,membership_id)
) ENGINE=InnoDB;

DELIMITER //
CREATE TRIGGER fact_series_no_update BEFORE UPDATE ON client_fact_series FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_FACT_CONTEXT'; END//
CREATE TRIGGER fact_series_no_delete BEFORE DELETE ON client_fact_series FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_FACT_CONTEXT'; END//
CREATE TRIGGER fact_revision_no_update BEFORE UPDATE ON client_fact_revisions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_FACT_HISTORY'; END//
CREATE TRIGGER fact_revision_no_delete BEFORE DELETE ON client_fact_revisions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_FACT_HISTORY'; END//

-- Internal permission helper; authenticated actor supplied only by trusted backend.
CREATE FUNCTION fact_has_permission(p_org CHAR(36),p_case CHAR(36),p_actor CHAR(36),p_permission VARCHAR(40))
RETURNS BOOLEAN READS SQL DATA SQL SECURITY DEFINER
BEGIN
 RETURN EXISTS(SELECT 1 FROM case_permissions p JOIN memberships m ON m.organization_id=p.organization_id AND m.membership_id=p.membership_id JOIN users u ON u.user_id=m.user_id WHERE p.organization_id=p_org AND p.case_id=p_case AND p.membership_id=p_actor AND p.permission_code=p_permission AND p.revoked_at IS NULL AND p.valid_from<=UTC_TIMESTAMP(6) AND (p.valid_until IS NULL OR p.valid_until>UTC_TIMESTAMP(6)) AND u.is_active=1);
END//

-- Creates an empty series; scope and context are enforced by the policy and foreign keys.
CREATE PROCEDURE create_client_fact_series(
 IN p_org CHAR(36), IN p_client CHAR(36), IN p_series CHAR(36), IN p_key VARCHAR(100),
 IN p_actor CHAR(36), IN p_source_case CHAR(36), IN p_case CHAR(36), IN p_app CHAR(36),
 IN p_authority CHAR(36), IN p_period_from DATE, IN p_period_until DATE
)
SQL SECURITY DEFINER
BEGIN
 DECLARE v_scope VARCHAR(20);
 DECLARE v_context VARCHAR(20);
 SELECT reuse_scope,context_kind INTO v_scope,v_context FROM form_reuse_policies WHERE data_key=p_key AND active=1;
 IF v_scope IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='FACT_POLICY_UNAVAILABLE'; END IF;
 IF NOT EXISTS(SELECT 1 FROM cases WHERE organization_id=p_org AND case_id=p_source_case AND client_id=p_client)
 OR NOT fact_has_permission(p_org,p_source_case,p_actor,'facts.confirm')
 OR (v_scope='client' AND NOT fact_has_permission(p_org,p_source_case,p_actor,'facts.share'))
 OR (v_scope<>'client' AND NOT (p_case<=>p_source_case))
 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='FACT_FORBIDDEN'; END IF;
 INSERT INTO client_fact_series(organization_id,client_id,series_id,data_key,reuse_scope,context_kind,case_id,application_id,authority_id,period_from,period_until)
 VALUES(p_org,p_client,p_series,p_key,v_scope,v_context,p_case,p_app,p_authority,p_period_from,p_period_until);
END//

CREATE PROCEDURE append_client_fact(
 IN p_org CHAR(36), IN p_client CHAR(36), IN p_series CHAR(36), IN p_expected_revision BIGINT UNSIGNED,
 IN p_actor CHAR(36), IN p_effective_from DATE, IN p_effective_until DATE, IN p_status VARCHAR(20), IN p_value JSON,
 IN p_source_case CHAR(36), IN p_source_app CHAR(36), IN p_source_fill CHAR(36), IN p_source_revision BIGINT UNSIGNED, IN p_source_field VARCHAR(100)
)
SQL SECURITY DEFINER
main: BEGIN
 DECLARE v_key VARCHAR(100);
 DECLARE v_scope VARCHAR(20);
 DECLARE v_case CHAR(36);
 DECLARE v_app CHAR(36);
 DECLARE v_type VARCHAR(20);
 DECLARE v_rev BIGINT UNSIGNED;
 DECLARE v_source_value JSON;
 DECLARE v_kind VARCHAR(10);
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
 START TRANSACTION;
 SELECT s.data_key,s.reuse_scope,s.case_id,s.application_id,f.data_type INTO v_key,v_scope,v_case,v_app,v_type
 FROM client_fact_series s JOIN form_data_fields f ON f.data_key=s.data_key JOIN form_reuse_policies p ON p.data_key=s.data_key AND p.active=1
 WHERE s.organization_id=p_org AND s.client_id=p_client AND s.series_id=p_series FOR UPDATE;
 IF v_key IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='FACT_POLICY_UNAVAILABLE'; END IF;
 IF NOT EXISTS(SELECT 1 FROM cases WHERE organization_id=p_org AND case_id=p_source_case AND client_id=p_client)
 OR NOT fact_has_permission(p_org,p_source_case,p_actor,'facts.confirm')
 OR (v_scope='client' AND NOT fact_has_permission(p_org,p_source_case,p_actor,'facts.share'))
 OR (v_scope<>'client' AND NOT (v_case<=>p_source_case))
 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='FACT_FORBIDDEN'; END IF;
 SELECT COALESCE(MAX(revision),0) INTO v_rev FROM client_fact_revisions WHERE organization_id=p_org AND client_id=p_client AND series_id=p_series;
 IF p_expected_revision IS NULL OR p_expected_revision<>v_rev THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='FACT_REVISION_CONFLICT'; END IF;
 IF p_status IS NULL OR p_status NOT IN ('confirmed','withdrawn') OR p_effective_from IS NULL OR
 (p_status='withdrawn' AND (p_value IS NOT NULL OR p_effective_until IS NOT NULL)) OR
 (p_status='confirmed' AND (p_value IS NULL OR JSON_TYPE(p_value)<>CASE v_type WHEN 'integer' THEN 'INTEGER' WHEN 'boolean' THEN 'BOOLEAN' ELSE 'STRING' END))
 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='FACT_INVALID_VALUE'; END IF;
 IF p_status='confirmed' AND v_type='date' AND NOT COALESCE((JSON_UNQUOTE(p_value) REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2} THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='FACT_INVALID_DATE'; END IF;
 SET v_kind='manual';
 IF p_source_app IS NOT NULL OR p_source_fill IS NOT NULL OR p_source_revision IS NOT NULL OR p_source_field IS NOT NULL THEN
 SET v_kind='form';
 IF p_status<>'confirmed' OR p_source_app IS NULL OR p_source_fill IS NULL OR p_source_revision IS NULL OR p_source_field IS NULL OR (v_scope='application' AND NOT (p_source_app<=>v_app)) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='FACT_SOURCE_INVALID'; END IF;
 SELECT JSON_EXTRACT(r.field_values,CONCAT('$.',JSON_QUOTE(p_source_field))) INTO v_source_value
 FROM form_fill_revisions r JOIN form_template_fields f ON f.template_id=r.template_id AND f.field_code=p_source_field AND f.data_key=v_key AND f.field_owner='applicant'
 JOIN form_template_approvals a ON a.organization_id=r.organization_id AND a.template_id=r.template_id AND a.withdrawn_at IS NULL
 WHERE r.organization_id=p_org AND r.case_id=p_source_case AND r.application_id=p_source_app AND r.fill_id=p_source_fill AND r.revision=p_source_revision;
 IF v_source_value IS NULL OR NOT (CAST(v_source_value AS CHAR) COLLATE utf8mb4_bin <=> CAST(p_value AS CHAR) COLLATE utf8mb4_bin) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='FACT_SOURCE_INVALID'; END IF;
 END IF;
 INSERT INTO client_fact_revisions(organization_id,client_id,series_id,revision,effective_from,effective_until,fact_status,value_json,source_kind,source_case_id,source_application_id,source_fill_id,source_fill_revision,source_field_code,verified_by)
 VALUES(p_org,p_client,p_series,v_rev+1,p_effective_from,p_effective_until,p_status,p_value,v_kind,p_source_case,p_source_app,p_source_fill,p_source_revision,p_source_field,p_actor);
 INSERT INTO audit_log(organization_id,case_id,actor_membership_id,action_code,result_code) VALUES(p_org,p_source_case,p_actor,'facts.append','accepted');
 COMMIT;
 SELECT v_rev+1 AS revision;
END//

-- Rank by business validity first, not entry time. Expiry/withdrawal does not resurrect older values.
CREATE PROCEDURE get_client_fact_as_of(
 IN p_org CHAR(36), IN p_client CHAR(36), IN p_series CHAR(36), IN p_actor CHAR(36),
 IN p_target_case CHAR(36), IN p_target_app CHAR(36), IN p_authority CHAR(36),
 IN p_period_from DATE, IN p_period_until DATE, IN p_as_of DATE
)
SQL SECURITY DEFINER
main: BEGIN
 DECLARE v_scope VARCHAR(20);
 DECLARE v_case CHAR(36);
 DECLARE v_app CHAR(36);
 DECLARE v_authority CHAR(36);
 DECLARE v_from DATE;
 DECLARE v_until DATE;
 DECLARE v_rev BIGINT UNSIGNED;
 DECLARE v_source_case CHAR(36);
 DECLARE v_status VARCHAR(20);
 DECLARE v_expiry DATE;
 IF p_as_of IS NULL OR NOT EXISTS(SELECT 1 FROM cases WHERE organization_id=p_org AND case_id=p_target_case AND client_id=p_client)
 OR NOT fact_has_permission(p_org,p_target_case,p_actor,'facts.read')
 OR (p_target_app IS NOT NULL AND NOT EXISTS(SELECT 1 FROM applications WHERE organization_id=p_org AND case_id=p_target_case AND application_id=p_target_app))
 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='FACT_FORBIDDEN'; END IF;
 SELECT s.reuse_scope,s.case_id,s.application_id,s.authority_id,s.period_from,s.period_until
 INTO v_scope,v_case,v_app,v_authority,v_from,v_until
 FROM client_fact_series s JOIN form_reuse_policies p ON p.data_key=s.data_key AND p.active=1
 WHERE s.organization_id=p_org AND s.client_id=p_client AND s.series_id=p_series;
 IF v_scope IS NULL OR (v_scope<>'client' AND NOT (v_case<=>p_target_case)) OR (v_scope='application' AND NOT (v_app<=>p_target_app))
 OR NOT (v_authority<=>p_authority) OR NOT (v_from<=>p_period_from) OR NOT (v_until<=>p_period_until)
 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='FACT_CONTEXT_MISMATCH'; END IF;
 SELECT revision,source_case_id,fact_status,effective_until INTO v_rev,v_source_case,v_status,v_expiry
 FROM client_fact_revisions WHERE organization_id=p_org AND client_id=p_client AND series_id=p_series AND effective_from<=p_as_of
 ORDER BY effective_from DESC,revision DESC LIMIT 1;
 IF v_rev IS NULL OR v_status<>'confirmed' OR (v_expiry IS NOT NULL AND v_expiry<p_as_of) THEN
 SELECT 'NO_CURRENT_VALUE' AS outcome;
 LEAVE main;
 END IF;
 IF NOT fact_has_permission(p_org,v_source_case,p_actor,'facts.read') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='FACT_SOURCE_FORBIDDEN'; END IF;
 SELECT 'CANDIDATE' AS outcome,r.revision,r.value_json,r.effective_from,r.effective_until,r.source_kind,r.source_case_id
 FROM client_fact_revisions r WHERE r.organization_id=p_org AND r.client_id=p_client AND r.series_id=p_series AND r.revision=v_rev;
END//
DELIMITER ;
 AND DATE_FORMAT(STR_TO_DATE(JSON_UNQUOTE(p_value),'%Y-%m-%d'),'%Y-%m-%d')=JSON_UNQUOTE(p_value)),FALSE) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='FACT_INVALID_DATE'; END IF;
 SET v_kind='manual';
 IF p_source_app IS NOT NULL OR p_source_fill IS NOT NULL OR p_source_revision IS NOT NULL OR p_source_field IS NOT NULL THEN
 SET v_kind='form';
 IF p_status<>'confirmed' OR p_source_app IS NULL OR p_source_fill IS NULL OR p_source_revision IS NULL OR p_source_field IS NULL OR (v_scope='application' AND NOT (p_source_app<=>v_app)) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='FACT_SOURCE_INVALID'; END IF;
 SELECT JSON_EXTRACT(r.field_values,CONCAT('$.',JSON_QUOTE(p_source_field))) INTO v_source_value
 FROM form_fill_revisions r JOIN form_template_fields f ON f.template_id=r.template_id AND f.field_code=p_source_field AND f.data_key=v_key AND f.field_owner='applicant'
 JOIN form_template_approvals a ON a.organization_id=r.organization_id AND a.template_id=r.template_id AND a.withdrawn_at IS NULL
 WHERE r.organization_id=p_org AND r.case_id=p_source_case AND r.application_id=p_source_app AND r.fill_id=p_source_fill AND r.revision=p_source_revision;
 IF v_source_value IS NULL OR NOT (CAST(v_source_value AS CHAR) COLLATE utf8mb4_bin <=> CAST(p_value AS CHAR) COLLATE utf8mb4_bin) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='FACT_SOURCE_INVALID'; END IF;
 END IF;
 INSERT INTO client_fact_revisions(organization_id,client_id,series_id,revision,effective_from,effective_until,fact_status,value_json,source_kind,source_case_id,source_application_id,source_fill_id,source_fill_revision,source_field_code,verified_by)
 VALUES(p_org,p_client,p_series,v_rev+1,p_effective_from,p_effective_until,p_status,p_value,v_kind,p_source_case,p_source_app,p_source_fill,p_source_revision,p_source_field,p_actor);
 INSERT INTO audit_log(organization_id,case_id,actor_membership_id,action_code,result_code) VALUES(p_org,p_source_case,p_actor,'facts.append','accepted');
 COMMIT;
 SELECT v_rev+1 AS revision;
END//

-- Rank by business validity first, not entry time. Expiry/withdrawal does not resurrect older values.
CREATE PROCEDURE get_client_fact_as_of(
 IN p_org CHAR(36), IN p_client CHAR(36), IN p_series CHAR(36), IN p_actor CHAR(36),
 IN p_target_case CHAR(36), IN p_target_app CHAR(36), IN p_authority CHAR(36),
 IN p_period_from DATE, IN p_period_until DATE, IN p_as_of DATE
)
SQL SECURITY DEFINER
main: BEGIN
 DECLARE v_scope VARCHAR(20);
 DECLARE v_case CHAR(36);
 DECLARE v_app CHAR(36);
 DECLARE v_authority CHAR(36);
 DECLARE v_from DATE;
 DECLARE v_until DATE;
 DECLARE v_rev BIGINT UNSIGNED;
 DECLARE v_source_case CHAR(36);
 DECLARE v_status VARCHAR(20);
 DECLARE v_expiry DATE;
 IF p_as_of IS NULL OR NOT EXISTS(SELECT 1 FROM cases WHERE organization_id=p_org AND case_id=p_target_case AND client_id=p_client)
 OR NOT fact_has_permission(p_org,p_target_case,p_actor,'facts.read')
 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='FACT_FORBIDDEN'; END IF;
 SELECT s.reuse_scope,s.case_id,s.application_id,s.authority_id,s.period_from,s.period_until
 INTO v_scope,v_case,v_app,v_authority,v_from,v_until
 FROM client_fact_series s JOIN form_reuse_policies p ON p.data_key=s.data_key AND p.active=1
 WHERE s.organization_id=p_org AND s.client_id=p_client AND s.series_id=p_series;
 IF v_scope IS NULL OR (v_scope<>'client' AND NOT (v_case<=>p_target_case)) OR (v_scope='application' AND NOT (v_app<=>p_target_app))
 OR NOT (v_authority<=>p_authority) OR NOT (v_from<=>p_period_from) OR NOT (v_until<=>p_period_until)
 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='FACT_CONTEXT_MISMATCH'; END IF;
 SELECT revision,source_case_id,fact_status,effective_until INTO v_rev,v_source_case,v_status,v_expiry
 FROM client_fact_revisions WHERE organization_id=p_org AND client_id=p_client AND series_id=p_series AND effective_from<=p_as_of
 ORDER BY effective_from DESC,revision DESC LIMIT 1;
 IF v_rev IS NULL OR v_status<>'confirmed' OR (v_expiry IS NOT NULL AND v_expiry<p_as_of) THEN
 SELECT 'NO_CURRENT_VALUE' AS outcome;
 LEAVE main;
 END IF;
 IF NOT fact_has_permission(p_org,v_source_case,p_actor,'facts.read') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='FACT_SOURCE_FORBIDDEN'; END IF;
 SELECT 'CANDIDATE' AS outcome,r.revision,r.value_json,r.effective_from,r.effective_until,r.source_kind,r.source_case_id
 FROM client_fact_revisions r WHERE r.organization_id=p_org AND r.client_id=p_client AND r.series_id=p_series AND r.revision=v_rev;
END//
DELIMITER ;
