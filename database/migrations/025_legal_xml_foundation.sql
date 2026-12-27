-- 025 · Legal XML foundation / Rechtsdatenfundament (DB-10, phase 2B)
-- MySQL 8.4. Additive only. Existing 001–024 migrations and field IDs unchanged.
-- No automated legal determination or production import. Reviewed rules remain in 023.
SET NAMES utf8mb4;
SET time_zone='+00:00';
CALL db_assert_integrity(TRUE);


CREATE TABLE legal_sources ( source_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 source_format ENUM('gii_xml','legaldocml_de','legaldocml','formex','other') NOT NULL,
 base_url VARCHAR(1000) NOT NULL,
 jurisdiction_code VARCHAR(60) NOT NULL,
 source_role ENUM('consolidation','promulgation','case_law','administrative','other') NOT NULL,
 import_enabled BOOLEAN NOT NULL DEFAULT FALSE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


CREATE TABLE legal_documents ( document_id CHAR(64) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 source_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 external_id VARCHAR(255) COLLATE utf8mb4_bin NOT NULL,
 document_kind ENUM('legislation','judgment','administrative','other') NOT NULL,
 law_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NULL,
 UNIQUE KEY uq_legal_document_source (source_code,external_id),
 CONSTRAINT fk_legal_document_source FOREIGN KEY (source_code) REFERENCES legal_sources(source_code),
 CONSTRAINT fk_legal_document_law FOREIGN KEY (law_code) REFERENCES legal_basis_catalog(law_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


CREATE TABLE legal_document_versions ( version_id CHAR(64) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 document_id CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 source_url VARCHAR(1000) NOT NULL,
 source_sha256 BINARY(32) NOT NULL,
 source_version VARCHAR(255) NULL,
 title VARCHAR(1000) NOT NULL,
 retrieval_method ENUM('download','local_file') NOT NULL,
 recorded_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 original_xml LONGBLOB NOT NULL,
 UNIQUE KEY uq_legal_version_bytes (document_id,source_sha256),
 CONSTRAINT fk_legal_version_document FOREIGN KEY (document_id) REFERENCES legal_documents(document_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


CREATE TABLE legal_nodes ( version_id CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 node_key CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 source_node_id VARCHAR(255) COLLATE utf8mb4_bin NOT NULL,
 parent_node_key CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NULL,
 ordinal_no INT UNSIGNED NOT NULL,
 node_kind VARCHAR(60) NOT NULL,
 citation_label VARCHAR(255) NULL,
 heading VARCHAR(1000) NULL,
 text_content LONGTEXT NOT NULL,
 PRIMARY KEY (version_id,node_key),
 UNIQUE KEY uq_legal_node_source (version_id,source_node_id),
 UNIQUE KEY uq_legal_node_order (version_id,ordinal_no),
 CONSTRAINT fk_legal_node_version FOREIGN KEY (version_id) REFERENCES legal_document_versions(version_id),
 CONSTRAINT fk_legal_node_parent FOREIGN KEY (version_id,parent_node_key) REFERENCES legal_nodes(version_id,node_key),
 CONSTRAINT ck_legal_node_parent CHECK (parent_node_key IS NULL OR parent_node_key<>node_key),
 CONSTRAINT ck_legal_node_order CHECK (ordinal_no>0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


CREATE TABLE legal_version_seals ( version_id CHAR(64) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 node_count INT UNSIGNED NOT NULL,
 recorded_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 CONSTRAINT fk_legal_seal_version FOREIGN KEY (version_id) REFERENCES legal_document_versions(version_id),
 CONSTRAINT ck_legal_seal_count CHECK (node_count>0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


CREATE TABLE legal_norm_validity_claims ( claim_id CHAR(64) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 version_id CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 node_key CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 valid_from DATE NOT NULL,
 valid_until DATE NULL,
 evidence_url VARCHAR(1000) NOT NULL,
 evidence_note VARCHAR(1000) NOT NULL,
 recorded_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 CONSTRAINT fk_legal_validity_node FOREIGN KEY (version_id,node_key) REFERENCES legal_nodes(version_id,node_key),
 CONSTRAINT ck_legal_validity_dates CHECK (valid_until IS NULL OR valid_until>=valid_from)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


CREATE TABLE legal_norm_relations ( relation_id CHAR(64) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 from_version_id CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 from_node_key CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 to_version_id CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 to_node_key CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 relation_kind ENUM('cites','implements','authorizes','amends','repeals','interprets','potential_conflict','specializes') NOT NULL,
 evidence_note VARCHAR(1000) NOT NULL,
 recorded_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 CONSTRAINT fk_legal_relation_from FOREIGN KEY (from_version_id,from_node_key) REFERENCES legal_nodes(version_id,node_key),
 CONSTRAINT fk_legal_relation_to FOREIGN KEY (to_version_id,to_node_key) REFERENCES legal_nodes(version_id,node_key),
 CONSTRAINT ck_legal_relation_self CHECK (from_version_id<>to_version_id OR from_node_key<>to_node_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


CREATE TABLE legal_form_norm_links ( link_id CHAR(64) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 version_id CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 node_key CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 form_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NULL,
 data_key VARCHAR(100) CHARACTER SET ascii COLLATE ascii_bin NULL,
 evidence_note VARCHAR(1000) NOT NULL,
 recorded_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 CONSTRAINT fk_legal_form_node FOREIGN KEY (version_id,node_key) REFERENCES legal_nodes(version_id,node_key),
 CONSTRAINT fk_legal_form_family FOREIGN KEY (form_code) REFERENCES form_families(form_code),
 CONSTRAINT fk_legal_data_field FOREIGN KEY (data_key) REFERENCES form_data_fields(data_key),
 CONSTRAINT ck_legal_form_target CHECK (form_code IS NOT NULL OR data_key IS NOT NULL)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


CREATE TABLE legal_rule_norm_links ( link_id CHAR(64) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 version_id CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 node_key CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 package_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 package_revision BIGINT UNSIGNED NOT NULL,
 rule_key VARCHAR(100) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 recorded_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 evidence_note VARCHAR(1000) NOT NULL,
 recorded_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 CONSTRAINT fk_legal_rule_node FOREIGN KEY (version_id,node_key) REFERENCES legal_nodes(version_id,node_key),
 CONSTRAINT fk_legal_rule_item FOREIGN KEY (organization_id,package_id,package_revision,rule_key) REFERENCES practice_rule_items(organization_id,package_id,package_revision,rule_key),
 CONSTRAINT fk_legal_rule_actor FOREIGN KEY (organization_id,recorded_by) REFERENCES memberships(organization_id,membership_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


CREATE TABLE legal_import_events ( event_id CHAR(64) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 source_code VARCHAR(60) CHARACTER SET ascii COLLATE ascii_bin NULL,
 recorded_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 severity ENUM('INFO','WARNING','ERROR') NOT NULL,
 error_code VARCHAR(48) CHARACTER SET ascii COLLATE ascii_bin NULL,
 document_id CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NULL,
 source_sha256 BINARY(32) NULL,
 detail VARCHAR(1000) NOT NULL,
 CONSTRAINT fk_legal_event_source FOREIGN KEY (source_code) REFERENCES legal_sources(source_code),
 CONSTRAINT ck_legal_event_diagnosis CHECK (severity='INFO' OR error_code IS NOT NULL)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- Existing law catalog is shared, not copied. Ground law is a catalog entry only.
INSERT INTO legal_basis_catalog(law_code,label_de,label_en,official_reference_url)
VALUES ('gg','Grundgesetz','Basic Law','https://www.gesetze-im-internet.de/gg/');
INSERT INTO legal_sources VALUES
 ('gii','gii_xml','https://www.gesetze-im-internet.de/','DE-BUND','consolidation',TRUE),
 ('neuris_norm','legaldocml_de','https://testphase.rechtsinformationen.bund.de/','DE-BUND','consolidation',FALSE),
 ('neuris_case','legaldocml','https://testphase.rechtsinformationen.bund.de/','DE-BUND','case_law',FALSE),
 ('eurlex','formex','https://eur-lex.europa.eu/','EU','other',FALSE);


DELIMITER //

CREATE TRIGGER bs_guard_t161_bi BEFORE INSERT ON legal_sources FOR EACH ROW
BEGIN

 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T161-V000-E001: integrity checks disabled';
 END IF;

END//

CREATE TRIGGER bs_guard_t161_bu BEFORE UPDATE ON legal_sources FOR EACH ROW
BEGIN

 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T161-V000-E001: integrity checks disabled';
 END IF;
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T161-V001-E012: immutable legal history';
END//

CREATE TRIGGER bs_guard_t161_bd BEFORE DELETE ON legal_sources FOR EACH ROW
BEGIN

 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T161-V000-E001: integrity checks disabled';
 END IF;
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T161-V001-E012: immutable legal history';
END//

CREATE TRIGGER bs_guard_t162_bi BEFORE INSERT ON legal_documents FOR EACH ROW
BEGIN

 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T162-V000-E001: integrity checks disabled';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM legal_sources WHERE source_code=NEW.source_code AND import_enabled=TRUE) THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T162-V002-E012: source not enabled'; END IF;
END//

CREATE TRIGGER bs_guard_t162_bu BEFORE UPDATE ON legal_documents FOR EACH ROW
BEGIN

 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T162-V000-E001: integrity checks disabled';
 END IF;
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T162-V001-E012: immutable legal history';
END//

CREATE TRIGGER bs_guard_t162_bd BEFORE DELETE ON legal_documents FOR EACH ROW
BEGIN

 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T162-V000-E001: integrity checks disabled';
 END IF;
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T162-V001-E012: immutable legal history';
END//

CREATE TRIGGER bs_guard_t163_bi BEFORE INSERT ON legal_document_versions FOR EACH ROW
BEGIN

 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T163-V000-E001: integrity checks disabled';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM legal_documents d JOIN legal_sources s USING(source_code)
   WHERE d.document_id=NEW.document_id AND s.import_enabled=TRUE AND LEFT(NEW.source_url,CHAR_LENGTH(s.base_url))=s.base_url) THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T163-V003-E012: source URL inconsistent with enabled source'; END IF;
 IF NEW.source_sha256<>UNHEX(SHA2(NEW.original_xml,256)) THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T163-V004-E012: XML checksum mismatch'; END IF;
 IF OCTET_LENGTH(NEW.original_xml)=0 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T163-V009-E003: empty XML'; END IF;
END//

CREATE TRIGGER bs_guard_t163_bu BEFORE UPDATE ON legal_document_versions FOR EACH ROW
BEGIN

 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T163-V000-E001: integrity checks disabled';
 END IF;
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T163-V001-E012: immutable legal history';
END//

CREATE TRIGGER bs_guard_t163_bd BEFORE DELETE ON legal_document_versions FOR EACH ROW
BEGIN

 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T163-V000-E001: integrity checks disabled';
 END IF;
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T163-V001-E012: immutable legal history';
END//

CREATE TRIGGER bs_guard_t164_bi BEFORE INSERT ON legal_nodes FOR EACH ROW
BEGIN
 DECLARE locked_id CHAR(64);
 DECLARE seen_count BIGINT UNSIGNED DEFAULT 0;
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T164-V000-E001: integrity checks disabled';
 END IF;
 SELECT version_id INTO locked_id FROM legal_document_versions WHERE version_id=NEW.version_id FOR UPDATE;
 SELECT COUNT(*) INTO seen_count FROM legal_version_seals WHERE version_id=NEW.version_id FOR UPDATE;
 IF seen_count>0 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T164-V001-E012: sealed document version'; END IF;
END//

CREATE TRIGGER bs_guard_t164_bu BEFORE UPDATE ON legal_nodes FOR EACH ROW
BEGIN

 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T164-V000-E001: integrity checks disabled';
 END IF;
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T164-V001-E012: immutable legal history';
END//

CREATE TRIGGER bs_guard_t164_bd BEFORE DELETE ON legal_nodes FOR EACH ROW
BEGIN

 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T164-V000-E001: integrity checks disabled';
 END IF;
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T164-V001-E012: immutable legal history';
END//

CREATE TRIGGER bs_guard_t165_bi BEFORE INSERT ON legal_version_seals FOR EACH ROW
BEGIN
 DECLARE locked_id CHAR(64);
 DECLARE seen_count BIGINT UNSIGNED DEFAULT 0;
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T165-V000-E001: integrity checks disabled';
 END IF;
 SELECT version_id INTO locked_id FROM legal_document_versions WHERE version_id=NEW.version_id FOR UPDATE;
 SELECT COUNT(*) INTO seen_count FROM legal_nodes WHERE version_id=NEW.version_id FOR UPDATE;
 IF NEW.node_count=0 OR NEW.node_count<>seen_count THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T165-V002-E012: node count mismatch'; END IF;
END//

CREATE TRIGGER bs_guard_t165_bu BEFORE UPDATE ON legal_version_seals FOR EACH ROW
BEGIN

 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T165-V000-E001: integrity checks disabled';
 END IF;
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T165-V001-E012: immutable legal history';
END//

CREATE TRIGGER bs_guard_t165_bd BEFORE DELETE ON legal_version_seals FOR EACH ROW
BEGIN

 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T165-V000-E001: integrity checks disabled';
 END IF;
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T165-V001-E012: immutable legal history';
END//

CREATE TRIGGER bs_guard_t166_bi BEFORE INSERT ON legal_norm_validity_claims FOR EACH ROW
BEGIN

 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T166-V000-E001: integrity checks disabled';
 END IF;

 IF NOT EXISTS(SELECT 1 FROM legal_version_seals WHERE version_id=NEW.version_id) THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T166-V002-E012: unsealed document version'; END IF;
END//

CREATE TRIGGER bs_guard_t166_bu BEFORE UPDATE ON legal_norm_validity_claims FOR EACH ROW
BEGIN

 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T166-V000-E001: integrity checks disabled';
 END IF;
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T166-V001-E012: immutable legal history';
END//

CREATE TRIGGER bs_guard_t166_bd BEFORE DELETE ON legal_norm_validity_claims FOR EACH ROW
BEGIN

 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T166-V000-E001: integrity checks disabled';
 END IF;
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T166-V001-E012: immutable legal history';
END//

CREATE TRIGGER bs_guard_t167_bi BEFORE INSERT ON legal_norm_relations FOR EACH ROW
BEGIN

 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T167-V000-E001: integrity checks disabled';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM legal_version_seals WHERE version_id=NEW.from_version_id) THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T167-V002-E012: unsealed origin version'; END IF;
 IF NOT EXISTS(SELECT 1 FROM legal_version_seals WHERE version_id=NEW.to_version_id) THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T167-V004-E012: unsealed target version'; END IF;
END//

CREATE TRIGGER bs_guard_t167_bu BEFORE UPDATE ON legal_norm_relations FOR EACH ROW
BEGIN

 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T167-V000-E001: integrity checks disabled';
 END IF;
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T167-V001-E012: immutable legal history';
END//

CREATE TRIGGER bs_guard_t167_bd BEFORE DELETE ON legal_norm_relations FOR EACH ROW
BEGIN

 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T167-V000-E001: integrity checks disabled';
 END IF;
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T167-V001-E012: immutable legal history';
END//

CREATE TRIGGER bs_guard_t168_bi BEFORE INSERT ON legal_form_norm_links FOR EACH ROW
BEGIN

 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T168-V000-E001: integrity checks disabled';
 END IF;

 IF NOT EXISTS(SELECT 1 FROM legal_version_seals WHERE version_id=NEW.version_id) THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T168-V002-E012: unsealed document version'; END IF;
END//

CREATE TRIGGER bs_guard_t168_bu BEFORE UPDATE ON legal_form_norm_links FOR EACH ROW
BEGIN

 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T168-V000-E001: integrity checks disabled';
 END IF;
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T168-V001-E012: immutable legal history';
END//

CREATE TRIGGER bs_guard_t168_bd BEFORE DELETE ON legal_form_norm_links FOR EACH ROW
BEGIN

 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T168-V000-E001: integrity checks disabled';
 END IF;
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T168-V001-E012: immutable legal history';
END//

CREATE TRIGGER bs_guard_t169_bi BEFORE INSERT ON legal_rule_norm_links FOR EACH ROW
BEGIN

 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T169-V000-E001: integrity checks disabled';
 END IF;
 IF NOT practice_has_office_permission(NEW.organization_id,NEW.recorded_by,'rules.write') THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T169-V008-E012: rule link permission denied'; END IF;
 IF EXISTS(SELECT 1 FROM practice_rule_package_reviews WHERE organization_id=NEW.organization_id AND package_id=NEW.package_id AND package_revision=NEW.package_revision) THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T169-V006-E012: rule package already reviewed'; END IF;
 IF NOT EXISTS(SELECT 1 FROM legal_version_seals WHERE version_id=NEW.version_id) THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T169-V002-E012: unsealed document version'; END IF;
END//

CREATE TRIGGER bs_guard_t169_bu BEFORE UPDATE ON legal_rule_norm_links FOR EACH ROW
BEGIN

 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T169-V000-E001: integrity checks disabled';
 END IF;
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T169-V001-E012: immutable legal history';
END//

CREATE TRIGGER bs_guard_t169_bd BEFORE DELETE ON legal_rule_norm_links FOR EACH ROW
BEGIN

 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T169-V000-E001: integrity checks disabled';
 END IF;
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T169-V001-E012: immutable legal history';
END//

CREATE TRIGGER bs_guard_t170_bi BEFORE INSERT ON legal_import_events FOR EACH ROW
BEGIN

 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T170-V000-E001: integrity checks disabled';
 END IF;

END//

CREATE TRIGGER bs_guard_t170_bu BEFORE UPDATE ON legal_import_events FOR EACH ROW
BEGIN

 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T170-V000-E001: integrity checks disabled';
 END IF;
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T170-V001-E012: immutable legal history';
END//

CREATE TRIGGER bs_guard_t170_bd BEFORE DELETE ON legal_import_events FOR EACH ROW
BEGIN

 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T170-V000-E001: integrity checks disabled';
 END IF;
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M025-T170-V001-E012: immutable legal history';
END//

DELIMITER ;

-- Legal-content diagnostics are distinct from SQL schema diagnostics.
-- Validity claims and relations are evidence candidates, never automatic legal judgments.
CREATE SQL SECURITY INVOKER VIEW legal_integrity_findings AS
 SELECT 'ERROR' AS severity,'BS-M025-T163-V004-E012' AS error_code,v.version_id AS object_id,
        'XML checksum mismatch' AS detail
 FROM legal_document_versions v WHERE v.source_sha256<>UNHEX(SHA2(v.original_xml,256))
 UNION ALL
 SELECT 'ERROR','BS-M025-T165-V001-E012',v.version_id,'Document version not sealed'
 FROM legal_document_versions v LEFT JOIN legal_version_seals s USING(version_id) WHERE s.version_id IS NULL
 UNION ALL
 SELECT 'ERROR','BS-M025-T165-V002-E012',s.version_id,'Sealed node count differs'
 FROM legal_version_seals s LEFT JOIN (SELECT version_id,COUNT(*) AS actual_count FROM legal_nodes GROUP BY version_id) n USING(version_id)
 WHERE s.node_count<>COALESCE(n.actual_count,0)
 UNION ALL
 SELECT 'WARNING','BS-M025-T166-V004-E014',a.claim_id,'Potential overlapping validity claims; review required'
 FROM legal_norm_validity_claims a JOIN legal_norm_validity_claims b ON a.claim_id<b.claim_id AND a.version_id<>b.version_id
 JOIN legal_document_versions va ON va.version_id=a.version_id
 JOIN legal_document_versions vb ON vb.version_id=b.version_id AND va.document_id=vb.document_id
 JOIN legal_nodes na ON na.version_id=a.version_id AND na.node_key=a.node_key
 JOIN legal_nodes nb ON nb.version_id=b.version_id AND nb.node_key=b.node_key AND na.source_node_id=nb.source_node_id
 WHERE (a.valid_until IS NULL OR b.valid_from<=a.valid_until) AND (b.valid_until IS NULL OR a.valid_from<=b.valid_until)
 UNION ALL
 SELECT 'WARNING','BS-M025-T167-V006-E014',relation_id,'Potential legal conflict; review required'
 FROM legal_norm_relations WHERE relation_kind='potential_conflict';

DELIMITER //
CREATE PROCEDURE legal_assert_integrity()
SQL SECURITY INVOKER
BEGIN
 DECLARE diagnostic VARCHAR(128);
 SELECT MIN(CONCAT(error_code,': ',detail)) INTO diagnostic FROM legal_integrity_findings WHERE severity='ERROR';
 IF diagnostic IS NOT NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT=diagnostic; END IF;
END//
DELIMITER ;

INSERT INTO db_integrity_tables(table_id,table_migration,table_name,table_code) VALUES
 (161,25,'legal_sources','BS-M025-T161'),
 (162,25,'legal_documents','BS-M025-T162'),
 (163,25,'legal_document_versions','BS-M025-T163'),
 (164,25,'legal_nodes','BS-M025-T164'),
 (165,25,'legal_version_seals','BS-M025-T165'),
 (166,25,'legal_norm_validity_claims','BS-M025-T166'),
 (167,25,'legal_norm_relations','BS-M025-T167'),
 (168,25,'legal_form_norm_links','BS-M025-T168'),
 (169,25,'legal_rule_norm_links','BS-M025-T169'),
 (170,25,'legal_import_events','BS-M025-T170');

CREATE TEMPORARY TABLE bs_025_fields(table_id SMALLINT UNSIGNED,field_id SMALLINT UNSIGNED,field_migration SMALLINT UNSIGNED,column_name VARCHAR(64),field_code VARCHAR(32),PRIMARY KEY(table_id,field_id));
INSERT INTO bs_025_fields VALUES
 (161,1,25,'source_code','BS-M025-T161-V001'),
 (161,2,25,'source_format','BS-M025-T161-V002'),
 (161,3,25,'base_url','BS-M025-T161-V003'),
 (161,4,25,'jurisdiction_code','BS-M025-T161-V004'),
 (161,5,25,'source_role','BS-M025-T161-V005'),
 (161,6,25,'import_enabled','BS-M025-T161-V006'),
 (162,1,25,'document_id','BS-M025-T162-V001'),
 (162,2,25,'source_code','BS-M025-T162-V002'),
 (162,3,25,'external_id','BS-M025-T162-V003'),
 (162,4,25,'document_kind','BS-M025-T162-V004'),
 (162,5,25,'law_code','BS-M025-T162-V005'),
 (163,1,25,'version_id','BS-M025-T163-V001'),
 (163,2,25,'document_id','BS-M025-T163-V002'),
 (163,3,25,'source_url','BS-M025-T163-V003'),
 (163,4,25,'source_sha256','BS-M025-T163-V004'),
 (163,5,25,'source_version','BS-M025-T163-V005'),
 (163,6,25,'title','BS-M025-T163-V006'),
 (163,7,25,'retrieval_method','BS-M025-T163-V007'),
 (163,8,25,'recorded_at','BS-M025-T163-V008'),
 (163,9,25,'original_xml','BS-M025-T163-V009'),
 (164,1,25,'version_id','BS-M025-T164-V001'),
 (164,2,25,'node_key','BS-M025-T164-V002'),
 (164,3,25,'source_node_id','BS-M025-T164-V003'),
 (164,4,25,'parent_node_key','BS-M025-T164-V004'),
 (164,5,25,'ordinal_no','BS-M025-T164-V005'),
 (164,6,25,'node_kind','BS-M025-T164-V006'),
 (164,7,25,'citation_label','BS-M025-T164-V007'),
 (164,8,25,'heading','BS-M025-T164-V008'),
 (164,9,25,'text_content','BS-M025-T164-V009'),
 (165,1,25,'version_id','BS-M025-T165-V001'),
 (165,2,25,'node_count','BS-M025-T165-V002'),
 (165,3,25,'recorded_at','BS-M025-T165-V003'),
 (166,1,25,'claim_id','BS-M025-T166-V001'),
 (166,2,25,'version_id','BS-M025-T166-V002'),
 (166,3,25,'node_key','BS-M025-T166-V003'),
 (166,4,25,'valid_from','BS-M025-T166-V004'),
 (166,5,25,'valid_until','BS-M025-T166-V005'),
 (166,6,25,'evidence_url','BS-M025-T166-V006'),
 (166,7,25,'evidence_note','BS-M025-T166-V007'),
 (166,8,25,'recorded_at','BS-M025-T166-V008'),
 (167,1,25,'relation_id','BS-M025-T167-V001'),
 (167,2,25,'from_version_id','BS-M025-T167-V002'),
 (167,3,25,'from_node_key','BS-M025-T167-V003'),
 (167,4,25,'to_version_id','BS-M025-T167-V004'),
 (167,5,25,'to_node_key','BS-M025-T167-V005'),
 (167,6,25,'relation_kind','BS-M025-T167-V006'),
 (167,7,25,'evidence_note','BS-M025-T167-V007'),
 (167,8,25,'recorded_at','BS-M025-T167-V008'),
 (168,1,25,'link_id','BS-M025-T168-V001'),
 (168,2,25,'version_id','BS-M025-T168-V002'),
 (168,3,25,'node_key','BS-M025-T168-V003'),
 (168,4,25,'form_code','BS-M025-T168-V004'),
 (168,5,25,'data_key','BS-M025-T168-V005'),
 (168,6,25,'evidence_note','BS-M025-T168-V006'),
 (168,7,25,'recorded_at','BS-M025-T168-V007'),
 (169,1,25,'link_id','BS-M025-T169-V001'),
 (169,2,25,'version_id','BS-M025-T169-V002'),
 (169,3,25,'node_key','BS-M025-T169-V003'),
 (169,4,25,'organization_id','BS-M025-T169-V004'),
 (169,5,25,'package_id','BS-M025-T169-V005'),
 (169,6,25,'package_revision','BS-M025-T169-V006'),
 (169,7,25,'rule_key','BS-M025-T169-V007'),
 (169,8,25,'recorded_by','BS-M025-T169-V008'),
 (169,9,25,'evidence_note','BS-M025-T169-V009'),
 (169,10,25,'recorded_at','BS-M025-T169-V010'),
 (170,1,25,'event_id','BS-M025-T170-V001'),
 (170,2,25,'source_code','BS-M025-T170-V002'),
 (170,3,25,'recorded_at','BS-M025-T170-V003'),
 (170,4,25,'severity','BS-M025-T170-V004'),
 (170,5,25,'error_code','BS-M025-T170-V005'),
 (170,6,25,'document_id','BS-M025-T170-V006'),
 (170,7,25,'source_sha256','BS-M025-T170-V007'),
 (170,8,25,'detail','BS-M025-T170-V008');

INSERT INTO db_integrity_fields
 SELECT s.table_id,s.field_id,s.field_migration,s.column_name,s.field_code,l.definition_hash,l.data_type,l.column_type,l.char_length,l.numeric_precision,l.numeric_scale,l.datetime_precision,l.nullable_flag,l.required_on_insert,l.generated_flag
 FROM bs_025_fields s JOIN db_integrity_tables t ON t.table_id=s.table_id
 JOIN db_integrity_live_fields l ON l.table_name=t.table_name AND l.column_name=s.column_name;

INSERT INTO db_integrity_constraint_fields
 SELECT t.table_id,k.CONSTRAINT_NAME,f.field_id,k.ORDINAL_POSITION
 FROM information_schema.KEY_COLUMN_USAGE k JOIN db_integrity_tables t ON t.table_name=k.TABLE_NAME
 JOIN db_integrity_fields f ON f.table_id=t.table_id AND f.column_name=k.COLUMN_NAME
 WHERE k.TABLE_SCHEMA=DATABASE() AND t.table_migration=25;
INSERT INTO db_integrity_constraint_fields
 SELECT t.table_id,tc.CONSTRAINT_NAME,f.field_id,f.field_id
 FROM information_schema.TABLE_CONSTRAINTS tc JOIN information_schema.CHECK_CONSTRAINTS ck ON ck.CONSTRAINT_SCHEMA=tc.CONSTRAINT_SCHEMA AND ck.CONSTRAINT_NAME=tc.CONSTRAINT_NAME
 JOIN db_integrity_tables t ON t.table_name=tc.TABLE_NAME JOIN db_integrity_fields f ON f.table_id=t.table_id
 WHERE tc.TABLE_SCHEMA=DATABASE() AND tc.CONSTRAINT_TYPE='CHECK' AND t.table_migration=25
 AND LOCATE(CONCAT(CHAR(96),f.column_name,CHAR(96)),ck.CHECK_CLAUSE)>0;

-- Capture only objects belonging to the explicitly enumerated new tables.
-- Do not overwrite any previously registered signature. Post-check detects unrelated changes.
INSERT INTO db_integrity_objects
 SELECT l.object_kind,l.object_scope,l.object_name,l.definition_hash
 FROM db_integrity_live_objects l JOIN db_integrity_tables t
 ON t.table_migration=25 AND t.table_name=SUBSTRING_INDEX(l.object_scope,'.',1)
 WHERE l.object_kind IN ('TABLE','TRIGGER','CONSTRAINT','KEY_COLUMN','INDEX_COLUMN');
INSERT INTO db_integrity_objects
 SELECT object_kind,object_scope,object_name,definition_hash FROM db_integrity_live_objects
 WHERE (object_kind='VIEW' AND object_name='legal_integrity_findings')
 OR (object_kind='PROCEDURE' AND object_scope='' AND object_name='legal_assert_integrity');
DROP TEMPORARY TABLE bs_025_fields;
CALL db_assert_integrity(TRUE);

CALL legal_assert_integrity();
