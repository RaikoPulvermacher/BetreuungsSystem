-- BetreuungsSystem | MySQL 8.4 / InnoDB | Client participation, private drafts, share review and report sources
-- Additive migration; no real data, DROP or UPDATE of existing tables.
-- Trusted backend must bind recorded_by to authenticated actor; no direct end-user SQL access.
SET NAMES utf8mb4;
SET time_zone='+00:00';

CREATE TABLE practice_client_identity_versions (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_membership_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 binding_state ENUM('confirmed','revoked') NOT NULL,
 reason VARCHAR(500) NOT NULL,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 revision BIGINT UNSIGNED NOT NULL,
 predecessor_revision BIGINT UNSIGNED NULL,
 PRIMARY KEY (organization_id,case_id,client_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,case_id,client_id,predecessor_revision) REFERENCES practice_client_identity_versions (organization_id,case_id,client_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,client_membership_id) REFERENCES memberships (organization_id,membership_id)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_client_identity_versions_bi BEFORE INSERT ON practice_client_identity_versions FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'identity.bind') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_practice_client_identity_versions_bu BEFORE UPDATE ON practice_client_identity_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_client_identity_versions_bd BEFORE DELETE ON practice_client_identity_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

DELIMITER //
CREATE FUNCTION practice_is_client_actor(p_org CHAR(36),p_case CHAR(36),p_client CHAR(36),p_actor CHAR(36)) RETURNS BOOLEAN READS SQL DATA SQL SECURITY DEFINER
BEGIN
 RETURN EXISTS(SELECT 1 FROM practice_client_identity_versions b JOIN memberships m ON m.organization_id=b.organization_id AND m.membership_id=b.client_membership_id JOIN users u ON u.user_id=m.user_id WHERE b.organization_id=p_org AND b.case_id=p_case AND b.client_id=p_client AND b.client_membership_id=p_actor AND b.binding_state='confirmed' AND u.is_active=1 AND NOT EXISTS(SELECT 1 FROM practice_client_identity_versions n WHERE n.organization_id=b.organization_id AND n.case_id=b.case_id AND n.client_id=b.client_id AND n.revision>b.revision));
END//
DELIMITER ;

CREATE TABLE practice_private_drafts (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 draft_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 owner_membership_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 draft_kind VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 PRIMARY KEY (organization_id,case_id,client_id,draft_id),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,owner_membership_id) REFERENCES memberships (organization_id,membership_id)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_private_drafts_bi BEFORE INSERT ON practice_private_drafts FOR EACH ROW
BEGIN
 IF NOT practice_is_client_actor(NEW.organization_id,NEW.case_id,NEW.client_id,NEW.recorded_by) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_PRIVATE_OWNER_REQUIRED'; END IF;
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'private.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
 IF NEW.owner_membership_id<>NEW.recorded_by THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_PRIVATE_OWNER_REQUIRED'; END IF;
END//

