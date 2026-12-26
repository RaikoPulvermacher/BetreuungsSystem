-- BetreuungsSystem | MySQL 8.4 / InnoDB | Client-side account management, reconciliation, evidence and inventory
-- Additive migration; no real data, DROP or UPDATE of existing tables.
-- Trusted backend must bind recorded_by to authenticated actor; no direct end-user SQL access.
SET NAMES utf8mb4;
SET time_zone='+00:00';

CREATE TABLE practice_account_management (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 record_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 account_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 management_mode ENUM('client','office','shared','unknown') NOT NULL,
 reason VARCHAR(500) NULL,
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
 PRIMARY KEY (organization_id,case_id,client_id,record_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,case_id,client_id,record_id,predecessor_revision) REFERENCES practice_account_management (organization_id,case_id,client_id,record_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,case_id,client_id,account_id) REFERENCES client_financial_accounts (organization_id,case_id,client_id,account_id)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_account_management_bi BEFORE INSERT ON practice_account_management FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'finance.ledger.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_practice_account_management_bu BEFORE UPDATE ON practice_account_management FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_account_management_bd BEFORE DELETE ON practice_account_management FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE practice_accounting_periods (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 period_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 account_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 currency CHAR(3) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT 'EUR',
 period_from DATE NOT NULL,
 period_until DATE NOT NULL,
 opening_balance_minor BIGINT NULL,
 closing_balance_minor BIGINT NULL,
 accounting_mode ENUM('full','reduced','self_managed','unknown') NOT NULL,
 period_status ENUM('open','reconciled','submitted','closed') NOT NULL,
 CHECK (period_until>=period_from),
 CHECK (period_status NOT IN ('reconciled','submitted','closed') OR (opening_balance_minor IS NOT NULL AND closing_balance_minor IS NOT NULL)),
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
 PRIMARY KEY (organization_id,case_id,client_id,period_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,case_id,client_id,period_id,predecessor_revision) REFERENCES practice_accounting_periods (organization_id,case_id,client_id,period_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,case_id,client_id,account_id,currency) REFERENCES client_financial_accounts (organization_id,case_id,client_id,account_id,currency)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_accounting_periods_bi BEFORE INSERT ON practice_accounting_periods FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'finance.ledger.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_practice_accounting_periods_bu BEFORE UPDATE ON practice_accounting_periods FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_accounting_periods_bd BEFORE DELETE ON practice_accounting_periods FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE practice_ledger_reconciliations (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 reconciliation_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 period_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 period_revision BIGINT UNSIGNED NOT NULL,
 account_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 entry_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 reconciliation_status ENUM('pending','matched','disputed','excluded') NOT NULL,
 reason VARCHAR(500) NULL,
 CHECK (reconciliation_status NOT IN ('disputed','excluded') OR reason IS NOT NULL),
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
 PRIMARY KEY (organization_id,case_id,client_id,reconciliation_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,case_id,client_id,reconciliation_id,predecessor_revision) REFERENCES practice_ledger_reconciliations (organization_id,case_id,client_id,reconciliation_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,case_id,client_id,period_id,period_revision) REFERENCES practice_accounting_periods (organization_id,case_id,client_id,period_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id,account_id,entry_id) REFERENCES client_ledger_entries (organization_id,case_id,client_id,account_id,entry_id)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_ledger_reconciliations_bi BEFORE INSERT ON practice_ledger_reconciliations FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'finance.ledger.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
 IF NOT EXISTS(SELECT 1 FROM practice_accounting_periods p JOIN client_ledger_entries e ON e.organization_id=p.organization_id AND e.case_id=p.case_id AND e.client_id=p.client_id AND e.account_id=p.account_id WHERE p.organization_id=NEW.organization_id AND p.case_id=NEW.case_id AND p.client_id=NEW.client_id AND p.period_id=NEW.period_id AND p.revision=NEW.period_revision AND p.account_id=NEW.account_id AND e.entry_id=NEW.entry_id AND e.booked_on BETWEEN p.period_from AND p.period_until) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_RECONCILIATION_CONTEXT'; END IF;
END//

CREATE TRIGGER bp_practice_ledger_reconciliations_bu BEFORE UPDATE ON practice_ledger_reconciliations FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_ledger_reconciliations_bd BEFORE DELETE ON practice_ledger_reconciliations FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE practice_ledger_evidence_links (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 link_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 account_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 entry_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 document_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 link_status ENUM('linked','withdrawn') NOT NULL,
 valid_from DATE NOT NULL,
 valid_until DATE NULL,
 CHECK (valid_until IS NULL OR valid_until>=valid_from),
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 revision BIGINT UNSIGNED NOT NULL,
 predecessor_revision BIGINT UNSIGNED NULL,
 PRIMARY KEY (organization_id,case_id,client_id,link_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,case_id,client_id,link_id,predecessor_revision) REFERENCES practice_ledger_evidence_links (organization_id,case_id,client_id,link_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,case_id,client_id,account_id,entry_id) REFERENCES client_ledger_entries (organization_id,case_id,client_id,account_id,entry_id),
 FOREIGN KEY (organization_id,case_id,document_id) REFERENCES documents (organization_id,case_id,document_id)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_ledger_evidence_links_bi BEFORE INSERT ON practice_ledger_evidence_links FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'finance.ledger.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_practice_ledger_evidence_links_bu BEFORE UPDATE ON practice_ledger_evidence_links FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_ledger_evidence_links_bd BEFORE DELETE ON practice_ledger_evidence_links FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE practice_ledger_evidence_status (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 record_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 account_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 entry_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 evidence_status ENUM('open','requested','provided','lost','not_required') NOT NULL,
 reason VARCHAR(500) NULL,
 CHECK (evidence_status NOT IN ('lost','not_required') OR reason IS NOT NULL),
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
 PRIMARY KEY (organization_id,case_id,client_id,record_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,case_id,client_id,record_id,predecessor_revision) REFERENCES practice_ledger_evidence_status (organization_id,case_id,client_id,record_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,case_id,client_id,account_id,entry_id) REFERENCES client_ledger_entries (organization_id,case_id,client_id,account_id,entry_id)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_ledger_evidence_status_bi BEFORE INSERT ON practice_ledger_evidence_status FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'finance.ledger.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_practice_ledger_evidence_status_bu BEFORE UPDATE ON practice_ledger_evidence_status FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_ledger_evidence_status_bd BEFORE DELETE ON practice_ledger_evidence_status FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE practice_inventory_details (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 record_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 position_revision BIGINT UNSIGNED NOT NULL,
 location_description VARCHAR(240) NULL,
 inventory_tag VARCHAR(80) NULL,
 acquired_on DATE NULL,
 condition_label VARCHAR(120) NULL,
 inventory_state ENUM('held','disposed','unknown') NOT NULL,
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
 PRIMARY KEY (organization_id,case_id,client_id,record_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,case_id,client_id,record_id,predecessor_revision) REFERENCES practice_inventory_details (organization_id,case_id,client_id,record_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,case_id,client_id,record_id,position_revision) REFERENCES client_financial_position_versions (organization_id,case_id,client_id,record_id,revision)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_inventory_details_bi BEFORE INSERT ON practice_inventory_details FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'finance.ledger.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
 IF NOT EXISTS(SELECT 1 FROM client_financial_position_versions p WHERE p.organization_id=NEW.organization_id AND p.case_id=NEW.case_id AND p.client_id=NEW.client_id AND p.record_id=NEW.record_id AND p.revision=NEW.position_revision AND p.position_kind='asset') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_INVENTORY_NOT_ASSET'; END IF;
END//

CREATE TRIGGER bp_practice_inventory_details_bu BEFORE UPDATE ON practice_inventory_details FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_inventory_details_bd BEFORE DELETE ON practice_inventory_details FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;
