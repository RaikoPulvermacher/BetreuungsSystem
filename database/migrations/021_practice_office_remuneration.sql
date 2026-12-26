-- BetreuungsSystem | MySQL 8.4 / InnoDB | Separate office accounts, ledger and remuneration allocations
-- Additive migration; no real data, DROP or UPDATE of existing tables.
-- Trusted backend must bind recorded_by to authenticated actor; no direct end-user SQL access.
SET NAMES utf8mb4;
SET time_zone='+00:00';

CREATE TABLE practice_office_accounts (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 account_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 currency CHAR(3) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT 'EUR',
 account_label VARCHAR(200) NOT NULL,
 masked_account_ref VARCHAR(20) NULL,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 PRIMARY KEY (organization_id,account_id),
 UNIQUE (organization_id,account_id,currency),
 FOREIGN KEY (organization_id) REFERENCES organizations (organization_id)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_office_accounts_bi BEFORE INSERT ON practice_office_accounts FOR EACH ROW
BEGIN
 IF NOT practice_has_office_permission(NEW.organization_id,NEW.recorded_by,'office.finance.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_OFFICE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_practice_office_accounts_bu BEFORE UPDATE ON practice_office_accounts FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_office_accounts_bd BEFORE DELETE ON practice_office_accounts FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE practice_office_ledger_entries (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 account_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 entry_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 currency CHAR(3) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT 'EUR',
 booked_on DATE NOT NULL,
 amount_minor BIGINT NOT NULL,
 external_ref VARCHAR(150) CHARACTER SET ascii COLLATE ascii_bin NULL,
 description VARCHAR(500) NULL,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 PRIMARY KEY (organization_id,account_id,entry_id),
 UNIQUE (organization_id,account_id,entry_id,currency),
 UNIQUE (organization_id,account_id,external_ref),
 CHECK (amount_minor<>0),
 FOREIGN KEY (organization_id,account_id,currency) REFERENCES practice_office_accounts (organization_id,account_id,currency)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_office_ledger_entries_bi BEFORE INSERT ON practice_office_ledger_entries FOR EACH ROW
BEGIN
 IF NOT practice_has_office_permission(NEW.organization_id,NEW.recorded_by,'office.finance.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_OFFICE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_practice_office_ledger_entries_bu BEFORE UPDATE ON practice_office_ledger_entries FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_office_ledger_entries_bd BEFORE DELETE ON practice_office_ledger_entries FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE practice_remuneration_claims (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 claim_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 currency CHAR(3) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT 'EUR',
 period_from DATE NOT NULL,
 period_until DATE NOT NULL,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 PRIMARY KEY (organization_id,claim_id),
 UNIQUE (organization_id,claim_id,currency),
 UNIQUE (organization_id,claim_id,case_id,client_id),
 CHECK (period_until>=period_from),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_remuneration_claims_bi BEFORE INSERT ON practice_remuneration_claims FOR EACH ROW
BEGIN
 IF NOT practice_has_office_permission(NEW.organization_id,NEW.recorded_by,'office.finance.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_OFFICE_FORBIDDEN'; END IF;
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'remuneration.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_practice_remuneration_claims_bu BEFORE UPDATE ON practice_remuneration_claims FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_remuneration_claims_bd BEFORE DELETE ON practice_remuneration_claims FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE practice_remuneration_revisions (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 claim_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 claim_status ENUM('draft','submitted','assessed','rejected','cancelled') NOT NULL,
 claimed_minor BIGINT UNSIGNED NOT NULL,
 assessed_minor BIGINT UNSIGNED NULL,
 source_document_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NULL,
 reference_number VARCHAR(150) NULL,
 CHECK (claim_status<>'assessed' OR assessed_minor IS NOT NULL),
 valid_from DATE NOT NULL,
 valid_until DATE NULL,
 CHECK (valid_until IS NULL OR valid_until>=valid_from),
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 revision BIGINT UNSIGNED NOT NULL,
 predecessor_revision BIGINT UNSIGNED NULL,
 PRIMARY KEY (organization_id,claim_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,claim_id,predecessor_revision) REFERENCES practice_remuneration_revisions (organization_id,claim_id,revision),
 FOREIGN KEY (organization_id) REFERENCES organizations (organization_id),
 FOREIGN KEY (organization_id,claim_id,case_id,client_id) REFERENCES practice_remuneration_claims (organization_id,claim_id,case_id,client_id),
 FOREIGN KEY (organization_id,case_id,source_document_id) REFERENCES documents (organization_id,case_id,document_id)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_remuneration_revisions_bi BEFORE INSERT ON practice_remuneration_revisions FOR EACH ROW
BEGIN
 IF NOT practice_has_office_permission(NEW.organization_id,NEW.recorded_by,'office.finance.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_OFFICE_FORBIDDEN'; END IF;
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'remuneration.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_practice_remuneration_revisions_bu BEFORE UPDATE ON practice_remuneration_revisions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_remuneration_revisions_bd BEFORE DELETE ON practice_remuneration_revisions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE practice_remuneration_allocations (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 allocation_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 claim_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 account_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 entry_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 currency CHAR(3) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT 'EUR',
 amount_minor BIGINT NOT NULL,
 reverses_allocation_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NULL,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 PRIMARY KEY (organization_id,allocation_id),
 UNIQUE (organization_id,allocation_id,claim_id,account_id,entry_id,currency),
 UNIQUE (organization_id,reverses_allocation_id),
 CHECK ((amount_minor>0 AND reverses_allocation_id IS NULL) OR (amount_minor<0 AND reverses_allocation_id IS NOT NULL)),
 FOREIGN KEY (organization_id,claim_id,currency) REFERENCES practice_remuneration_claims (organization_id,claim_id,currency),
 FOREIGN KEY (organization_id,account_id,entry_id,currency) REFERENCES practice_office_ledger_entries (organization_id,account_id,entry_id,currency),
 FOREIGN KEY (organization_id,reverses_allocation_id,claim_id,account_id,entry_id,currency) REFERENCES practice_remuneration_allocations (organization_id,allocation_id,claim_id,account_id,entry_id,currency)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_remuneration_allocations_bi BEFORE INSERT ON practice_remuneration_allocations FOR EACH ROW
BEGIN
 IF NOT practice_has_office_permission(NEW.organization_id,NEW.recorded_by,'office.finance.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_OFFICE_FORBIDDEN'; END IF;
 IF NOT EXISTS(SELECT 1 FROM practice_remuneration_claims c WHERE c.organization_id=NEW.organization_id AND c.claim_id=NEW.claim_id AND fact_has_permission(c.organization_id,c.case_id,NEW.recorded_by,'remuneration.write')) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_ALLOCATION_CONTEXT'; END IF;
END//

CREATE TRIGGER bp_practice_remuneration_allocations_bu BEFORE UPDATE ON practice_remuneration_allocations FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_remuneration_allocations_bd BEFORE DELETE ON practice_remuneration_allocations FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

DELIMITER //
CREATE PROCEDURE practice_allocate_remuneration(IN p_org CHAR(36),IN p_alloc CHAR(36),IN p_claim CHAR(36),IN p_account CHAR(36),IN p_entry CHAR(36),IN p_amount BIGINT,IN p_currency CHAR(3),IN p_reverse CHAR(36),IN p_actor CHAR(36)) SQL SECURITY DEFINER
BEGIN
 DECLARE v_payment BIGINT DEFAULT NULL; DECLARE v_claim CHAR(36) DEFAULT NULL; DECLARE v_case CHAR(36) DEFAULT NULL; DECLARE v_assessed BIGINT UNSIGNED DEFAULT NULL; DECLARE v_claim_sum DECIMAL(30,0) DEFAULT 0; DECLARE v_payment_sum DECIMAL(30,0) DEFAULT 0; DECLARE v_old BIGINT DEFAULT NULL;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
 START TRANSACTION;
 IF NOT practice_has_office_permission(p_org,p_actor,'office.finance.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_OFFICE_FORBIDDEN'; END IF;
 SELECT amount_minor INTO v_payment FROM practice_office_ledger_entries WHERE organization_id=p_org AND account_id=p_account AND entry_id=p_entry AND currency=p_currency FOR UPDATE;
 SELECT claim_id,case_id INTO v_claim,v_case FROM practice_remuneration_claims WHERE organization_id=p_org AND claim_id=p_claim AND currency=p_currency FOR UPDATE;
 IF v_payment IS NULL OR v_payment<=0 OR v_claim IS NULL OR NOT fact_has_permission(p_org,v_case,p_actor,'remuneration.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_ALLOCATION_CONTEXT'; END IF;
 SELECT assessed_minor INTO v_assessed FROM practice_remuneration_revisions WHERE organization_id=p_org AND claim_id=p_claim AND claim_status='assessed' AND revision=(SELECT MAX(revision) FROM practice_remuneration_revisions WHERE organization_id=p_org AND claim_id=p_claim);
 SELECT COALESCE(SUM(amount_minor),0) INTO v_payment_sum FROM practice_remuneration_allocations WHERE organization_id=p_org AND account_id=p_account AND entry_id=p_entry;
 SELECT COALESCE(SUM(amount_minor),0) INTO v_claim_sum FROM practice_remuneration_allocations WHERE organization_id=p_org AND claim_id=p_claim;
 IF p_reverse IS NULL THEN
 IF p_amount IS NULL OR p_amount<=0 OR v_assessed IS NULL OR v_payment_sum+p_amount>v_payment OR v_claim_sum+p_amount>v_assessed THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_ALLOCATION_AMOUNT'; END IF;
 ELSE
 SELECT amount_minor INTO v_old FROM practice_remuneration_allocations WHERE organization_id=p_org AND allocation_id=p_reverse AND claim_id=p_claim AND account_id=p_account AND entry_id=p_entry AND currency=p_currency;
 IF v_old IS NULL OR v_old<=0 OR p_amount IS NULL OR p_amount<>-v_old OR v_claim_sum+p_amount<0 OR v_payment_sum+p_amount<0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_ALLOCATION_REVERSAL'; END IF;
 END IF;
 INSERT INTO practice_remuneration_allocations(organization_id,allocation_id,claim_id,account_id,entry_id,currency,amount_minor,reverses_allocation_id,recorded_by) VALUES(p_org,p_alloc,p_claim,p_account,p_entry,p_currency,p_amount,p_reverse,p_actor);
 COMMIT;
END//
DELIMITER ;

CREATE SQL SECURITY INVOKER VIEW practice_remuneration_balances AS SELECT c.organization_id,c.claim_id,c.case_id,c.client_id,c.currency,r.claim_status,r.claimed_minor,r.assessed_minor,COALESCE(a.allocated_minor,0) AS allocated_minor,CAST(r.assessed_minor AS DECIMAL(30,0))-COALESCE(a.allocated_minor,0) AS open_minor FROM practice_remuneration_claims c JOIN practice_remuneration_revisions r ON r.organization_id=c.organization_id AND r.claim_id=c.claim_id LEFT JOIN (SELECT organization_id,claim_id,SUM(amount_minor) AS allocated_minor FROM practice_remuneration_allocations GROUP BY organization_id,claim_id) a ON a.organization_id=c.organization_id AND a.claim_id=c.claim_id WHERE NOT EXISTS(SELECT 1 FROM practice_remuneration_revisions n WHERE n.organization_id=r.organization_id AND n.claim_id=r.claim_id AND n.revision>r.revision);