CREATE TRIGGER bp_practice_private_drafts_bu BEFORE UPDATE ON practice_private_drafts FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_private_drafts_bd BEFORE DELETE ON practice_private_drafts FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE practice_private_draft_versions (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 draft_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 protected_storage_ref VARCHAR(250) NOT NULL,
 content_hash BINARY(32) NOT NULL,
 draft_state ENUM('draft','withdrawn') NOT NULL,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 revision BIGINT UNSIGNED NOT NULL,
 predecessor_revision BIGINT UNSIGNED NULL,
 PRIMARY KEY (organization_id,case_id,client_id,draft_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,case_id,client_id,draft_id,predecessor_revision) REFERENCES practice_private_draft_versions (organization_id,case_id,client_id,draft_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,case_id,client_id,draft_id) REFERENCES practice_private_drafts (organization_id,case_id,client_id,draft_id)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_private_draft_versions_bi BEFORE INSERT ON practice_private_draft_versions FOR EACH ROW
BEGIN
 IF NOT practice_is_client_actor(NEW.organization_id,NEW.case_id,NEW.client_id,NEW.recorded_by) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_PRIVATE_OWNER_REQUIRED'; END IF;
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'private.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
 IF NOT EXISTS(SELECT 1 FROM practice_private_drafts d WHERE d.organization_id=NEW.organization_id AND d.case_id=NEW.case_id AND d.client_id=NEW.client_id AND d.draft_id=NEW.draft_id AND d.owner_membership_id=NEW.recorded_by) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_PRIVATE_OWNER_REQUIRED'; END IF;
END//

CREATE TRIGGER bp_practice_private_draft_versions_bu BEFORE UPDATE ON practice_private_draft_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_private_draft_versions_bd BEFORE DELETE ON practice_private_draft_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE practice_private_share_versions (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 share_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 draft_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 draft_revision BIGINT UNSIGNED NOT NULL,
 recipient_membership_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 share_state ENUM('released','revoked') NOT NULL,
 purpose VARCHAR(500) NOT NULL,
 expires_at DATETIME(6) NULL,
 CHECK (share_state<>'released' OR expires_at IS NOT NULL),
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 revision BIGINT UNSIGNED NOT NULL,
 predecessor_revision BIGINT UNSIGNED NULL,
 PRIMARY KEY (organization_id,case_id,client_id,share_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,case_id,client_id,share_id,predecessor_revision) REFERENCES practice_private_share_versions (organization_id,case_id,client_id,share_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,case_id,client_id,draft_id,draft_revision) REFERENCES practice_private_draft_versions (organization_id,case_id,client_id,draft_id,revision),
 FOREIGN KEY (organization_id,recipient_membership_id) REFERENCES memberships (organization_id,membership_id)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_private_share_versions_bi BEFORE INSERT ON practice_private_share_versions FOR EACH ROW
BEGIN
 IF NOT practice_is_client_actor(NEW.organization_id,NEW.case_id,NEW.client_id,NEW.recorded_by) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_PRIVATE_OWNER_REQUIRED'; END IF;
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'private.share') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
 IF NOT EXISTS(SELECT 1 FROM practice_private_drafts d WHERE d.organization_id=NEW.organization_id AND d.case_id=NEW.case_id AND d.client_id=NEW.client_id AND d.draft_id=NEW.draft_id AND d.owner_membership_id=NEW.recorded_by) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_PRIVATE_OWNER_REQUIRED'; END IF;
END//

CREATE TRIGGER bp_practice_private_share_versions_bu BEFORE UPDATE ON practice_private_share_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_private_share_versions_bd BEFORE DELETE ON practice_private_share_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

DELIMITER //
CREATE PROCEDURE practice_get_private_draft(IN p_org CHAR(36),IN p_case CHAR(36),IN p_client CHAR(36),IN p_draft CHAR(36),IN p_revision BIGINT UNSIGNED,IN p_actor CHAR(36)) SQL SECURITY DEFINER
BEGIN
 IF NOT EXISTS(SELECT 1 FROM practice_private_drafts d WHERE d.organization_id=p_org AND d.case_id=p_case AND d.client_id=p_client AND d.draft_id=p_draft AND practice_is_client_actor(p_org,p_case,p_client,d.owner_membership_id) AND ((d.owner_membership_id=p_actor AND fact_has_permission(p_org,p_case,p_actor,'private.read')) OR (fact_has_permission(p_org,p_case,p_actor,'private.read.shared') AND EXISTS(SELECT 1 FROM practice_private_share_versions s WHERE s.organization_id=p_org AND s.case_id=p_case AND s.client_id=p_client AND s.draft_id=p_draft AND s.draft_revision=p_revision AND s.recipient_membership_id=p_actor AND s.share_state='released' AND s.expires_at>UTC_TIMESTAMP(6) AND NOT EXISTS(SELECT 1 FROM practice_private_share_versions n WHERE n.organization_id=s.organization_id AND n.case_id=s.case_id AND n.client_id=s.client_id AND n.share_id=s.share_id AND n.revision>s.revision))))) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_PRIVATE_READ_FORBIDDEN'; END IF;
 SELECT v.draft_id,v.revision,v.protected_storage_ref,HEX(v.content_hash) AS content_hash_hex FROM practice_private_draft_versions v WHERE v.organization_id=p_org AND v.case_id=p_case AND v.client_id=p_client AND v.draft_id=p_draft AND v.revision=p_revision AND v.draft_state='draft' AND NOT EXISTS(SELECT 1 FROM practice_private_draft_versions n WHERE n.organization_id=v.organization_id AND n.case_id=v.case_id AND n.client_id=v.client_id AND n.draft_id=v.draft_id AND n.revision>v.revision AND n.draft_state='withdrawn');
END//
DELIMITER ;

CREATE TABLE practice_client_goal_versions (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 goal_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 goal_label VARCHAR(240) NOT NULL,
 client_wish TEXT NULL,
 support_plan TEXT NULL,
 goal_state ENUM('proposed','agreed','in_progress','achieved','withdrawn') NOT NULL,
 review_due DATE NULL,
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
 PRIMARY KEY (organization_id,case_id,client_id,goal_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,case_id,client_id,goal_id,predecessor_revision) REFERENCES practice_client_goal_versions (organization_id,case_id,client_id,goal_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_client_goal_versions_bi BEFORE INSERT ON practice_client_goal_versions FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'profile.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_practice_client_goal_versions_bu BEFORE UPDATE ON practice_client_goal_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_client_goal_versions_bd BEFORE DELETE ON practice_client_goal_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE practice_case_sharing_versions (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 share_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 module_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recipient_membership_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 sharing_decision ENUM('released','restricted','revoked') NOT NULL,
 reason VARCHAR(500) NOT NULL,
 review_at DATETIME(6) NOT NULL,
 valid_from DATE NOT NULL,
 valid_until DATE NULL,
 CHECK (valid_until IS NULL OR valid_until>=valid_from),
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 revision BIGINT UNSIGNED NOT NULL,
 predecessor_revision BIGINT UNSIGNED NULL,
 PRIMARY KEY (organization_id,case_id,client_id,share_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,case_id,client_id,share_id,predecessor_revision) REFERENCES practice_case_sharing_versions (organization_id,case_id,client_id,share_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id),
 FOREIGN KEY (module_code) REFERENCES module_catalog (module_code),
 FOREIGN KEY (organization_id,recipient_membership_id) REFERENCES memberships (organization_id,membership_id)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_case_sharing_versions_bi BEFORE INSERT ON practice_case_sharing_versions FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'portal.share') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_practice_case_sharing_versions_bu BEFORE UPDATE ON practice_case_sharing_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_case_sharing_versions_bd BEFORE DELETE ON practice_case_sharing_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE practice_transient_media_jobs (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 job_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 job_kind VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 temporary_object_key VARCHAR(250) NOT NULL,
 expires_at DATETIME(6) NOT NULL,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 PRIMARY KEY (organization_id,case_id,client_id,job_id),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_transient_media_jobs_bi BEFORE INSERT ON practice_transient_media_jobs FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'notes.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
 IF NEW.expires_at<=UTC_TIMESTAMP(6) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_MEDIA_EXPIRY'; END IF;
END//

DELIMITER ;

CREATE TABLE practice_note_versions (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 note_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 note_kind ENUM('case','telephone','visit','other') NOT NULL,
 note_state ENUM('draft','reviewed','withdrawn') NOT NULL,
 note_text TEXT NOT NULL,
 reviewed_at DATETIME(6) NULL,
 CHECK (note_state<>'reviewed' OR reviewed_at IS NOT NULL),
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
 PRIMARY KEY (organization_id,case_id,client_id,note_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,case_id,client_id,note_id,predecessor_revision) REFERENCES practice_note_versions (organization_id,case_id,client_id,note_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_note_versions_bi BEFORE INSERT ON practice_note_versions FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'notes.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
 IF NEW.note_state='reviewed' AND NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'notes.review') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_NOTE_REVIEW_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_practice_note_versions_bu BEFORE UPDATE ON practice_note_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_note_versions_bd BEFORE DELETE ON practice_note_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE practice_report_versions (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 report_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 period_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 period_revision BIGINT UNSIGNED NOT NULL,
 report_state ENUM('draft','reviewed','released','withdrawn') NOT NULL,
 report_text TEXT NOT NULL,
 reviewed_at DATETIME(6) NULL,
 CHECK (report_state NOT IN ('reviewed','released') OR reviewed_at IS NOT NULL),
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
 PRIMARY KEY (organization_id,case_id,client_id,report_id,revision),
 CHECK ((revision=1 AND predecessor_revision IS NULL) OR (revision>1 AND predecessor_revision IS NOT NULL AND predecessor_revision=revision-1)),
 FOREIGN KEY (organization_id,case_id,client_id,report_id,predecessor_revision) REFERENCES practice_report_versions (organization_id,case_id,client_id,report_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id) REFERENCES cases (organization_id,case_id,client_id),
 FOREIGN KEY (organization_id,case_id,client_id,period_id,period_revision) REFERENCES practice_report_periods (organization_id,case_id,client_id,period_id,revision)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_report_versions_bi BEFORE INSERT ON practice_report_versions FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'reports.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
 IF NEW.report_state IN ('reviewed','released') AND NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'reports.review') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_REPORT_REVIEW_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_practice_report_versions_bu BEFORE UPDATE ON practice_report_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_report_versions_bd BEFORE DELETE ON practice_report_versions FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE practice_report_note_sources (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 report_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 note_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 report_revision BIGINT UNSIGNED NOT NULL,
 note_revision BIGINT UNSIGNED NOT NULL,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 PRIMARY KEY (organization_id,case_id,client_id,report_id,report_revision,note_id,note_revision),
 FOREIGN KEY (organization_id,case_id,client_id,report_id,report_revision) REFERENCES practice_report_versions (organization_id,case_id,client_id,report_id,revision),
 FOREIGN KEY (organization_id,case_id,client_id,note_id,note_revision) REFERENCES practice_note_versions (organization_id,case_id,client_id,note_id,revision)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_report_note_sources_bi BEFORE INSERT ON practice_report_note_sources FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'reports.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
 IF NOT EXISTS(SELECT 1 FROM practice_note_versions n WHERE n.organization_id=NEW.organization_id AND n.case_id=NEW.case_id AND n.client_id=NEW.client_id AND n.note_id=NEW.note_id AND n.revision=NEW.note_revision AND n.note_state='reviewed') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_UNREVIEWED_NOTE'; END IF;
END//

CREATE TRIGGER bp_practice_report_note_sources_bu BEFORE UPDATE ON practice_report_note_sources FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_report_note_sources_bd BEFORE DELETE ON practice_report_note_sources FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;

CREATE TABLE practice_report_document_sources (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 report_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 document_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 report_revision BIGINT UNSIGNED NOT NULL,
 source_locator VARCHAR(240) NOT NULL,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships (organization_id,membership_id),
 PRIMARY KEY (organization_id,case_id,client_id,report_id,report_revision,document_id,source_locator),
 FOREIGN KEY (organization_id,case_id,client_id,report_id,report_revision) REFERENCES practice_report_versions (organization_id,case_id,client_id,report_id,revision),
 FOREIGN KEY (organization_id,case_id,document_id) REFERENCES documents (organization_id,case_id,document_id)
) ENGINE=InnoDB;

DELIMITER //

CREATE TRIGGER bp_practice_report_document_sources_bi BEFORE INSERT ON practice_report_document_sources FOR EACH ROW
BEGIN
 IF NOT fact_has_permission(NEW.organization_id,NEW.case_id,NEW.recorded_by,'reports.write') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='PRACTICE_CASE_FORBIDDEN'; END IF;
END//

CREATE TRIGGER bp_practice_report_document_sources_bu BEFORE UPDATE ON practice_report_document_sources FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

CREATE TRIGGER bp_practice_report_document_sources_bd BEFORE DELETE ON practice_report_document_sources FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PRACTICE_HISTORY'; END//

DELIMITER ;
