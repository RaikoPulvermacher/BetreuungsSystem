-- 024 · BetreuungsSystem database diagnostics and field-code registry
-- MySQL 8.4 / InnoDB. Additive only; no business data rewritten.
-- Each column has a persistent ID; V000 is reserved for table-level diagnostics.
SET NAMES utf8mb4;
SET time_zone='+00:00';

CREATE TABLE db_integrity_tables (
 table_id SMALLINT UNSIGNED PRIMARY KEY,
 table_migration SMALLINT UNSIGNED NOT NULL,
 table_name VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL UNIQUE,
 table_code VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL UNIQUE
) ENGINE=InnoDB;
CREATE TABLE db_integrity_fields (
 table_id SMALLINT UNSIGNED NOT NULL,
 field_id SMALLINT UNSIGNED NOT NULL,
 field_migration SMALLINT UNSIGNED NOT NULL,
 column_name VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 field_code VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL UNIQUE,
 definition_hash CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 data_type VARCHAR(64) NOT NULL,
 column_type TEXT NOT NULL,
 char_length BIGINT UNSIGNED NULL,
 numeric_precision INT UNSIGNED NULL,
 numeric_scale INT UNSIGNED NULL,
 datetime_precision INT UNSIGNED NULL,
 nullable_flag BOOLEAN NOT NULL,
 required_on_insert BOOLEAN NOT NULL,
 generated_flag BOOLEAN NOT NULL,
 PRIMARY KEY (table_id,field_id),
 UNIQUE (table_id,column_name),
 FOREIGN KEY (table_id) REFERENCES db_integrity_tables(table_id)
) ENGINE=InnoDB;
CREATE TABLE db_integrity_error_types (
 error_type CHAR(4) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 label_de VARCHAR(240) NOT NULL,
 label_en VARCHAR(240) NOT NULL
) ENGINE=InnoDB;
CREATE TABLE db_integrity_objects (
 object_kind VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 object_scope VARCHAR(160) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 object_name VARCHAR(128) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 definition_hash CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 PRIMARY KEY (object_kind,object_scope,object_name)
) ENGINE=InnoDB;
CREATE TABLE db_integrity_constraint_fields (
 table_id SMALLINT UNSIGNED NOT NULL,
 constraint_name VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 field_id SMALLINT UNSIGNED NOT NULL,
 position_no SMALLINT UNSIGNED NOT NULL,
 PRIMARY KEY (table_id,constraint_name,field_id),
 FOREIGN KEY (table_id,field_id) REFERENCES db_integrity_fields(table_id,field_id)
) ENGINE=InnoDB;

CREATE SQL SECURITY INVOKER VIEW db_integrity_live_fields AS
 SELECT c.TABLE_NAME AS table_name,c.COLUMN_NAME AS column_name,c.DATA_TYPE AS data_type,
 c.COLUMN_TYPE AS column_type,c.CHARACTER_MAXIMUM_LENGTH AS char_length,c.NUMERIC_PRECISION AS numeric_precision,
 c.NUMERIC_SCALE AS numeric_scale,c.DATETIME_PRECISION AS datetime_precision,
 (c.IS_NULLABLE='YES') AS nullable_flag,
 (c.IS_NULLABLE='NO' AND c.COLUMN_DEFAULT IS NULL AND c.EXTRA NOT LIKE '%auto_increment%' AND c.EXTRA NOT LIKE '%VIRTUAL GENERATED%' AND c.EXTRA NOT LIKE '%STORED GENERATED%') AS required_on_insert,
 (c.EXTRA LIKE '%VIRTUAL GENERATED%' OR c.EXTRA LIKE '%STORED GENERATED%') AS generated_flag,
 SHA2(CAST(JSON_ARRAY(c.COLUMN_TYPE,c.IS_NULLABLE,c.COLUMN_DEFAULT,c.EXTRA,c.GENERATION_EXPRESSION,c.CHARACTER_SET_NAME,c.COLLATION_NAME,c.ORDINAL_POSITION,c.DATETIME_PRECISION) AS CHAR),256) AS definition_hash
 FROM information_schema.COLUMNS c JOIN information_schema.TABLES t ON t.TABLE_SCHEMA=c.TABLE_SCHEMA AND t.TABLE_NAME=c.TABLE_NAME AND t.TABLE_TYPE='BASE TABLE'
 WHERE c.TABLE_SCHEMA=DATABASE();

-- Definitions (not data, owners or timestamps). Key/index members retain their ordinal.
CREATE SQL SECURITY INVOKER VIEW db_integrity_live_objects AS
 SELECT 'TABLE' AS object_kind,TABLE_NAME AS object_scope,TABLE_NAME AS object_name,
 SHA2(CAST(JSON_ARRAY(ENGINE,TABLE_COLLATION,ROW_FORMAT) AS CHAR),256) AS definition_hash
 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_TYPE='BASE TABLE'
 UNION ALL SELECT 'VIEW',TABLE_NAME,TABLE_NAME,SHA2(CAST(JSON_ARRAY(VIEW_DEFINITION,CHECK_OPTION,IS_UPDATABLE,SECURITY_TYPE) AS CHAR),256)
 FROM information_schema.VIEWS WHERE TABLE_SCHEMA=DATABASE()
 UNION ALL SELECT 'TRIGGER',EVENT_OBJECT_TABLE,TRIGGER_NAME,SHA2(CAST(JSON_ARRAY(ACTION_TIMING,EVENT_MANIPULATION,ACTION_STATEMENT,ACTION_ORDER,SQL_MODE) AS CHAR),256)
 FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA=DATABASE()
 UNION ALL SELECT ROUTINE_TYPE,'',ROUTINE_NAME,SHA2(CAST(JSON_ARRAY(ROUTINE_DEFINITION,DTD_IDENTIFIER,SQL_DATA_ACCESS,IS_DETERMINISTIC,SECURITY_TYPE,SQL_MODE) AS CHAR),256)
 FROM information_schema.ROUTINES WHERE ROUTINE_SCHEMA=DATABASE()
 UNION ALL SELECT 'PARAMETER',SPECIFIC_NAME,LPAD(ORDINAL_POSITION,5,'0'),SHA2(CAST(JSON_ARRAY(PARAMETER_MODE,PARAMETER_NAME,DTD_IDENTIFIER,ROUTINE_TYPE) AS CHAR),256)
 FROM information_schema.PARAMETERS WHERE SPECIFIC_SCHEMA=DATABASE()
 UNION ALL SELECT 'CONSTRAINT',t.TABLE_NAME,t.CONSTRAINT_NAME,SHA2(CAST(JSON_ARRAY(t.CONSTRAINT_TYPE,t.ENFORCED,c.CHECK_CLAUSE,r.UPDATE_RULE,r.DELETE_RULE,r.REFERENCED_TABLE_NAME) AS CHAR),256)
 FROM information_schema.TABLE_CONSTRAINTS t
 LEFT JOIN information_schema.CHECK_CONSTRAINTS c ON c.CONSTRAINT_SCHEMA=t.CONSTRAINT_SCHEMA AND c.CONSTRAINT_NAME=t.CONSTRAINT_NAME AND t.CONSTRAINT_TYPE='CHECK'
 LEFT JOIN information_schema.REFERENTIAL_CONSTRAINTS r ON r.CONSTRAINT_SCHEMA=t.CONSTRAINT_SCHEMA AND r.CONSTRAINT_NAME=t.CONSTRAINT_NAME AND r.TABLE_NAME=t.TABLE_NAME AND t.CONSTRAINT_TYPE='FOREIGN KEY'
 WHERE t.TABLE_SCHEMA=DATABASE()
 UNION ALL SELECT 'KEY_COLUMN',CONCAT(TABLE_NAME,'.',CONSTRAINT_NAME),LPAD(ORDINAL_POSITION,5,'0'),SHA2(CAST(JSON_ARRAY(COLUMN_NAME,REFERENCED_TABLE_SCHEMA,REFERENCED_TABLE_NAME,REFERENCED_COLUMN_NAME,POSITION_IN_UNIQUE_CONSTRAINT) AS CHAR),256)
 FROM information_schema.KEY_COLUMN_USAGE WHERE TABLE_SCHEMA=DATABASE()
 UNION ALL SELECT 'INDEX_COLUMN',CONCAT(TABLE_NAME,'.',INDEX_NAME),LPAD(SEQ_IN_INDEX,5,'0'),SHA2(CAST(JSON_ARRAY(NON_UNIQUE,COLUMN_NAME,COLLATION,SUB_PART,INDEX_TYPE,IS_VISIBLE,EXPRESSION) AS CHAR),256)
 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE();

INSERT INTO db_integrity_error_types VALUES
 ('E001','Sitzungs-Integritätsprüfung deaktiviert','Session integrity checks disabled'),
 ('E002','Unbekannte Tabelle oder Variable','Unknown table or field'),
 ('E003','Pflichtfeld fehlt','Required field missing'),('E004','NULL nicht zulässig','NULL not allowed'),
 ('E005','Unzulässiger Datentyp','Invalid data type'),('E006','Maximallänge überschritten','Maximum length exceeded'),
 ('E007','Wertebereich überschritten','Value out of range'),('E008','Ungültiges Format oder Auswahl','Invalid format or choice'),
 ('E009','Fremdschlüssel-/Referenzfehler','Foreign key/reference violation'),('E010','Eindeutigkeitsverletzung','Unique key violation'),
 ('E011','CHECK-Regel verletzt','Check constraint violation'),('E012','Fachregel oder Berechtigungsprüfung verletzt','Business rule or permission violation'),
 ('E013','Schema fehlt oder weicht ab','Schema missing or changed'),('E014','Teilprüfung; Kontext fehlt','Partial check; context missing'),
 ('E015','Generierte Spalte nicht beschreibbar','Generated column is read-only'),('E016','Unklassifizierter Datenbankfehler','Unclassified database error'),
 ('E017','Bestehender verwaister Fremdschlüssel','Existing orphaned foreign key');

INSERT INTO db_integrity_tables(table_id,table_migration,table_name,table_code) VALUES
 (1,1,'organizations','BS-M001-T001'),
 (2,1,'users','BS-M001-T002'),
 (3,1,'memberships','BS-M001-T003'),
 (4,1,'clients','BS-M001-T004'),
 (5,1,'cases','BS-M001-T005'),
 (6,1,'case_permissions','BS-M001-T006'),
 (7,1,'case_references','BS-M001-T007'),
 (8,1,'applications','BS-M001-T008'),
 (9,1,'changes','BS-M001-T009'),
 (10,1,'application_versions','BS-M001-T010'),
 (11,1,'imports','BS-M001-T011'),
 (12,1,'import_items','BS-M001-T012'),
 (13,1,'status_events','BS-M001-T013'),
 (14,1,'documents','BS-M001-T014'),
 (15,1,'messages','BS-M001-T015'),
 (16,1,'audit_log','BS-M001-T016'),
 (17,1,'labels','BS-M001-T017'),
 (18,3,'financial_snapshots','BS-M003-T018'),
 (19,3,'funds_requests','BS-M003-T019'),
 (20,3,'funds_request_events','BS-M003-T020'),
 (21,4,'regions','BS-M004-T021'),
 (22,4,'client_contacts','BS-M004-T022'),
 (23,4,'client_addresses','BS-M004-T023'),
 (24,4,'authorities','BS-M004-T024'),
 (25,4,'authority_regions','BS-M004-T025'),
 (26,4,'case_authorities','BS-M004-T026'),
 (27,4,'application_authorities','BS-M004-T027'),
 (28,5,'institution_types','BS-M005-T028'),
 (29,5,'institution_field_definitions','BS-M005-T029'),
 (30,5,'institution_field_options','BS-M005-T030'),
 (31,5,'institution_field_values','BS-M005-T031'),
 (32,6,'guardianship_scope_types','BS-M006-T032'),
 (33,6,'module_catalog','BS-M006-T033'),
 (34,6,'court_order_revisions','BS-M006-T034'),
 (35,6,'court_order_scopes','BS-M006-T035'),
 (36,6,'court_order_verifications','BS-M006-T036'),
 (37,6,'client_support_profiles','BS-M006-T037'),
 (38,6,'client_module_events','BS-M006-T038'),
 (39,7,'form_families','BS-M007-T039'),
 (40,7,'form_data_fields','BS-M007-T040'),
 (41,7,'form_template_versions','BS-M007-T041'),
 (42,7,'form_template_fields','BS-M007-T042'),
 (43,7,'form_template_approvals','BS-M007-T043'),
 (44,7,'form_fill_revisions','BS-M007-T044'),
 (45,7,'form_outputs','BS-M007-T045'),
 (46,8,'form_domains','BS-M008-T046'),
 (47,8,'legal_basis_catalog','BS-M008-T047'),
 (48,8,'form_family_domains','BS-M008-T048'),
 (49,8,'form_family_legal_bases','BS-M008-T049'),
 (50,8,'form_family_institution_types','BS-M008-T050'),
 (51,8,'form_catalog_sources','BS-M008-T051'),
 (52,10,'form_reuse_policies','BS-M010-T052'),
 (53,10,'client_fact_series','BS-M010-T053'),
 (54,10,'client_fact_revisions','BS-M010-T054'),
 (55,11,'client_network_role_types','BS-M011-T055'),
 (56,11,'employment_status_types','BS-M011-T056'),
 (57,11,'benefit_programs','BS-M011-T057'),
 (58,11,'disability_mark_types','BS-M011-T058'),
 (59,11,'client_network_versions','BS-M011-T059'),
 (60,11,'client_employment_versions','BS-M011-T060'),
 (61,11,'client_benefit_versions','BS-M011-T061'),
 (62,11,'client_health_condition_versions','BS-M011-T062'),
 (63,11,'client_disability_decision_versions','BS-M011-T063'),
 (64,11,'client_disability_decision_marks','BS-M011-T064'),
 (65,11,'client_care_grade_versions','BS-M011-T065'),
 (66,11,'client_household_member_versions','BS-M011-T066'),
 (67,11,'case_work_item_versions','BS-M011-T067'),
 (68,11,'case_correspondence_versions','BS-M011-T068'),
 (69,11,'client_contract_versions','BS-M011-T069'),
 (70,11,'client_financial_accounts','BS-M011-T070'),
 (71,11,'client_ledger_entries','BS-M011-T071'),
 (72,11,'client_financial_position_versions','BS-M011-T072'),
 (73,12,'intake_question_catalog','BS-M012-T073'),
 (74,12,'court_extraction_candidates','BS-M012-T074'),
 (75,12,'case_intake_question_versions','BS-M012-T075'),
 (76,12,'case_guardian_notice_versions','BS-M012-T076'),
 (77,13,'privacy_notice_records','BS-M013-T077'),
 (78,13,'disclosure_review_versions','BS-M013-T078'),
 (79,13,'insurance_type_catalog','BS-M013-T079'),
 (80,13,'insurance_contract_details','BS-M013-T080'),
 (81,13,'form_transfer_events','BS-M013-T081'),
 (82,14,'case_logical_addresses','BS-M014-T082'),
 (83,14,'qr_data_targets','BS-M014-T083'),
 (84,14,'qr_access_links','BS-M014-T084'),
 (85,14,'qr_link_revocations','BS-M014-T085'),
 (86,14,'qr_access_events','BS-M014-T086'),
 (87,15,'supported_locales','BS-M015-T087'),
 (88,16,'practice_office_permissions','BS-M016-T088'),
 (89,16,'practice_office_permission_revocations','BS-M016-T089'),
 (90,16,'initiative_types','BS-M016-T090'),
 (91,16,'initiative_type_versions','BS-M016-T091'),
 (92,16,'initiative_field_definitions','BS-M016-T092'),
 (93,16,'initiatives','BS-M016-T093'),
 (94,16,'initiative_revisions','BS-M016-T094'),
 (95,16,'initiative_field_values','BS-M016-T095'),
 (96,17,'initiative_party_assignments','BS-M017-T096'),
 (97,17,'initiative_application_links','BS-M017-T097'),
 (98,17,'initiative_document_links','BS-M017-T098'),
 (99,17,'initiative_work_item_links','BS-M017-T099'),
 (100,17,'initiative_correspondence_links','BS-M017-T100'),
 (101,17,'initiative_benefit_links','BS-M017-T101'),
 (102,17,'initiative_contract_links','BS-M017-T102'),
 (103,17,'initiative_position_links','BS-M017-T103'),
 (104,17,'initiative_dependencies','BS-M017-T104'),
 (105,18,'office_intake_items','BS-M018-T105'),
 (106,18,'office_intake_events','BS-M018-T106'),
 (107,18,'practice_work_item_details','BS-M018-T107'),
 (108,18,'practice_evidence_requirements','BS-M018-T108'),
 (109,18,'practice_evidence_document_links','BS-M018-T109'),
 (110,18,'practice_workflow_versions','BS-M018-T110'),
 (111,18,'practice_case_events','BS-M018-T111'),
 (112,18,'practice_workflow_suggestions','BS-M018-T112'),
 (113,18,'practice_suggestion_decisions','BS-M018-T113'),
 (114,18,'practice_correspondence_context','BS-M018-T114'),
 (115,18,'practice_dispatch_events','BS-M018-T115'),
 (116,19,'practice_emergency_contacts','BS-M019-T116'),
 (117,19,'practice_guardian_substitutions','BS-M019-T117'),
 (118,19,'practice_report_periods','BS-M019-T118'),
 (119,19,'practice_medication_versions','BS-M019-T119'),
 (120,19,'practice_aid_versions','BS-M019-T120'),
 (121,19,'practice_visit_policies','BS-M019-T121'),
 (122,19,'practice_visit_events','BS-M019-T122'),
 (123,20,'practice_account_management','BS-M020-T123'),
 (124,20,'practice_accounting_periods','BS-M020-T124'),
 (125,20,'practice_ledger_reconciliations','BS-M020-T125'),
 (126,20,'practice_ledger_evidence_links','BS-M020-T126'),
 (127,20,'practice_ledger_evidence_status','BS-M020-T127'),
 (128,20,'practice_inventory_details','BS-M020-T128'),
 (129,21,'practice_office_accounts','BS-M021-T129'),
 (130,21,'practice_office_ledger_entries','BS-M021-T130'),
 (131,21,'practice_remuneration_claims','BS-M021-T131'),
 (132,21,'practice_remuneration_revisions','BS-M021-T132'),
 (133,21,'practice_remuneration_allocations','BS-M021-T133'),
 (134,22,'practice_client_identity_versions','BS-M022-T134'),
 (135,22,'practice_private_drafts','BS-M022-T135'),
 (136,22,'practice_private_draft_versions','BS-M022-T136'),
 (137,22,'practice_private_share_versions','BS-M022-T137'),
 (138,22,'practice_client_goal_versions','BS-M022-T138'),
 (139,22,'practice_case_sharing_versions','BS-M022-T139'),
 (140,22,'practice_transient_media_jobs','BS-M022-T140'),
 (141,22,'practice_note_versions','BS-M022-T141'),
 (142,22,'practice_report_versions','BS-M022-T142'),
 (143,22,'practice_report_note_sources','BS-M022-T143'),
 (144,22,'practice_report_document_sources','BS-M022-T144'),
 (145,23,'practice_rule_packages','BS-M023-T145'),
 (146,23,'practice_rule_package_reviews','BS-M023-T146'),
 (147,23,'practice_rule_items','BS-M023-T147'),
 (148,23,'practice_assistance_sessions','BS-M023-T148'),
 (149,23,'practice_assistance_answers','BS-M023-T149'),
 (150,23,'practice_connector_versions','BS-M023-T150'),
 (151,23,'practice_calendar_sync_events','BS-M023-T151'),
 (152,23,'practice_route_plans','BS-M023-T152'),
 (153,23,'practice_route_stops','BS-M023-T153'),
 (154,23,'practice_exchange_jobs','BS-M023-T154'),
 (155,23,'practice_exchange_documents','BS-M023-T155'),
 (156,24,'db_integrity_tables','BS-M024-T156'),
 (157,24,'db_integrity_fields','BS-M024-T157'),
 (158,24,'db_integrity_error_types','BS-M024-T158'),
 (159,24,'db_integrity_objects','BS-M024-T159'),
 (160,24,'db_integrity_constraint_fields','BS-M024-T160');

CREATE TEMPORARY TABLE bs_seed_fields(table_id SMALLINT UNSIGNED,field_id SMALLINT UNSIGNED,field_migration SMALLINT UNSIGNED,column_name VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin,field_code VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin,PRIMARY KEY(table_id,field_id));
INSERT INTO bs_seed_fields VALUES
 (1,1,1,'organization_id','BS-M001-T001-V001'),
 (1,2,1,'name','BS-M001-T001-V002'),
 (2,1,1,'user_id','BS-M001-T002-V001'),
 (2,2,1,'login_name','BS-M001-T002-V002'),
 (2,3,1,'preferred_locale','BS-M001-T002-V003'),
 (2,4,1,'is_active','BS-M001-T002-V004'),
 (3,1,1,'organization_id','BS-M001-T003-V001'),
 (3,2,1,'membership_id','BS-M001-T003-V002'),
 (3,3,1,'user_id','BS-M001-T003-V003'),
 (3,4,1,'role_code','BS-M001-T003-V004'),
 (4,1,1,'organization_id','BS-M001-T004-V001'),
 (4,2,1,'client_id','BS-M001-T004-V002'),
 (4,3,1,'display_name','BS-M001-T004-V003'),
 (5,1,1,'organization_id','BS-M001-T005-V001'),
 (5,2,1,'case_id','BS-M001-T005-V002'),
 (5,3,1,'client_id','BS-M001-T005-V003'),
 (5,4,1,'title','BS-M001-T005-V004'),
 (5,5,1,'case_status','BS-M001-T005-V005'),
 (6,1,1,'organization_id','BS-M001-T006-V001'),
 (6,2,1,'case_id','BS-M001-T006-V002'),
 (6,3,1,'membership_id','BS-M001-T006-V003'),
 (6,4,1,'permission_code','BS-M001-T006-V004'),
 (6,5,1,'valid_from','BS-M001-T006-V005'),
 (6,6,1,'valid_until','BS-M001-T006-V006'),
 (6,7,1,'revoked_at','BS-M001-T006-V007'),
 (7,1,1,'organization_id','BS-M001-T007-V001'),
 (7,2,1,'case_id','BS-M001-T007-V002'),
 (7,3,1,'reference_id','BS-M001-T007-V003'),
 (7,4,1,'authority','BS-M001-T007-V004'),
 (7,5,1,'file_reference','BS-M001-T007-V005'),
 (7,6,1,'valid_from','BS-M001-T007-V006'),
 (7,7,1,'valid_until','BS-M001-T007-V007'),
 (8,1,1,'organization_id','BS-M001-T008-V001'),
 (8,2,1,'case_id','BS-M001-T008-V002'),
 (8,3,1,'application_id','BS-M001-T008-V003'),
 (8,4,1,'application_type','BS-M001-T008-V004'),
 (8,5,1,'schema_version','BS-M001-T008-V005'),
 (8,6,1,'period_from','BS-M001-T008-V006'),
 (8,7,1,'period_until','BS-M001-T008-V007'),
 (9,1,1,'organization_id','BS-M001-T009-V001'),
 (9,2,1,'case_id','BS-M001-T009-V002'),
 (9,3,1,'application_id','BS-M001-T009-V003'),
 (9,4,1,'change_id','BS-M001-T009-V004'),
 (9,5,1,'predecessor_id','BS-M001-T009-V005'),
 (9,6,1,'predecessor_key','BS-M001-T009-V006'),
 (9,7,1,'reference_id','BS-M001-T009-V007'),
 (9,8,1,'effective_from','BS-M001-T009-V008'),
 (9,9,1,'recorded_at','BS-M001-T009-V009'),
 (9,10,1,'recorded_by','BS-M001-T009-V010'),
 (9,11,1,'snapshot','BS-M001-T009-V011'),
 (9,12,1,'snapshot_hash','BS-M001-T009-V012'),
 (10,1,1,'organization_id','BS-M001-T010-V001'),
 (10,2,1,'case_id','BS-M001-T010-V002'),
 (10,3,1,'application_id','BS-M001-T010-V003'),
 (10,4,1,'revision','BS-M001-T010-V004'),
 (10,5,1,'change_id','BS-M001-T010-V005'),
 (10,6,1,'created_at','BS-M001-T010-V006'),
 (11,1,1,'organization_id','BS-M001-T011-V001'),
 (11,2,1,'import_id','BS-M001-T011-V002'),
 (11,3,1,'imported_at','BS-M001-T011-V003'),
 (11,4,1,'file_hash','BS-M001-T011-V004'),
 (12,1,1,'organization_id','BS-M001-T012-V001'),
 (12,2,1,'import_id','BS-M001-T012-V002'),
 (12,3,1,'item_no','BS-M001-T012-V003'),
 (12,4,1,'claimed_case_id','BS-M001-T012-V004'),
 (12,5,1,'claimed_application_id','BS-M001-T012-V005'),
 (12,6,1,'claimed_change_id','BS-M001-T012-V006'),
 (12,7,1,'claimed_predecessor_id','BS-M001-T012-V007'),
 (12,8,1,'payload_hash','BS-M001-T012-V008'),
 (12,9,1,'protected_payload_ref','BS-M001-T012-V009'),
 (12,10,1,'outcome','BS-M001-T012-V010'),
 (12,11,1,'reason_code','BS-M001-T012-V011'),
 (12,12,1,'confirmed_case_id','BS-M001-T012-V012'),
 (12,13,1,'confirmed_application_id','BS-M001-T012-V013'),
 (12,14,1,'confirmed_change_id','BS-M001-T012-V014'),
 (13,1,1,'organization_id','BS-M001-T013-V001'),
 (13,2,1,'case_id','BS-M001-T013-V002'),
 (13,3,1,'application_id','BS-M001-T013-V003'),
 (13,4,1,'status_event_id','BS-M001-T013-V004'),
 (13,5,1,'status_code','BS-M001-T013-V005'),
 (13,6,1,'recorded_at','BS-M001-T013-V006'),
 (14,1,1,'organization_id','BS-M001-T014-V001'),
 (14,2,1,'case_id','BS-M001-T014-V002'),
 (14,3,1,'document_id','BS-M001-T014-V003'),
 (14,4,1,'application_id','BS-M001-T014-V004'),
 (14,5,1,'revision','BS-M001-T014-V005'),
 (14,6,1,'storage_ref','BS-M001-T014-V006'),
 (14,7,1,'released_at','BS-M001-T014-V007'),
 (15,1,1,'organization_id','BS-M001-T015-V001'),
 (15,2,1,'case_id','BS-M001-T015-V002'),
 (15,3,1,'message_id','BS-M001-T015-V003'),
 (15,4,1,'sender_membership_id','BS-M001-T015-V004'),
 (15,5,1,'body','BS-M001-T015-V005'),
 (15,6,1,'visibility','BS-M001-T015-V006'),
 (15,7,1,'recorded_at','BS-M001-T015-V007'),
 (16,1,1,'audit_id','BS-M001-T016-V001'),
 (16,2,1,'organization_id','BS-M001-T016-V002'),
 (16,3,1,'case_id','BS-M001-T016-V003'),
 (16,4,1,'actor_membership_id','BS-M001-T016-V004'),
 (16,5,1,'action_code','BS-M001-T016-V005'),
 (16,6,1,'result_code','BS-M001-T016-V006'),
 (16,7,1,'recorded_at','BS-M001-T016-V007'),
 (17,1,1,'domain_code','BS-M001-T017-V001'),
 (17,2,1,'item_code','BS-M001-T017-V002'),
 (17,3,1,'locale','BS-M001-T017-V003'),
 (17,4,1,'label','BS-M001-T017-V004'),
 (18,1,3,'organization_id','BS-M003-T018-V001'),
 (18,2,3,'case_id','BS-M003-T018-V002'),
 (18,3,3,'snapshot_id','BS-M003-T018-V003'),
 (18,4,3,'currency','BS-M003-T018-V004'),
 (18,5,3,'balance_minor','BS-M003-T018-V005'),
 (18,6,3,'available_minor','BS-M003-T018-V006'),
 (18,7,3,'as_of','BS-M003-T018-V007'),
 (18,8,3,'source_label','BS-M003-T018-V008'),
 (18,9,3,'recorded_by','BS-M003-T018-V009'),
 (18,10,3,'recorded_at','BS-M003-T018-V010'),
 (18,11,3,'released_at','BS-M003-T018-V011'),
 (19,1,3,'organization_id','BS-M003-T019-V001'),
 (19,2,3,'case_id','BS-M003-T019-V002'),
 (19,3,3,'request_id','BS-M003-T019-V003'),
 (19,4,3,'requested_by','BS-M003-T019-V004'),
 (19,5,3,'amount_minor','BS-M003-T019-V005'),
 (19,6,3,'currency','BS-M003-T019-V006'),
 (19,7,3,'reason','BS-M003-T019-V007'),
 (19,8,3,'requested_for','BS-M003-T019-V008'),
 (19,9,3,'recorded_at','BS-M003-T019-V009'),
 (20,1,3,'organization_id','BS-M003-T020-V001'),
 (20,2,3,'case_id','BS-M003-T020-V002'),
 (20,3,3,'request_id','BS-M003-T020-V003'),
 (20,4,3,'sequence_no','BS-M003-T020-V004'),
 (20,5,3,'status_code','BS-M003-T020-V005'),
 (20,6,3,'actor_membership_id','BS-M003-T020-V006'),
 (20,7,3,'note','BS-M003-T020-V007'),
 (20,8,3,'recorded_at','BS-M003-T020-V008'),
 (21,1,4,'region_id','BS-M004-T021-V001'),
 (21,2,4,'parent_region_id','BS-M004-T021-V002'),
 (21,3,4,'region_type','BS-M004-T021-V003'),
 (21,4,4,'region_code','BS-M004-T021-V004'),
 (21,5,4,'name_de','BS-M004-T021-V005'),
 (21,6,4,'name_en','BS-M004-T021-V006'),
 (22,1,4,'organization_id','BS-M004-T022-V001'),
 (22,2,4,'client_id','BS-M004-T022-V002'),
 (22,3,4,'contact_id','BS-M004-T022-V003'),
 (22,4,4,'channel','BS-M004-T022-V004'),
 (22,5,4,'contact_value','BS-M004-T022-V005'),
 (22,6,4,'preferred','BS-M004-T022-V006'),
 (22,7,4,'verified_at','BS-M004-T022-V007'),
 (22,8,4,'valid_from','BS-M004-T022-V008'),
 (22,9,4,'valid_until','BS-M004-T022-V009'),
 (22,10,4,'recorded_at','BS-M004-T022-V010'),
 (23,1,4,'organization_id','BS-M004-T023-V001'),
 (23,2,4,'client_id','BS-M004-T023-V002'),
 (23,3,4,'address_id','BS-M004-T023-V003'),
 (23,4,4,'region_id','BS-M004-T023-V004'),
 (23,5,4,'street_line','BS-M004-T023-V005'),
 (23,6,4,'postal_code','BS-M004-T023-V006'),
 (23,7,4,'locality','BS-M004-T023-V007'),
 (23,8,4,'country_code','BS-M004-T023-V008'),
 (23,9,4,'valid_from','BS-M004-T023-V009'),
 (23,10,4,'valid_until','BS-M004-T023-V010'),
 (24,1,4,'authority_id','BS-M004-T024-V001'),
 (24,2,4,'authority_type','BS-M004-T024-V002'),
 (24,3,4,'official_name','BS-M004-T024-V003'),
 (24,4,4,'office_address','BS-M004-T024-V004'),
 (24,5,4,'telephone','BS-M004-T024-V005'),
 (24,6,4,'email','BS-M004-T024-V006'),
 (24,7,4,'website','BS-M004-T024-V007'),
 (24,8,4,'source_url','BS-M004-T024-V008'),
 (24,9,4,'checked_at','BS-M004-T024-V009'),
 (24,10,4,'active','BS-M004-T024-V010'),
 (25,1,4,'authority_id','BS-M004-T025-V001'),
 (25,2,4,'region_id','BS-M004-T025-V002'),
 (25,3,4,'valid_from','BS-M004-T025-V003'),
 (25,4,4,'valid_until','BS-M004-T025-V004'),
 (25,5,4,'source_url','BS-M004-T025-V005'),
 (26,1,4,'organization_id','BS-M004-T026-V001'),
 (26,2,4,'case_id','BS-M004-T026-V002'),
 (26,3,4,'assignment_id','BS-M004-T026-V003'),
 (26,4,4,'authority_id','BS-M004-T026-V004'),
 (26,5,4,'reference_id','BS-M004-T026-V005'),
 (26,6,4,'purpose_code','BS-M004-T026-V006'),
 (26,7,4,'valid_from','BS-M004-T026-V007'),
 (26,8,4,'valid_until','BS-M004-T026-V008'),
 (26,9,4,'confirmed_by','BS-M004-T026-V009'),
 (26,10,4,'confirmed_at','BS-M004-T026-V010'),
 (27,1,4,'organization_id','BS-M004-T027-V001'),
 (27,2,4,'case_id','BS-M004-T027-V002'),
 (27,3,4,'application_id','BS-M004-T027-V003'),
 (27,4,4,'assignment_id','BS-M004-T027-V004'),
 (27,5,4,'linked_from','BS-M004-T027-V005'),
 (27,6,4,'linked_until','BS-M004-T027-V006'),
 (28,1,5,'type_code','BS-M005-T028-V001'),
 (28,2,5,'label_de','BS-M005-T028-V002'),
 (28,3,5,'label_en','BS-M005-T028-V003'),
 (28,4,5,'active','BS-M005-T028-V004'),
 (29,1,5,'type_code','BS-M005-T029-V001'),
 (29,2,5,'field_code','BS-M005-T029-V002'),
 (29,3,5,'definition_revision','BS-M005-T029-V003'),
 (29,4,5,'field_scope','BS-M005-T029-V004'),
 (29,5,5,'value_type','BS-M005-T029-V005'),
 (29,6,5,'label_de','BS-M005-T029-V006'),
 (29,7,5,'label_en','BS-M005-T029-V007'),
 (29,8,5,'help_de','BS-M005-T029-V008'),
 (29,9,5,'help_en','BS-M005-T029-V009'),
 (29,10,5,'required_flag','BS-M005-T029-V010'),
 (29,11,5,'sensitive_flag','BS-M005-T029-V011'),
 (29,12,5,'display_order','BS-M005-T029-V012'),
 (29,13,5,'active','BS-M005-T029-V013'),
 (30,1,5,'type_code','BS-M005-T030-V001'),
 (30,2,5,'field_code','BS-M005-T030-V002'),
 (30,3,5,'definition_revision','BS-M005-T030-V003'),
 (30,4,5,'field_scope','BS-M005-T030-V004'),
 (30,5,5,'value_type','BS-M005-T030-V005'),
 (30,6,5,'option_code','BS-M005-T030-V006'),
 (30,7,5,'label_de','BS-M005-T030-V007'),
 (30,8,5,'label_en','BS-M005-T030-V008'),
 (30,9,5,'display_order','BS-M005-T030-V009'),
 (31,1,5,'organization_id','BS-M005-T031-V001'),
 (31,2,5,'case_id','BS-M005-T031-V002'),
 (31,3,5,'assignment_id','BS-M005-T031-V003'),
 (31,4,5,'authority_id','BS-M005-T031-V004'),
 (31,5,5,'type_code','BS-M005-T031-V005'),
 (31,6,5,'field_code','BS-M005-T031-V006'),
 (31,7,5,'definition_revision','BS-M005-T031-V007'),
 (31,8,5,'field_scope','BS-M005-T031-V008'),
 (31,9,5,'value_type','BS-M005-T031-V009'),
 (31,10,5,'application_id','BS-M005-T031-V010'),
 (31,11,5,'app_linked_from','BS-M005-T031-V011'),
 (31,12,5,'application_key','BS-M005-T031-V012'),
 (31,13,5,'value_id','BS-M005-T031-V013'),
 (31,14,5,'value_revision','BS-M005-T031-V014'),
 (31,15,5,'text_value','BS-M005-T031-V015'),
 (31,16,5,'integer_value','BS-M005-T031-V016'),
 (31,17,5,'date_value','BS-M005-T031-V017'),
 (31,18,5,'boolean_value','BS-M005-T031-V018'),
 (31,19,5,'choice_value','BS-M005-T031-V019'),
 (31,20,5,'recorded_by','BS-M005-T031-V020'),
 (31,21,5,'recorded_at','BS-M005-T031-V021'),
 (32,1,6,'scope_code','BS-M006-T032-V001'),
 (32,2,6,'label_de','BS-M006-T032-V002'),
 (32,3,6,'label_en','BS-M006-T032-V003'),
 (32,4,6,'express_order_required','BS-M006-T032-V004'),
 (32,5,6,'active','BS-M006-T032-V005'),
 (33,1,6,'module_code','BS-M006-T033-V001'),
 (33,2,6,'label_de','BS-M006-T033-V002'),
 (33,3,6,'label_en','BS-M006-T033-V003'),
 (33,4,6,'portal_eligible','BS-M006-T033-V004'),
 (33,5,6,'active','BS-M006-T033-V005'),
 (34,1,6,'organization_id','BS-M006-T034-V001'),
 (34,2,6,'client_id','BS-M006-T034-V002'),
 (34,3,6,'case_id','BS-M006-T034-V003'),
 (34,4,6,'order_id','BS-M006-T034-V004'),
 (34,5,6,'revision','BS-M006-T034-V005'),
 (34,6,6,'guardian_membership_id','BS-M006-T034-V006'),
 (34,7,6,'court_authority_id','BS-M006-T034-V007'),
 (34,8,6,'source_document_id','BS-M006-T034-V008'),
 (34,9,6,'court_reference','BS-M006-T034-V009'),
 (34,10,6,'decision_kind','BS-M006-T034-V010'),
 (34,11,6,'decision_date','BS-M006-T034-V011'),
 (34,12,6,'effective_from','BS-M006-T034-V012'),
 (34,13,6,'effective_until','BS-M006-T034-V013'),
 (34,14,6,'review_due','BS-M006-T034-V014'),
 (34,15,6,'recorded_by','BS-M006-T034-V015'),
 (34,16,6,'recorded_at','BS-M006-T034-V016'),
 (35,1,6,'organization_id','BS-M006-T035-V001'),
 (35,2,6,'client_id','BS-M006-T035-V002'),
 (35,3,6,'order_id','BS-M006-T035-V003'),
 (35,4,6,'revision','BS-M006-T035-V004'),
 (35,5,6,'scope_code','BS-M006-T035-V005'),
 (35,6,6,'ordered_wording','BS-M006-T035-V006'),
 (35,7,6,'consent_reservation','BS-M006-T035-V007'),
 (35,8,6,'reservation_wording','BS-M006-T035-V008'),
 (36,1,6,'organization_id','BS-M006-T036-V001'),
 (36,2,6,'client_id','BS-M006-T036-V002'),
 (36,3,6,'order_id','BS-M006-T036-V003'),
 (36,4,6,'revision','BS-M006-T036-V004'),
 (36,5,6,'verified_by','BS-M006-T036-V005'),
 (36,6,6,'verified_at','BS-M006-T036-V006'),
 (37,1,6,'organization_id','BS-M006-T037-V001'),
 (37,2,6,'client_id','BS-M006-T037-V002'),
 (37,3,6,'case_id','BS-M006-T037-V003'),
 (37,4,6,'scope_code','BS-M006-T037-V004'),
 (37,5,6,'revision','BS-M006-T037-V005'),
 (37,6,6,'support_mode','BS-M006-T037-V006'),
 (37,7,6,'client_wishes','BS-M006-T037-V007'),
 (37,8,6,'agreed_arrangement','BS-M006-T037-V008'),
 (37,9,6,'effective_from','BS-M006-T037-V009'),
 (37,10,6,'review_due','BS-M006-T037-V010'),
 (37,11,6,'recorded_by','BS-M006-T037-V011'),
 (37,12,6,'recorded_at','BS-M006-T037-V012'),
 (38,1,6,'organization_id','BS-M006-T038-V001'),
 (38,2,6,'client_id','BS-M006-T038-V002'),
 (38,3,6,'case_id','BS-M006-T038-V003'),
 (38,4,6,'module_code','BS-M006-T038-V004'),
 (38,5,6,'revision','BS-M006-T038-V005'),
 (38,6,6,'office_enabled','BS-M006-T038-V006'),
 (38,7,6,'portal_enabled','BS-M006-T038-V007'),
 (38,8,6,'reason','BS-M006-T038-V008'),
 (38,9,6,'recorded_by','BS-M006-T038-V009'),
 (38,10,6,'recorded_at','BS-M006-T038-V010'),
 (39,1,7,'form_code','BS-M007-T039-V001'),
 (39,2,7,'institution_type','BS-M007-T039-V002'),
 (39,3,7,'label_de','BS-M007-T039-V003'),
 (39,4,7,'label_en','BS-M007-T039-V004'),
 (39,5,7,'source_catalog_url','BS-M007-T039-V005'),
 (39,6,7,'active','BS-M007-T039-V006'),
 (39,7,8,'period_policy','BS-M008-T039-V007'),
 (40,1,7,'data_key','BS-M007-T040-V001'),
 (40,2,7,'data_type','BS-M007-T040-V002'),
 (40,3,7,'label_de','BS-M007-T040-V003'),
 (40,4,7,'label_en','BS-M007-T040-V004'),
 (40,5,7,'sensitive_flag','BS-M007-T040-V005'),
 (41,1,7,'template_id','BS-M007-T041-V001'),
 (41,2,7,'form_code','BS-M007-T041-V002'),
 (41,3,7,'version_label','BS-M007-T041-V003'),
 (41,4,7,'mapping_revision','BS-M007-T041-V004'),
 (41,5,7,'issuer_authority_id','BS-M007-T041-V005'),
 (41,6,7,'region_id','BS-M007-T041-V006'),
 (41,7,7,'source_pdf_url','BS-M007-T041-V007'),
 (41,8,7,'pdf_storage_ref','BS-M007-T041-V008'),
 (41,9,7,'pdf_sha256','BS-M007-T041-V009'),
 (41,10,7,'fetched_at','BS-M007-T041-V010'),
 (41,11,7,'effective_from','BS-M007-T041-V011'),
 (41,12,7,'effective_until','BS-M007-T041-V012'),
 (41,13,7,'page_count','BS-M007-T041-V013'),
 (41,14,7,'render_mode','BS-M007-T041-V014'),
 (41,15,8,'reporting_year','BS-M008-T041-V015'),
 (42,1,7,'template_id','BS-M007-T042-V001'),
 (42,2,7,'field_code','BS-M007-T042-V002'),
 (42,3,7,'render_mode','BS-M007-T042-V003'),
 (42,4,7,'data_key','BS-M007-T042-V004'),
 (42,5,7,'data_type','BS-M007-T042-V005'),
 (42,6,7,'label_de','BS-M007-T042-V006'),
 (42,7,7,'label_en','BS-M007-T042-V007'),
 (42,8,7,'field_owner','BS-M007-T042-V008'),
 (42,9,7,'required_flag','BS-M007-T042-V009'),
 (42,10,7,'pdf_field_name','BS-M007-T042-V010'),
 (42,11,7,'page_no','BS-M007-T042-V011'),
 (42,12,7,'x_pt','BS-M007-T042-V012'),
 (42,13,7,'y_pt','BS-M007-T042-V013'),
 (42,14,7,'width_pt','BS-M007-T042-V014'),
 (42,15,7,'height_pt','BS-M007-T042-V015'),
 (42,16,7,'option_mapping','BS-M007-T042-V016'),
 (42,17,7,'display_order','BS-M007-T042-V017'),
 (43,1,7,'organization_id','BS-M007-T043-V001'),
 (43,2,7,'template_id','BS-M007-T043-V002'),
 (43,3,7,'approved_by','BS-M007-T043-V003'),
 (43,4,7,'approved_at','BS-M007-T043-V004'),
 (43,5,7,'withdrawn_at','BS-M007-T043-V005'),
 (44,1,7,'organization_id','BS-M007-T044-V001'),
 (44,2,7,'case_id','BS-M007-T044-V002'),
 (44,3,7,'application_id','BS-M007-T044-V003'),
 (44,4,7,'fill_id','BS-M007-T044-V004'),
 (44,5,7,'revision','BS-M007-T044-V005'),
 (44,6,7,'template_id','BS-M007-T044-V006'),
 (44,7,7,'field_values','BS-M007-T044-V007'),
 (44,8,7,'recorded_by','BS-M007-T044-V008'),
 (44,9,7,'recorded_at','BS-M007-T044-V009'),
 (45,1,7,'organization_id','BS-M007-T045-V001'),
 (45,2,7,'case_id','BS-M007-T045-V002'),
 (45,3,7,'application_id','BS-M007-T045-V003'),
 (45,4,7,'fill_id','BS-M007-T045-V004'),
 (45,5,7,'revision','BS-M007-T045-V005'),
 (45,6,7,'document_id','BS-M007-T045-V006'),
 (45,7,7,'pdf_sha256','BS-M007-T045-V007'),
 (45,8,7,'generated_by','BS-M007-T045-V008'),
 (45,9,7,'generated_at','BS-M007-T045-V009'),
 (46,1,8,'domain_code','BS-M008-T046-V001'),
 (46,2,8,'label_de','BS-M008-T046-V002'),
 (46,3,8,'label_en','BS-M008-T046-V003'),
 (46,4,8,'active','BS-M008-T046-V004'),
 (47,1,8,'law_code','BS-M008-T047-V001'),
 (47,2,8,'label_de','BS-M008-T047-V002'),
 (47,3,8,'label_en','BS-M008-T047-V003'),
 (47,4,8,'official_reference_url','BS-M008-T047-V004'),
 (47,5,8,'active','BS-M008-T047-V005'),
 (48,1,8,'form_code','BS-M008-T048-V001'),
 (48,2,8,'domain_code','BS-M008-T048-V002'),
 (49,1,8,'form_code','BS-M008-T049-V001'),
 (49,2,8,'law_code','BS-M008-T049-V002'),
 (50,1,8,'form_code','BS-M008-T050-V001'),
 (50,2,8,'type_code','BS-M008-T050-V002'),
 (51,1,8,'source_code','BS-M008-T051-V001'),
 (51,2,8,'type_code','BS-M008-T051-V002'),
 (51,3,8,'region_id','BS-M008-T051-V003'),
 (51,4,8,'source_url','BS-M008-T051-V004'),
 (51,5,8,'source_kind','BS-M008-T051-V005'),
 (51,6,8,'checked_on','BS-M008-T051-V006'),
 (51,7,8,'active','BS-M008-T051-V007'),
 (52,1,10,'data_key','BS-M010-T052-V001'),
 (52,2,10,'reuse_scope','BS-M010-T052-V002'),
 (52,3,10,'context_kind','BS-M010-T052-V003'),
 (52,4,10,'active','BS-M010-T052-V004'),
 (53,1,10,'organization_id','BS-M010-T053-V001'),
 (53,2,10,'client_id','BS-M010-T053-V002'),
 (53,3,10,'series_id','BS-M010-T053-V003'),
 (53,4,10,'data_key','BS-M010-T053-V004'),
 (53,5,10,'reuse_scope','BS-M010-T053-V005'),
 (53,6,10,'context_kind','BS-M010-T053-V006'),
 (53,7,10,'case_id','BS-M010-T053-V007'),
 (53,8,10,'application_id','BS-M010-T053-V008'),
 (53,9,10,'authority_id','BS-M010-T053-V009'),
 (53,10,10,'period_from','BS-M010-T053-V010'),
 (53,11,10,'period_until','BS-M010-T053-V011'),
 (53,12,10,'case_key','BS-M010-T053-V012'),
 (53,13,10,'app_key','BS-M010-T053-V013'),
 (53,14,10,'authority_key','BS-M010-T053-V014'),
 (53,15,10,'period_start_key','BS-M010-T053-V015'),
 (53,16,10,'period_end_key','BS-M010-T053-V016'),
 (54,1,10,'organization_id','BS-M010-T054-V001'),
 (54,2,10,'client_id','BS-M010-T054-V002'),
 (54,3,10,'series_id','BS-M010-T054-V003'),
 (54,4,10,'revision','BS-M010-T054-V004'),
 (54,5,10,'effective_from','BS-M010-T054-V005'),
 (54,6,10,'effective_until','BS-M010-T054-V006'),
 (54,7,10,'fact_status','BS-M010-T054-V007'),
 (54,8,10,'value_json','BS-M010-T054-V008'),
 (54,9,10,'source_kind','BS-M010-T054-V009'),
 (54,10,10,'source_case_id','BS-M010-T054-V010'),
 (54,11,10,'source_application_id','BS-M010-T054-V011'),
 (54,12,10,'source_fill_id','BS-M010-T054-V012'),
 (54,13,10,'source_fill_revision','BS-M010-T054-V013'),
 (54,14,10,'source_field_code','BS-M010-T054-V014'),
 (54,15,10,'verified_by','BS-M010-T054-V015'),
 (54,16,10,'recorded_at','BS-M010-T054-V016'),
 (55,1,11,'role_code','BS-M011-T055-V001'),
 (55,2,11,'label_de','BS-M011-T055-V002'),
 (55,3,11,'label_en','BS-M011-T055-V003'),
 (55,4,11,'health_sensitive','BS-M011-T055-V004'),
 (55,5,11,'active','BS-M011-T055-V005'),
 (56,1,11,'status_code','BS-M011-T056-V001'),
 (56,2,11,'label_de','BS-M011-T056-V002'),
 (56,3,11,'label_en','BS-M011-T056-V003'),
 (56,4,11,'active','BS-M011-T056-V004'),
 (57,1,11,'program_code','BS-M011-T057-V001'),
 (57,2,11,'label_de','BS-M011-T057-V002'),
 (57,3,11,'label_en','BS-M011-T057-V003'),
 (57,4,11,'law_code','BS-M011-T057-V004'),
 (57,5,11,'active','BS-M011-T057-V005'),
 (58,1,11,'mark_code','BS-M011-T058-V001'),
 (58,2,11,'label_de','BS-M011-T058-V002'),
 (58,3,11,'label_en','BS-M011-T058-V003'),
 (58,4,11,'active','BS-M011-T058-V004'),
 (59,1,11,'organization_id','BS-M011-T059-V001'),
 (59,2,11,'case_id','BS-M011-T059-V002'),
 (59,3,11,'client_id','BS-M011-T059-V003'),
 (59,4,11,'record_id','BS-M011-T059-V004'),
 (59,5,11,'revision','BS-M011-T059-V005'),
 (59,6,11,'role_code','BS-M011-T059-V006'),
 (59,7,11,'authority_id','BS-M011-T059-V007'),
 (59,8,11,'contact_name','BS-M011-T059-V008'),
 (59,9,11,'organization_name','BS-M011-T059-V009'),
 (59,10,11,'specialty','BS-M011-T059-V010'),
 (59,11,11,'practice_address','BS-M011-T059-V011'),
 (59,12,11,'telephone','BS-M011-T059-V012'),
 (59,13,11,'email','BS-M011-T059-V013'),
 (59,14,11,'service_notes','BS-M011-T059-V014'),
 (59,15,11,'valid_from','BS-M011-T059-V015'),
 (59,16,11,'valid_until','BS-M011-T059-V016'),
 (59,17,11,'source_document_id','BS-M011-T059-V017'),
 (59,18,11,'recorded_by','BS-M011-T059-V018'),
 (59,19,11,'recorded_at','BS-M011-T059-V019'),
 (60,1,11,'organization_id','BS-M011-T060-V001'),
 (60,2,11,'case_id','BS-M011-T060-V002'),
 (60,3,11,'client_id','BS-M011-T060-V003'),
 (60,4,11,'record_id','BS-M011-T060-V004'),
 (60,5,11,'revision','BS-M011-T060-V005'),
 (60,6,11,'status_code','BS-M011-T060-V006'),
 (60,7,11,'employer_name','BS-M011-T060-V007'),
 (60,8,11,'occupation','BS-M011-T060-V008'),
 (60,9,11,'workplace','BS-M011-T060-V009'),
 (60,10,11,'weekly_hours','BS-M011-T060-V010'),
 (60,11,11,'arrangement_note','BS-M011-T060-V011'),
 (60,12,11,'valid_from','BS-M011-T060-V012'),
 (60,13,11,'valid_until','BS-M011-T060-V013'),
 (60,14,11,'source_document_id','BS-M011-T060-V014'),
 (60,15,11,'recorded_by','BS-M011-T060-V015'),
 (60,16,11,'recorded_at','BS-M011-T060-V016'),
 (61,1,11,'organization_id','BS-M011-T061-V001'),
 (61,2,11,'case_id','BS-M011-T061-V002'),
 (61,3,11,'client_id','BS-M011-T061-V003'),
 (61,4,11,'record_id','BS-M011-T061-V004'),
 (61,5,11,'revision','BS-M011-T061-V005'),
 (61,6,11,'program_code','BS-M011-T061-V006'),
 (61,7,11,'authority_id','BS-M011-T061-V007'),
 (61,8,11,'benefit_status','BS-M011-T061-V008'),
 (61,9,11,'reference_number','BS-M011-T061-V009'),
 (61,10,11,'amount_minor','BS-M011-T061-V010'),
 (61,11,11,'payment_interval','BS-M011-T061-V011'),
 (61,12,11,'review_due','BS-M011-T061-V012'),
 (61,13,11,'valid_from','BS-M011-T061-V013'),
 (61,14,11,'valid_until','BS-M011-T061-V014'),
 (61,15,11,'source_document_id','BS-M011-T061-V015'),
 (61,16,11,'recorded_by','BS-M011-T061-V016'),
 (61,17,11,'recorded_at','BS-M011-T061-V017'),
 (62,1,11,'organization_id','BS-M011-T062-V001'),
 (62,2,11,'case_id','BS-M011-T062-V002'),
 (62,3,11,'client_id','BS-M011-T062-V003'),
 (62,4,11,'record_id','BS-M011-T062-V004'),
 (62,5,11,'revision','BS-M011-T062-V005'),
 (62,6,11,'condition_kind','BS-M011-T062-V006'),
 (62,7,11,'condition_label','BS-M011-T062-V007'),
 (62,8,11,'classification_system','BS-M011-T062-V008'),
 (62,9,11,'classification_code','BS-M011-T062-V009'),
 (62,10,11,'evidence_status','BS-M011-T062-V010'),
 (62,11,11,'functional_notes','BS-M011-T062-V011'),
 (62,12,11,'condition_status','BS-M011-T062-V012'),
 (62,13,11,'valid_from','BS-M011-T062-V013'),
 (62,14,11,'valid_until','BS-M011-T062-V014'),
 (62,15,11,'source_document_id','BS-M011-T062-V015'),
 (62,16,11,'recorded_by','BS-M011-T062-V016'),
 (62,17,11,'recorded_at','BS-M011-T062-V017'),
 (63,1,11,'organization_id','BS-M011-T063-V001'),
 (63,2,11,'case_id','BS-M011-T063-V002'),
 (63,3,11,'client_id','BS-M011-T063-V003'),
 (63,4,11,'record_id','BS-M011-T063-V004'),
 (63,5,11,'revision','BS-M011-T063-V005'),
 (63,6,11,'authority_id','BS-M011-T063-V006'),
 (63,7,11,'decision_state','BS-M011-T063-V007'),
 (63,8,11,'gdb','BS-M011-T063-V008'),
 (63,9,11,'decision_date','BS-M011-T063-V009'),
 (63,10,11,'review_due','BS-M011-T063-V010'),
 (63,11,11,'reference_number','BS-M011-T063-V011'),
 (63,12,11,'valid_from','BS-M011-T063-V012'),
 (63,13,11,'valid_until','BS-M011-T063-V013'),
 (63,14,11,'source_document_id','BS-M011-T063-V014'),
 (63,15,11,'recorded_by','BS-M011-T063-V015'),
 (63,16,11,'recorded_at','BS-M011-T063-V016'),
 (64,1,11,'organization_id','BS-M011-T064-V001'),
 (64,2,11,'case_id','BS-M011-T064-V002'),
 (64,3,11,'client_id','BS-M011-T064-V003'),
 (64,4,11,'record_id','BS-M011-T064-V004'),
 (64,5,11,'revision','BS-M011-T064-V005'),
 (64,6,11,'decision_state','BS-M011-T064-V006'),
 (64,7,11,'mark_code','BS-M011-T064-V007'),
 (64,8,11,'recorded_by','BS-M011-T064-V008'),
 (64,9,11,'recorded_at','BS-M011-T064-V009'),
 (65,1,11,'organization_id','BS-M011-T065-V001'),
 (65,2,11,'case_id','BS-M011-T065-V002'),
 (65,3,11,'client_id','BS-M011-T065-V003'),
 (65,4,11,'record_id','BS-M011-T065-V004'),
 (65,5,11,'revision','BS-M011-T065-V005'),
 (65,6,11,'authority_id','BS-M011-T065-V006'),
 (65,7,11,'decision_state','BS-M011-T065-V007'),
 (65,8,11,'care_grade','BS-M011-T065-V008'),
 (65,9,11,'decision_date','BS-M011-T065-V009'),
 (65,10,11,'review_due','BS-M011-T065-V010'),
 (65,11,11,'valid_from','BS-M011-T065-V011'),
 (65,12,11,'valid_until','BS-M011-T065-V012'),
 (65,13,11,'source_document_id','BS-M011-T065-V013'),
 (65,14,11,'recorded_by','BS-M011-T065-V014'),
 (65,15,11,'recorded_at','BS-M011-T065-V015'),
 (66,1,11,'organization_id','BS-M011-T066-V001'),
 (66,2,11,'case_id','BS-M011-T066-V002'),
 (66,3,11,'client_id','BS-M011-T066-V003'),
 (66,4,11,'record_id','BS-M011-T066-V004'),
 (66,5,11,'revision','BS-M011-T066-V005'),
 (66,6,11,'relationship_code','BS-M011-T066-V006'),
 (66,7,11,'person_label','BS-M011-T066-V007'),
 (66,8,11,'birth_year','BS-M011-T066-V008'),
 (66,9,11,'cohabits','BS-M011-T066-V009'),
 (66,10,11,'benefit_household_status','BS-M011-T066-V010'),
 (66,11,11,'valid_from','BS-M011-T066-V011'),
 (66,12,11,'valid_until','BS-M011-T066-V012'),
 (66,13,11,'source_document_id','BS-M011-T066-V013'),
 (66,14,11,'recorded_by','BS-M011-T066-V014'),
 (66,15,11,'recorded_at','BS-M011-T066-V015'),
 (67,1,11,'organization_id','BS-M011-T067-V001'),
 (67,2,11,'case_id','BS-M011-T067-V002'),
 (67,3,11,'client_id','BS-M011-T067-V003'),
 (67,4,11,'record_id','BS-M011-T067-V004'),
 (67,5,11,'revision','BS-M011-T067-V005'),
 (67,6,11,'item_kind','BS-M011-T067-V006'),
 (67,7,11,'title','BS-M011-T067-V007'),
 (67,8,11,'item_status','BS-M011-T067-V008'),
 (67,9,11,'assigned_membership_id','BS-M011-T067-V009'),
 (67,10,11,'start_at','BS-M011-T067-V010'),
 (67,11,11,'due_at','BS-M011-T067-V011'),
 (67,12,11,'timezone_name','BS-M011-T067-V012'),
 (67,13,11,'sensitive_flag','BS-M011-T067-V013'),
 (67,14,11,'valid_from','BS-M011-T067-V014'),
 (67,15,11,'valid_until','BS-M011-T067-V015'),
 (67,16,11,'source_document_id','BS-M011-T067-V016'),
 (67,17,11,'recorded_by','BS-M011-T067-V017'),
 (67,18,11,'recorded_at','BS-M011-T067-V018'),
 (68,1,11,'organization_id','BS-M011-T068-V001'),
 (68,2,11,'case_id','BS-M011-T068-V002'),
 (68,3,11,'client_id','BS-M011-T068-V003'),
 (68,4,11,'record_id','BS-M011-T068-V004'),
 (68,5,11,'revision','BS-M011-T068-V005'),
 (68,6,11,'direction','BS-M011-T068-V006'),
 (68,7,11,'channel','BS-M011-T068-V007'),
 (68,8,11,'correspondence_status','BS-M011-T068-V008'),
 (68,9,11,'subject','BS-M011-T068-V009'),
 (68,10,11,'authority_id','BS-M011-T068-V010'),
 (68,11,11,'event_at','BS-M011-T068-V011'),
 (68,12,11,'transmission_reference','BS-M011-T068-V012'),
 (68,13,11,'valid_from','BS-M011-T068-V013'),
 (68,14,11,'valid_until','BS-M011-T068-V014'),
 (68,15,11,'source_document_id','BS-M011-T068-V015'),
 (68,16,11,'recorded_by','BS-M011-T068-V016'),
 (68,17,11,'recorded_at','BS-M011-T068-V017'),
 (69,1,11,'organization_id','BS-M011-T069-V001'),
 (69,2,11,'case_id','BS-M011-T069-V002'),
 (69,3,11,'client_id','BS-M011-T069-V003'),
 (69,4,11,'record_id','BS-M011-T069-V004'),
 (69,5,11,'revision','BS-M011-T069-V005'),
 (69,6,11,'contract_kind','BS-M011-T069-V006'),
 (69,7,11,'contract_label','BS-M011-T069-V007'),
 (69,8,11,'authority_id','BS-M011-T069-V008'),
 (69,9,11,'contract_reference','BS-M011-T069-V009'),
 (69,10,11,'contract_status','BS-M011-T069-V010'),
 (69,11,11,'recurring_amount_minor','BS-M011-T069-V011'),
 (69,12,11,'payment_interval','BS-M011-T069-V012'),
 (69,13,11,'notice_due','BS-M011-T069-V013'),
 (69,14,11,'valid_from','BS-M011-T069-V014'),
 (69,15,11,'valid_until','BS-M011-T069-V015'),
 (69,16,11,'source_document_id','BS-M011-T069-V016'),
 (69,17,11,'recorded_by','BS-M011-T069-V017'),
 (69,18,11,'recorded_at','BS-M011-T069-V018'),
 (70,1,11,'organization_id','BS-M011-T070-V001'),
 (70,2,11,'case_id','BS-M011-T070-V002'),
 (70,3,11,'client_id','BS-M011-T070-V003'),
 (70,4,11,'account_id','BS-M011-T070-V004'),
 (70,5,11,'authority_id','BS-M011-T070-V005'),
 (70,6,11,'account_label','BS-M011-T070-V006'),
 (70,7,11,'masked_account_ref','BS-M011-T070-V007'),
 (70,8,11,'currency','BS-M011-T070-V008'),
 (70,9,11,'valid_from','BS-M011-T070-V009'),
 (70,10,11,'valid_until','BS-M011-T070-V010'),
 (70,11,11,'source_document_id','BS-M011-T070-V011'),
 (70,12,11,'recorded_by','BS-M011-T070-V012'),
 (70,13,11,'recorded_at','BS-M011-T070-V013'),
 (71,1,11,'organization_id','BS-M011-T071-V001'),
 (71,2,11,'case_id','BS-M011-T071-V002'),
 (71,3,11,'client_id','BS-M011-T071-V003'),
 (71,4,11,'account_id','BS-M011-T071-V004'),
 (71,5,11,'entry_id','BS-M011-T071-V005'),
 (71,6,11,'currency','BS-M011-T071-V006'),
 (71,7,11,'booked_on','BS-M011-T071-V007'),
 (71,8,11,'amount_minor','BS-M011-T071-V008'),
 (71,9,11,'external_reference','BS-M011-T071-V009'),
 (71,10,11,'counterparty_label','BS-M011-T071-V010'),
 (71,11,11,'description','BS-M011-T071-V011'),
 (71,12,11,'reverses_entry_id','BS-M011-T071-V012'),
 (71,13,11,'source_document_id','BS-M011-T071-V013'),
 (71,14,11,'recorded_by','BS-M011-T071-V014'),
 (71,15,11,'recorded_at','BS-M011-T071-V015'),
 (72,1,11,'organization_id','BS-M011-T072-V001'),
 (72,2,11,'case_id','BS-M011-T072-V002'),
 (72,3,11,'client_id','BS-M011-T072-V003'),
 (72,4,11,'record_id','BS-M011-T072-V004'),
 (72,5,11,'revision','BS-M011-T072-V005'),
 (72,6,11,'position_kind','BS-M011-T072-V006'),
 (72,7,11,'position_label','BS-M011-T072-V007'),
 (72,8,11,'currency','BS-M011-T072-V008'),
 (72,9,11,'amount_minor','BS-M011-T072-V009'),
 (72,10,11,'valued_on','BS-M011-T072-V010'),
 (72,11,11,'authority_id','BS-M011-T072-V011'),
 (72,12,11,'valid_from','BS-M011-T072-V012'),
 (72,13,11,'valid_until','BS-M011-T072-V013'),
 (72,14,11,'source_document_id','BS-M011-T072-V014'),
 (72,15,11,'recorded_by','BS-M011-T072-V015'),
 (72,16,11,'recorded_at','BS-M011-T072-V016'),
 (73,1,12,'question_code','BS-M012-T073-V001'),
 (73,2,12,'label_de','BS-M012-T073-V002'),
 (73,3,12,'label_en','BS-M012-T073-V003'),
 (73,4,12,'health_sensitive','BS-M012-T073-V004'),
 (73,5,12,'active','BS-M012-T073-V005'),
 (74,1,12,'organization_id','BS-M012-T074-V001'),
 (74,2,12,'case_id','BS-M012-T074-V002'),
 (74,3,12,'client_id','BS-M012-T074-V003'),
 (74,4,12,'candidate_id','BS-M012-T074-V004'),
 (74,5,12,'revision','BS-M012-T074-V005'),
 (74,6,12,'source_document_id','BS-M012-T074-V006'),
 (74,7,12,'document_kind','BS-M012-T074-V007'),
 (74,8,12,'extraction_method','BS-M012-T074-V008'),
 (74,9,12,'candidate_fields','BS-M012-T074-V009'),
 (74,10,12,'status','BS-M012-T074-V010'),
 (74,11,12,'review_note','BS-M012-T074-V011'),
 (74,12,12,'recorded_by','BS-M012-T074-V012'),
 (74,13,12,'recorded_at','BS-M012-T074-V013'),
 (75,1,12,'organization_id','BS-M012-T075-V001'),
 (75,2,12,'case_id','BS-M012-T075-V002'),
 (75,3,12,'client_id','BS-M012-T075-V003'),
 (75,4,12,'item_id','BS-M012-T075-V004'),
 (75,5,12,'revision','BS-M012-T075-V005'),
 (75,6,12,'question_code','BS-M012-T075-V006'),
 (75,7,12,'status','BS-M012-T075-V007'),
 (75,8,12,'collection_channel','BS-M012-T075-V008'),
 (75,9,12,'reason','BS-M012-T075-V009'),
 (75,10,12,'source_document_id','BS-M012-T075-V010'),
 (75,11,12,'recorded_by','BS-M012-T075-V011'),
 (75,12,12,'recorded_at','BS-M012-T075-V012'),
 (76,1,12,'organization_id','BS-M012-T076-V001'),
 (76,2,12,'case_id','BS-M012-T076-V002'),
 (76,3,12,'client_id','BS-M012-T076-V003'),
 (76,4,12,'notice_id','BS-M012-T076-V004'),
 (76,5,12,'revision','BS-M012-T076-V005'),
 (76,6,12,'authority_id','BS-M012-T076-V006'),
 (76,7,12,'order_id','BS-M012-T076-V007'),
 (76,8,12,'order_revision','BS-M012-T076-V008'),
 (76,9,12,'scope_code','BS-M012-T076-V009'),
 (76,10,12,'proof_document_id','BS-M012-T076-V010'),
 (76,11,12,'proof_kind','BS-M012-T076-V011'),
 (76,12,12,'purpose','BS-M012-T076-V012'),
 (76,13,12,'necessity_reason','BS-M012-T076-V013'),
 (76,14,12,'data_minimization_reviewed','BS-M012-T076-V014'),
 (76,15,12,'status','BS-M012-T076-V015'),
 (76,16,12,'transmission_reference','BS-M012-T076-V016'),
 (76,17,12,'sent_at','BS-M012-T076-V017'),
 (76,18,12,'recorded_by','BS-M012-T076-V018'),
 (76,19,12,'recorded_at','BS-M012-T076-V019'),
 (77,1,13,'organization_id','BS-M013-T077-V001'),
 (77,2,13,'case_id','BS-M013-T077-V002'),
 (77,3,13,'client_id','BS-M013-T077-V003'),
 (77,4,13,'notice_id','BS-M013-T077-V004'),
 (77,5,13,'notice_document_id','BS-M013-T077-V005'),
 (77,6,13,'version_label','BS-M013-T077-V006'),
 (77,7,13,'delivered_at','BS-M013-T077-V007'),
 (77,8,13,'delivery_method','BS-M013-T077-V008'),
 (77,9,13,'acknowledgement','BS-M013-T077-V009'),
 (77,10,13,'recorded_by','BS-M013-T077-V010'),
 (77,11,13,'recorded_at','BS-M013-T077-V011'),
 (78,1,13,'organization_id','BS-M013-T078-V001'),
 (78,2,13,'case_id','BS-M013-T078-V002'),
 (78,3,13,'client_id','BS-M013-T078-V003'),
 (78,4,13,'review_id','BS-M013-T078-V004'),
 (78,5,13,'revision','BS-M013-T078-V005'),
 (78,6,13,'source_authority_id','BS-M013-T078-V006'),
 (78,7,13,'recipient_authority_id','BS-M013-T078-V007'),
 (78,8,13,'recipient_office','BS-M013-T078-V008'),
 (78,9,13,'purpose','BS-M013-T078-V009'),
 (78,10,13,'data_categories','BS-M013-T078-V010'),
 (78,11,13,'health_data','BS-M013-T078-V011'),
 (78,12,13,'legal_basis_art6','BS-M013-T078-V012'),
 (78,13,13,'legal_basis_art9','BS-M013-T078-V013'),
 (78,14,13,'secrecy_basis','BS-M013-T078-V014'),
 (78,15,13,'decision_maker','BS-M013-T078-V015'),
 (78,16,13,'decision_capacity','BS-M013-T078-V016'),
 (78,17,13,'capacity_evidence','BS-M013-T078-V017'),
 (78,18,13,'order_id','BS-M013-T078-V018'),
 (78,19,13,'order_revision','BS-M013-T078-V019'),
 (78,20,13,'scope_code','BS-M013-T078-V020'),
 (78,21,13,'evidence_document_id','BS-M013-T078-V021'),
 (78,22,13,'validity_from','BS-M013-T078-V022'),
 (78,23,13,'validity_until','BS-M013-T078-V023'),
 (78,24,13,'status','BS-M013-T078-V024'),
 (78,25,13,'review_reason','BS-M013-T078-V025'),
 (78,26,13,'recorded_by','BS-M013-T078-V026'),
 (78,27,13,'recorded_at','BS-M013-T078-V027'),
 (79,1,13,'insurance_code','BS-M013-T079-V001'),
 (79,2,13,'label_de','BS-M013-T079-V002'),
 (79,3,13,'label_en','BS-M013-T079-V003'),
 (79,4,13,'active','BS-M013-T079-V004'),
 (80,1,13,'organization_id','BS-M013-T080-V001'),
 (80,2,13,'case_id','BS-M013-T080-V002'),
 (80,3,13,'client_id','BS-M013-T080-V003'),
 (80,4,13,'record_id','BS-M013-T080-V004'),
 (80,5,13,'revision','BS-M013-T080-V005'),
 (80,6,13,'insurance_code','BS-M013-T080-V006'),
 (80,7,13,'insured_subject_kind','BS-M013-T080-V007'),
 (80,8,13,'insured_subject_ref','BS-M013-T080-V008'),
 (80,9,13,'recorded_by','BS-M013-T080-V009'),
 (80,10,13,'recorded_at','BS-M013-T080-V010'),
 (81,1,13,'organization_id','BS-M013-T081-V001'),
 (81,2,13,'case_id','BS-M013-T081-V002'),
 (81,3,13,'client_id','BS-M013-T081-V003'),
 (81,4,13,'event_id','BS-M013-T081-V004'),
 (81,5,13,'application_id','BS-M013-T081-V005'),
 (81,6,13,'fill_id','BS-M013-T081-V006'),
 (81,7,13,'target_revision','BS-M013-T081-V007'),
 (81,8,13,'source_series_id','BS-M013-T081-V008'),
 (81,9,13,'source_revision','BS-M013-T081-V009'),
 (81,10,13,'field_code','BS-M013-T081-V010'),
 (81,11,13,'as_of_date','BS-M013-T081-V011'),
 (81,12,13,'outcome','BS-M013-T081-V012'),
 (81,13,13,'reason','BS-M013-T081-V013'),
 (81,14,13,'result_revision','BS-M013-T081-V014'),
 (81,15,13,'recorded_by','BS-M013-T081-V015'),
 (81,16,13,'recorded_at','BS-M013-T081-V016'),
 (82,1,14,'organization_id','BS-M014-T082-V001'),
 (82,2,14,'case_id','BS-M014-T082-V002'),
 (82,3,14,'client_id','BS-M014-T082-V003'),
 (82,4,14,'case_number','BS-M014-T082-V004'),
 (82,5,14,'recorded_by','BS-M014-T082-V005'),
 (82,6,14,'recorded_at','BS-M014-T082-V006'),
 (83,1,14,'organization_id','BS-M014-T083-V001'),
 (83,2,14,'case_id','BS-M014-T083-V002'),
 (83,3,14,'client_id','BS-M014-T083-V003'),
 (83,4,14,'target_id','BS-M014-T083-V004'),
 (83,5,14,'address_path','BS-M014-T083-V005'),
 (83,6,14,'target_kind','BS-M014-T083-V006'),
 (83,7,14,'revision_mode','BS-M014-T083-V007'),
 (83,8,14,'application_id','BS-M014-T083-V008'),
 (83,9,14,'fact_series_id','BS-M014-T083-V009'),
 (83,10,14,'contract_id','BS-M014-T083-V010'),
 (83,11,14,'pinned_application_revision','BS-M014-T083-V011'),
 (83,12,14,'pinned_fact_revision','BS-M014-T083-V012'),
 (83,13,14,'pinned_contract_revision','BS-M014-T083-V013'),
 (83,14,14,'recorded_by','BS-M014-T083-V014'),
 (83,15,14,'recorded_at','BS-M014-T083-V015'),
 (84,1,14,'organization_id','BS-M014-T084-V001'),
 (84,2,14,'case_id','BS-M014-T084-V002'),
 (84,3,14,'client_id','BS-M014-T084-V003'),
 (84,4,14,'link_id','BS-M014-T084-V004'),
 (84,5,14,'target_id','BS-M014-T084-V005'),
 (84,6,14,'token_sha256','BS-M014-T084-V006'),
 (84,7,14,'recipient_membership_id','BS-M014-T084-V007'),
 (84,8,14,'purpose','BS-M014-T084-V008'),
 (84,9,14,'expires_at','BS-M014-T084-V009'),
 (84,10,14,'max_redemptions','BS-M014-T084-V010'),
 (84,11,14,'recorded_by','BS-M014-T084-V011'),
 (84,12,14,'recorded_at','BS-M014-T084-V012'),
 (85,1,14,'organization_id','BS-M014-T085-V001'),
 (85,2,14,'case_id','BS-M014-T085-V002'),
 (85,3,14,'client_id','BS-M014-T085-V003'),
 (85,4,14,'link_id','BS-M014-T085-V004'),
 (85,5,14,'reason','BS-M014-T085-V005'),
 (85,6,14,'recorded_by','BS-M014-T085-V006'),
 (85,7,14,'recorded_at','BS-M014-T085-V007'),
 (86,1,14,'event_id','BS-M014-T086-V001'),
 (86,2,14,'organization_id','BS-M014-T086-V002'),
 (86,3,14,'case_id','BS-M014-T086-V003'),
 (86,4,14,'client_id','BS-M014-T086-V004'),
 (86,5,14,'link_id','BS-M014-T086-V005'),
 (86,6,14,'outcome','BS-M014-T086-V006'),
 (86,7,14,'resolved_revision','BS-M014-T086-V007'),
 (86,8,14,'recorded_by','BS-M014-T086-V008'),
 (86,9,14,'recorded_at','BS-M014-T086-V009'),
 (87,1,15,'locale_code','BS-M015-T087-V001'),
 (87,2,15,'native_name','BS-M015-T087-V002'),
 (88,1,16,'organization_id','BS-M016-T088-V001'),
 (88,2,16,'grant_id','BS-M016-T088-V002'),
 (88,3,16,'membership_id','BS-M016-T088-V003'),
 (88,4,16,'permission_code','BS-M016-T088-V004'),
 (88,5,16,'valid_from','BS-M016-T088-V005'),
 (88,6,16,'valid_until','BS-M016-T088-V006'),
 (88,7,16,'recorded_by','BS-M016-T088-V007'),
 (88,8,16,'recorded_at','BS-M016-T088-V008'),
 (89,1,16,'organization_id','BS-M016-T089-V001'),
 (89,2,16,'grant_id','BS-M016-T089-V002'),
 (89,3,16,'recorded_by','BS-M016-T089-V003'),
 (89,4,16,'recorded_at','BS-M016-T089-V004'),
 (90,1,16,'organization_id','BS-M016-T090-V001'),
 (90,2,16,'type_id','BS-M016-T090-V002'),
 (90,3,16,'type_code','BS-M016-T090-V003'),
 (90,4,16,'recorded_by','BS-M016-T090-V004'),
 (90,5,16,'recorded_at','BS-M016-T090-V005'),
 (91,1,16,'organization_id','BS-M016-T091-V001'),
 (91,2,16,'type_id','BS-M016-T091-V002'),
 (91,3,16,'label_de','BS-M016-T091-V003'),
 (91,4,16,'label_en','BS-M016-T091-V004'),
 (91,5,16,'active','BS-M016-T091-V005'),
 (91,6,16,'valid_from','BS-M016-T091-V006'),
 (91,7,16,'valid_until','BS-M016-T091-V007'),
 (91,8,16,'recorded_by','BS-M016-T091-V008'),
 (91,9,16,'recorded_at','BS-M016-T091-V009'),
 (91,10,16,'revision','BS-M016-T091-V010'),
 (91,11,16,'predecessor_revision','BS-M016-T091-V011'),
 (92,1,16,'organization_id','BS-M016-T092-V001'),
 (92,2,16,'type_id','BS-M016-T092-V002'),
 (92,3,16,'field_id','BS-M016-T092-V003'),
 (92,4,16,'type_revision','BS-M016-T092-V004'),
 (92,5,16,'field_key','BS-M016-T092-V005'),
 (92,6,16,'field_type','BS-M016-T092-V006'),
 (92,7,16,'label_de','BS-M016-T092-V007'),
 (92,8,16,'label_en','BS-M016-T092-V008'),
 (92,9,16,'required_flag','BS-M016-T092-V009'),
 (92,10,16,'sensitive_flag','BS-M016-T092-V010'),
 (92,11,16,'recorded_by','BS-M016-T092-V011'),
 (92,12,16,'recorded_at','BS-M016-T092-V012'),
 (93,1,16,'organization_id','BS-M016-T093-V001'),
 (93,2,16,'case_id','BS-M016-T093-V002'),
 (93,3,16,'client_id','BS-M016-T093-V003'),
 (93,4,16,'initiative_id','BS-M016-T093-V004'),
 (93,5,16,'type_id','BS-M016-T093-V005'),
 (93,6,16,'type_revision','BS-M016-T093-V006'),
 (93,7,16,'recorded_by','BS-M016-T093-V007'),
 (93,8,16,'recorded_at','BS-M016-T093-V008'),
 (94,1,16,'organization_id','BS-M016-T094-V001'),
 (94,2,16,'case_id','BS-M016-T094-V002'),
 (94,3,16,'client_id','BS-M016-T094-V003'),
 (94,4,16,'initiative_id','BS-M016-T094-V004'),
 (94,5,16,'title','BS-M016-T094-V005'),
 (94,6,16,'initiative_status','BS-M016-T094-V006'),
 (94,7,16,'summary','BS-M016-T094-V007'),
 (94,8,16,'valid_from','BS-M016-T094-V008'),
 (94,9,16,'valid_until','BS-M016-T094-V009'),
 (94,10,16,'source_document_id','BS-M016-T094-V010'),
 (94,11,16,'recorded_by','BS-M016-T094-V011'),
 (94,12,16,'recorded_at','BS-M016-T094-V012'),
 (94,13,16,'revision','BS-M016-T094-V013'),
 (94,14,16,'predecessor_revision','BS-M016-T094-V014'),
 (95,1,16,'organization_id','BS-M016-T095-V001'),
 (95,2,16,'case_id','BS-M016-T095-V002'),
 (95,3,16,'client_id','BS-M016-T095-V003'),
 (95,4,16,'initiative_id','BS-M016-T095-V004'),
 (95,5,16,'type_id','BS-M016-T095-V005'),
 (95,6,16,'field_id','BS-M016-T095-V006'),
 (95,7,16,'type_revision','BS-M016-T095-V007'),
 (95,8,16,'initiative_revision','BS-M016-T095-V008'),
 (95,9,16,'value_json','BS-M016-T095-V009'),
 (95,10,16,'recorded_by','BS-M016-T095-V010'),
 (95,11,16,'recorded_at','BS-M016-T095-V011'),
 (96,1,17,'organization_id','BS-M017-T096-V001'),
 (96,2,17,'case_id','BS-M017-T096-V002'),
 (96,3,17,'client_id','BS-M017-T096-V003'),
 (96,4,17,'initiative_id','BS-M017-T096-V004'),
 (96,5,17,'assignment_id','BS-M017-T096-V005'),
 (96,6,17,'party_role','BS-M017-T096-V006'),
 (96,7,17,'case_authority_assignment_id','BS-M017-T096-V007'),
 (96,8,17,'assignment_state','BS-M017-T096-V008'),
 (96,9,17,'valid_from','BS-M017-T096-V009'),
 (96,10,17,'valid_until','BS-M017-T096-V010'),
 (96,11,17,'source_document_id','BS-M017-T096-V011'),
 (96,12,17,'recorded_by','BS-M017-T096-V012'),
 (96,13,17,'recorded_at','BS-M017-T096-V013'),
 (96,14,17,'revision','BS-M017-T096-V014'),
 (96,15,17,'predecessor_revision','BS-M017-T096-V015'),
 (97,1,17,'organization_id','BS-M017-T097-V001'),
 (97,2,17,'case_id','BS-M017-T097-V002'),
 (97,3,17,'client_id','BS-M017-T097-V003'),
 (97,4,17,'initiative_id','BS-M017-T097-V004'),
 (97,5,17,'link_id','BS-M017-T097-V005'),
 (97,6,17,'application_id','BS-M017-T097-V006'),
 (97,7,17,'application_revision','BS-M017-T097-V007'),
 (97,8,17,'relation_state','BS-M017-T097-V008'),
 (97,9,17,'valid_from','BS-M017-T097-V009'),
 (97,10,17,'valid_until','BS-M017-T097-V010'),
 (97,11,17,'recorded_by','BS-M017-T097-V011'),
 (97,12,17,'recorded_at','BS-M017-T097-V012'),
 (97,13,17,'revision','BS-M017-T097-V013'),
 (97,14,17,'predecessor_revision','BS-M017-T097-V014'),
 (98,1,17,'organization_id','BS-M017-T098-V001'),
 (98,2,17,'case_id','BS-M017-T098-V002'),
 (98,3,17,'client_id','BS-M017-T098-V003'),
 (98,4,17,'initiative_id','BS-M017-T098-V004'),
 (98,5,17,'link_id','BS-M017-T098-V005'),
 (98,6,17,'document_id','BS-M017-T098-V006'),
 (98,7,17,'relation_state','BS-M017-T098-V007'),
 (98,8,17,'relation_code','BS-M017-T098-V008'),
 (98,9,17,'valid_from','BS-M017-T098-V009'),
 (98,10,17,'valid_until','BS-M017-T098-V010'),
 (98,11,17,'recorded_by','BS-M017-T098-V011'),
 (98,12,17,'recorded_at','BS-M017-T098-V012'),
 (98,13,17,'revision','BS-M017-T098-V013'),
 (98,14,17,'predecessor_revision','BS-M017-T098-V014'),
 (99,1,17,'organization_id','BS-M017-T099-V001'),
 (99,2,17,'case_id','BS-M017-T099-V002'),
 (99,3,17,'client_id','BS-M017-T099-V003'),
 (99,4,17,'initiative_id','BS-M017-T099-V004'),
 (99,5,17,'link_id','BS-M017-T099-V005'),
 (99,6,17,'target_record_id','BS-M017-T099-V006'),
 (99,7,17,'target_revision','BS-M017-T099-V007'),
 (99,8,17,'relation_state','BS-M017-T099-V008'),
 (99,9,17,'relation_code','BS-M017-T099-V009'),
 (99,10,17,'valid_from','BS-M017-T099-V010'),
 (99,11,17,'valid_until','BS-M017-T099-V011'),
 (99,12,17,'recorded_by','BS-M017-T099-V012'),
 (99,13,17,'recorded_at','BS-M017-T099-V013'),
 (99,14,17,'revision','BS-M017-T099-V014'),
 (99,15,17,'predecessor_revision','BS-M017-T099-V015'),
 (100,1,17,'organization_id','BS-M017-T100-V001'),
 (100,2,17,'case_id','BS-M017-T100-V002'),
 (100,3,17,'client_id','BS-M017-T100-V003'),
 (100,4,17,'initiative_id','BS-M017-T100-V004'),
 (100,5,17,'link_id','BS-M017-T100-V005'),
 (100,6,17,'target_record_id','BS-M017-T100-V006'),
 (100,7,17,'target_revision','BS-M017-T100-V007'),
 (100,8,17,'relation_state','BS-M017-T100-V008'),
 (100,9,17,'relation_code','BS-M017-T100-V009'),
 (100,10,17,'valid_from','BS-M017-T100-V010'),
 (100,11,17,'valid_until','BS-M017-T100-V011'),
 (100,12,17,'recorded_by','BS-M017-T100-V012'),
 (100,13,17,'recorded_at','BS-M017-T100-V013'),
 (100,14,17,'revision','BS-M017-T100-V014'),
 (100,15,17,'predecessor_revision','BS-M017-T100-V015'),
 (101,1,17,'organization_id','BS-M017-T101-V001'),
 (101,2,17,'case_id','BS-M017-T101-V002'),
 (101,3,17,'client_id','BS-M017-T101-V003'),
 (101,4,17,'initiative_id','BS-M017-T101-V004'),
 (101,5,17,'link_id','BS-M017-T101-V005'),
 (101,6,17,'target_record_id','BS-M017-T101-V006'),
 (101,7,17,'target_revision','BS-M017-T101-V007'),
 (101,8,17,'relation_state','BS-M017-T101-V008'),
 (101,9,17,'relation_code','BS-M017-T101-V009'),
 (101,10,17,'valid_from','BS-M017-T101-V010'),
 (101,11,17,'valid_until','BS-M017-T101-V011'),
 (101,12,17,'recorded_by','BS-M017-T101-V012'),
 (101,13,17,'recorded_at','BS-M017-T101-V013'),
 (101,14,17,'revision','BS-M017-T101-V014'),
 (101,15,17,'predecessor_revision','BS-M017-T101-V015'),
 (102,1,17,'organization_id','BS-M017-T102-V001'),
 (102,2,17,'case_id','BS-M017-T102-V002'),
 (102,3,17,'client_id','BS-M017-T102-V003'),
 (102,4,17,'initiative_id','BS-M017-T102-V004'),
 (102,5,17,'link_id','BS-M017-T102-V005'),
 (102,6,17,'target_record_id','BS-M017-T102-V006'),
 (102,7,17,'target_revision','BS-M017-T102-V007'),
 (102,8,17,'relation_state','BS-M017-T102-V008'),
 (102,9,17,'relation_code','BS-M017-T102-V009'),
 (102,10,17,'valid_from','BS-M017-T102-V010'),
 (102,11,17,'valid_until','BS-M017-T102-V011'),
 (102,12,17,'recorded_by','BS-M017-T102-V012'),
 (102,13,17,'recorded_at','BS-M017-T102-V013'),
 (102,14,17,'revision','BS-M017-T102-V014'),
 (102,15,17,'predecessor_revision','BS-M017-T102-V015'),
 (103,1,17,'organization_id','BS-M017-T103-V001'),
 (103,2,17,'case_id','BS-M017-T103-V002'),
 (103,3,17,'client_id','BS-M017-T103-V003'),
 (103,4,17,'initiative_id','BS-M017-T103-V004'),
 (103,5,17,'link_id','BS-M017-T103-V005'),
 (103,6,17,'target_record_id','BS-M017-T103-V006'),
 (103,7,17,'target_revision','BS-M017-T103-V007'),
 (103,8,17,'relation_state','BS-M017-T103-V008'),
 (103,9,17,'relation_code','BS-M017-T103-V009'),
 (103,10,17,'valid_from','BS-M017-T103-V010'),
 (103,11,17,'valid_until','BS-M017-T103-V011'),
 (103,12,17,'recorded_by','BS-M017-T103-V012'),
 (103,13,17,'recorded_at','BS-M017-T103-V013'),
 (103,14,17,'revision','BS-M017-T103-V014'),
 (103,15,17,'predecessor_revision','BS-M017-T103-V015'),
 (104,1,17,'organization_id','BS-M017-T104-V001'),
 (104,2,17,'case_id','BS-M017-T104-V002'),
 (104,3,17,'client_id','BS-M017-T104-V003'),
 (104,4,17,'initiative_id','BS-M017-T104-V004'),
 (104,5,17,'link_id','BS-M017-T104-V005'),
 (104,6,17,'depends_on_id','BS-M017-T104-V006'),
 (104,7,17,'dependency_code','BS-M017-T104-V007'),
 (104,8,17,'relation_state','BS-M017-T104-V008'),
 (104,9,17,'valid_from','BS-M017-T104-V009'),
 (104,10,17,'valid_until','BS-M017-T104-V010'),
 (104,11,17,'recorded_by','BS-M017-T104-V011'),
 (104,12,17,'recorded_at','BS-M017-T104-V012'),
 (104,13,17,'revision','BS-M017-T104-V013'),
 (104,14,17,'predecessor_revision','BS-M017-T104-V014'),
 (105,1,18,'organization_id','BS-M018-T105-V001'),
 (105,2,18,'intake_id','BS-M018-T105-V002'),
 (105,3,18,'channel_code','BS-M018-T105-V003'),
 (105,4,18,'source_system','BS-M018-T105-V004'),
 (105,5,18,'external_ref','BS-M018-T105-V005'),
 (105,6,18,'received_at','BS-M018-T105-V006'),
 (105,7,18,'payload_hash','BS-M018-T105-V007'),
 (105,8,18,'protected_storage_ref','BS-M018-T105-V008'),
 (105,9,18,'recorded_by','BS-M018-T105-V009'),
 (105,10,18,'recorded_at','BS-M018-T105-V010'),
 (106,1,18,'organization_id','BS-M018-T106-V001'),
 (106,2,18,'intake_id','BS-M018-T106-V002'),
 (106,3,18,'intake_state','BS-M018-T106-V003'),
 (106,4,18,'case_id','BS-M018-T106-V004'),
 (106,5,18,'document_id','BS-M018-T106-V005'),
 (106,6,18,'reason','BS-M018-T106-V006'),
 (106,7,18,'recorded_by','BS-M018-T106-V007'),
 (106,8,18,'recorded_at','BS-M018-T106-V008'),
 (106,9,18,'revision','BS-M018-T106-V009'),
 (106,10,18,'predecessor_revision','BS-M018-T106-V010'),
 (107,1,18,'organization_id','BS-M018-T107-V001'),
 (107,2,18,'case_id','BS-M018-T107-V002'),
 (107,3,18,'client_id','BS-M018-T107-V003'),
 (107,4,18,'record_id','BS-M018-T107-V004'),
 (107,5,18,'work_item_revision','BS-M018-T107-V005'),
 (107,6,18,'priority_code','BS-M018-T107-V006'),
 (107,7,18,'priority_reason','BS-M018-T107-V007'),
 (107,8,18,'blocked_flag','BS-M018-T107-V008'),
 (107,9,18,'parent_record_id','BS-M018-T107-V009'),
 (107,10,18,'parent_revision','BS-M018-T107-V010'),
 (107,11,18,'valid_from','BS-M018-T107-V011'),
 (107,12,18,'valid_until','BS-M018-T107-V012'),
 (107,13,18,'source_document_id','BS-M018-T107-V013'),
 (107,14,18,'recorded_by','BS-M018-T107-V014'),
 (107,15,18,'recorded_at','BS-M018-T107-V015'),
 (107,16,18,'revision','BS-M018-T107-V016'),
 (107,17,18,'predecessor_revision','BS-M018-T107-V017'),
 (108,1,18,'organization_id','BS-M018-T108-V001'),
 (108,2,18,'case_id','BS-M018-T108-V002'),
 (108,3,18,'client_id','BS-M018-T108-V003'),
 (108,4,18,'requirement_id','BS-M018-T108-V004'),
 (108,5,18,'work_record_id','BS-M018-T108-V005'),
 (108,6,18,'work_revision','BS-M018-T108-V006'),
 (108,7,18,'label','BS-M018-T108-V007'),
 (108,8,18,'evidence_status','BS-M018-T108-V008'),
 (108,9,18,'due_at','BS-M018-T108-V009'),
 (108,10,18,'reason','BS-M018-T108-V010'),
 (108,11,18,'valid_from','BS-M018-T108-V011'),
 (108,12,18,'valid_until','BS-M018-T108-V012'),
 (108,13,18,'source_document_id','BS-M018-T108-V013'),
 (108,14,18,'recorded_by','BS-M018-T108-V014'),
 (108,15,18,'recorded_at','BS-M018-T108-V015'),
 (108,16,18,'revision','BS-M018-T108-V016'),
 (108,17,18,'predecessor_revision','BS-M018-T108-V017'),
 (109,1,18,'organization_id','BS-M018-T109-V001'),
 (109,2,18,'case_id','BS-M018-T109-V002'),
 (109,3,18,'client_id','BS-M018-T109-V003'),
 (109,4,18,'link_id','BS-M018-T109-V004'),
 (109,5,18,'requirement_id','BS-M018-T109-V005'),
 (109,6,18,'requirement_revision','BS-M018-T109-V006'),
 (109,7,18,'document_id','BS-M018-T109-V007'),
 (109,8,18,'link_status','BS-M018-T109-V008'),
 (109,9,18,'valid_from','BS-M018-T109-V009'),
 (109,10,18,'valid_until','BS-M018-T109-V010'),
 (109,11,18,'recorded_by','BS-M018-T109-V011'),
 (109,12,18,'recorded_at','BS-M018-T109-V012'),
 (109,13,18,'revision','BS-M018-T109-V013'),
 (109,14,18,'predecessor_revision','BS-M018-T109-V014'),
 (110,1,18,'organization_id','BS-M018-T110-V001'),
 (110,2,18,'workflow_id','BS-M018-T110-V002'),
 (110,3,18,'trigger_code','BS-M018-T110-V003'),
 (110,4,18,'label_de','BS-M018-T110-V004'),
 (110,5,18,'label_en','BS-M018-T110-V005'),
 (110,6,18,'interval_days','BS-M018-T110-V006'),
 (110,7,18,'rule_json','BS-M018-T110-V007'),
 (110,8,18,'review_state','BS-M018-T110-V008'),
 (110,9,18,'valid_from','BS-M018-T110-V009'),
 (110,10,18,'valid_until','BS-M018-T110-V010'),
 (110,11,18,'recorded_by','BS-M018-T110-V011'),
 (110,12,18,'recorded_at','BS-M018-T110-V012'),
 (110,13,18,'revision','BS-M018-T110-V013'),
 (110,14,18,'predecessor_revision','BS-M018-T110-V014'),
 (111,1,18,'organization_id','BS-M018-T111-V001'),
 (111,2,18,'case_id','BS-M018-T111-V002'),
 (111,3,18,'client_id','BS-M018-T111-V003'),
 (111,4,18,'event_id','BS-M018-T111-V004'),
 (111,5,18,'event_code','BS-M018-T111-V005'),
 (111,6,18,'idempotency_key','BS-M018-T111-V006'),
 (111,7,18,'occurred_at','BS-M018-T111-V007'),
 (111,8,18,'source_document_id','BS-M018-T111-V008'),
 (111,9,18,'recorded_by','BS-M018-T111-V009'),
 (111,10,18,'recorded_at','BS-M018-T111-V010'),
 (112,1,18,'organization_id','BS-M018-T112-V001'),
 (112,2,18,'case_id','BS-M018-T112-V002'),
 (112,3,18,'client_id','BS-M018-T112-V003'),
 (112,4,18,'suggestion_id','BS-M018-T112-V004'),
 (112,5,18,'event_id','BS-M018-T112-V005'),
 (112,6,18,'workflow_id','BS-M018-T112-V006'),
 (112,7,18,'workflow_revision','BS-M018-T112-V007'),
 (112,8,18,'step_key','BS-M018-T112-V008'),
 (112,9,18,'suggested_title','BS-M018-T112-V009'),
 (112,10,18,'suggested_due_at','BS-M018-T112-V010'),
 (112,11,18,'recorded_by','BS-M018-T112-V011'),
 (112,12,18,'recorded_at','BS-M018-T112-V012'),
 (113,1,18,'organization_id','BS-M018-T113-V001'),
 (113,2,18,'case_id','BS-M018-T113-V002'),
 (113,3,18,'client_id','BS-M018-T113-V003'),
 (113,4,18,'suggestion_id','BS-M018-T113-V004'),
 (113,5,18,'decision','BS-M018-T113-V005'),
 (113,6,18,'work_record_id','BS-M018-T113-V006'),
 (113,7,18,'work_revision','BS-M018-T113-V007'),
 (113,8,18,'reason','BS-M018-T113-V008'),
 (113,9,18,'valid_from','BS-M018-T113-V009'),
 (113,10,18,'valid_until','BS-M018-T113-V010'),
 (113,11,18,'source_document_id','BS-M018-T113-V011'),
 (113,12,18,'recorded_by','BS-M018-T113-V012'),
 (113,13,18,'recorded_at','BS-M018-T113-V013'),
 (113,14,18,'revision','BS-M018-T113-V014'),
 (113,15,18,'predecessor_revision','BS-M018-T113-V015'),
 (114,1,18,'organization_id','BS-M018-T114-V001'),
 (114,2,18,'case_id','BS-M018-T114-V002'),
 (114,3,18,'client_id','BS-M018-T114-V003'),
 (114,4,18,'record_id','BS-M018-T114-V004'),
 (114,5,18,'correspondence_revision','BS-M018-T114-V005'),
 (114,6,18,'channel_code','BS-M018-T114-V006'),
 (114,7,18,'thread_ref','BS-M018-T114-V007'),
 (114,8,18,'reply_to_record_id','BS-M018-T114-V008'),
 (114,9,18,'reply_to_revision','BS-M018-T114-V009'),
 (114,10,18,'valid_from','BS-M018-T114-V010'),
 (114,11,18,'valid_until','BS-M018-T114-V011'),
 (114,12,18,'recorded_by','BS-M018-T114-V012'),
 (114,13,18,'recorded_at','BS-M018-T114-V013'),
 (114,14,18,'revision','BS-M018-T114-V014'),
 (114,15,18,'predecessor_revision','BS-M018-T114-V015'),
 (115,1,18,'organization_id','BS-M018-T115-V001'),
 (115,2,18,'case_id','BS-M018-T115-V002'),
 (115,3,18,'client_id','BS-M018-T115-V003'),
 (115,4,18,'dispatch_id','BS-M018-T115-V004'),
 (115,5,18,'correspondence_id','BS-M018-T115-V005'),
 (115,6,18,'correspondence_revision','BS-M018-T115-V006'),
 (115,7,18,'channel_code','BS-M018-T115-V007'),
 (115,8,18,'dispatch_state','BS-M018-T115-V008'),
 (115,9,18,'transmission_ref','BS-M018-T115-V009'),
 (115,10,18,'event_at','BS-M018-T115-V010'),
 (115,11,18,'valid_from','BS-M018-T115-V011'),
 (115,12,18,'valid_until','BS-M018-T115-V012'),
 (115,13,18,'source_document_id','BS-M018-T115-V013'),
 (115,14,18,'recorded_by','BS-M018-T115-V014'),
 (115,15,18,'recorded_at','BS-M018-T115-V015'),
 (115,16,18,'revision','BS-M018-T115-V016'),
 (115,17,18,'predecessor_revision','BS-M018-T115-V017'),
 (116,1,19,'organization_id','BS-M019-T116-V001'),
 (116,2,19,'case_id','BS-M019-T116-V002'),
 (116,3,19,'client_id','BS-M019-T116-V003'),
 (116,4,19,'record_id','BS-M019-T116-V004'),
 (116,5,19,'network_record_id','BS-M019-T116-V005'),
 (116,6,19,'network_revision','BS-M019-T116-V006'),
 (116,7,19,'priority_no','BS-M019-T116-V007'),
 (116,8,19,'contact_note','BS-M019-T116-V008'),
 (116,9,19,'valid_from','BS-M019-T116-V009'),
 (116,10,19,'valid_until','BS-M019-T116-V010'),
 (116,11,19,'source_document_id','BS-M019-T116-V011'),
 (116,12,19,'recorded_by','BS-M019-T116-V012'),
 (116,13,19,'recorded_at','BS-M019-T116-V013'),
 (116,14,19,'revision','BS-M019-T116-V014'),
 (116,15,19,'predecessor_revision','BS-M019-T116-V015'),
 (117,1,19,'organization_id','BS-M019-T117-V001'),
 (117,2,19,'case_id','BS-M019-T117-V002'),
 (117,3,19,'client_id','BS-M019-T117-V003'),
 (117,4,19,'record_id','BS-M019-T117-V004'),
 (117,5,19,'order_id','BS-M019-T117-V005'),
 (117,6,19,'order_revision','BS-M019-T117-V006'),
 (117,7,19,'substitute_membership_id','BS-M019-T117-V007'),
 (117,8,19,'substitution_status','BS-M019-T117-V008'),
 (117,9,19,'reason','BS-M019-T117-V009'),
 (117,10,19,'valid_from','BS-M019-T117-V010'),
 (117,11,19,'valid_until','BS-M019-T117-V011'),
 (117,12,19,'source_document_id','BS-M019-T117-V012'),
 (117,13,19,'recorded_by','BS-M019-T117-V013'),
 (117,14,19,'recorded_at','BS-M019-T117-V014'),
 (117,15,19,'revision','BS-M019-T117-V015'),
 (117,16,19,'predecessor_revision','BS-M019-T117-V016'),
 (118,1,19,'organization_id','BS-M019-T118-V001'),
 (118,2,19,'case_id','BS-M019-T118-V002'),
 (118,3,19,'client_id','BS-M019-T118-V003'),
 (118,4,19,'period_id','BS-M019-T118-V004'),
 (118,5,19,'report_kind','BS-M019-T118-V005'),
 (118,6,19,'period_from','BS-M019-T118-V006'),
 (118,7,19,'period_until','BS-M019-T118-V007'),
 (118,8,19,'due_at','BS-M019-T118-V008'),
 (118,9,19,'period_status','BS-M019-T118-V009'),
 (118,10,19,'valid_from','BS-M019-T118-V010'),
 (118,11,19,'valid_until','BS-M019-T118-V011'),
 (118,12,19,'source_document_id','BS-M019-T118-V012'),
 (118,13,19,'recorded_by','BS-M019-T118-V013'),
 (118,14,19,'recorded_at','BS-M019-T118-V014'),
 (118,15,19,'revision','BS-M019-T118-V015'),
 (118,16,19,'predecessor_revision','BS-M019-T118-V016'),
 (119,1,19,'organization_id','BS-M019-T119-V001'),
 (119,2,19,'case_id','BS-M019-T119-V002'),
 (119,3,19,'client_id','BS-M019-T119-V003'),
 (119,4,19,'record_id','BS-M019-T119-V004'),
 (119,5,19,'medication_label','BS-M019-T119-V005'),
 (119,6,19,'dose_description','BS-M019-T119-V006'),
 (119,7,19,'schedule_description','BS-M019-T119-V007'),
 (119,8,19,'evidence_kind','BS-M019-T119-V008'),
 (119,9,19,'prescriber_record_id','BS-M019-T119-V009'),
 (119,10,19,'prescriber_revision','BS-M019-T119-V010'),
 (119,11,19,'medication_status','BS-M019-T119-V011'),
 (119,12,19,'valid_from','BS-M019-T119-V012'),
 (119,13,19,'valid_until','BS-M019-T119-V013'),
 (119,14,19,'source_document_id','BS-M019-T119-V014'),
 (119,15,19,'recorded_by','BS-M019-T119-V015'),
 (119,16,19,'recorded_at','BS-M019-T119-V016'),
 (119,17,19,'revision','BS-M019-T119-V017'),
 (119,18,19,'predecessor_revision','BS-M019-T119-V018'),
 (120,1,19,'organization_id','BS-M019-T120-V001'),
 (120,2,19,'case_id','BS-M019-T120-V002'),
 (120,3,19,'client_id','BS-M019-T120-V003'),
 (120,4,19,'record_id','BS-M019-T120-V004'),
 (120,5,19,'aid_label','BS-M019-T120-V005'),
 (120,6,19,'aid_status','BS-M019-T120-V006'),
 (120,7,19,'review_due','BS-M019-T120-V007'),
 (120,8,19,'valid_from','BS-M019-T120-V008'),
 (120,9,19,'valid_until','BS-M019-T120-V009'),
 (120,10,19,'source_document_id','BS-M019-T120-V010'),
 (120,11,19,'recorded_by','BS-M019-T120-V011'),
 (120,12,19,'recorded_at','BS-M019-T120-V012'),
 (120,13,19,'revision','BS-M019-T120-V013'),
 (120,14,19,'predecessor_revision','BS-M019-T120-V014'),
 (121,1,19,'organization_id','BS-M019-T121-V001'),
 (121,2,19,'case_id','BS-M019-T121-V002'),
 (121,3,19,'client_id','BS-M019-T121-V003'),
 (121,4,19,'policy_id','BS-M019-T121-V004'),
 (121,5,19,'interval_days','BS-M019-T121-V005'),
 (121,6,19,'enabled_flag','BS-M019-T121-V006'),
 (121,7,19,'valid_from','BS-M019-T121-V007'),
 (121,8,19,'valid_until','BS-M019-T121-V008'),
 (121,9,19,'source_document_id','BS-M019-T121-V009'),
 (121,10,19,'recorded_by','BS-M019-T121-V010'),
 (121,11,19,'recorded_at','BS-M019-T121-V011'),
 (121,12,19,'revision','BS-M019-T121-V012'),
 (121,13,19,'predecessor_revision','BS-M019-T121-V013'),
 (122,1,19,'organization_id','BS-M019-T122-V001'),
 (122,2,19,'case_id','BS-M019-T122-V002'),
 (122,3,19,'client_id','BS-M019-T122-V003'),
 (122,4,19,'visit_id','BS-M019-T122-V004'),
 (122,5,19,'visit_status','BS-M019-T122-V005'),
 (122,6,19,'starts_at','BS-M019-T122-V006'),
 (122,7,19,'ends_at','BS-M019-T122-V007'),
 (122,8,19,'work_record_id','BS-M019-T122-V008'),
 (122,9,19,'work_revision','BS-M019-T122-V009'),
 (122,10,19,'valid_from','BS-M019-T122-V010'),
 (122,11,19,'valid_until','BS-M019-T122-V011'),
 (122,12,19,'source_document_id','BS-M019-T122-V012'),
 (122,13,19,'recorded_by','BS-M019-T122-V013'),
 (122,14,19,'recorded_at','BS-M019-T122-V014'),
 (122,15,19,'revision','BS-M019-T122-V015'),
 (122,16,19,'predecessor_revision','BS-M019-T122-V016'),
 (123,1,20,'organization_id','BS-M020-T123-V001'),
 (123,2,20,'case_id','BS-M020-T123-V002'),
 (123,3,20,'client_id','BS-M020-T123-V003'),
 (123,4,20,'record_id','BS-M020-T123-V004'),
 (123,5,20,'account_id','BS-M020-T123-V005'),
 (123,6,20,'management_mode','BS-M020-T123-V006'),
 (123,7,20,'reason','BS-M020-T123-V007'),
 (123,8,20,'valid_from','BS-M020-T123-V008'),
 (123,9,20,'valid_until','BS-M020-T123-V009'),
 (123,10,20,'source_document_id','BS-M020-T123-V010'),
 (123,11,20,'recorded_by','BS-M020-T123-V011'),
 (123,12,20,'recorded_at','BS-M020-T123-V012'),
 (123,13,20,'revision','BS-M020-T123-V013'),
 (123,14,20,'predecessor_revision','BS-M020-T123-V014'),
 (124,1,20,'organization_id','BS-M020-T124-V001'),
 (124,2,20,'case_id','BS-M020-T124-V002'),
 (124,3,20,'client_id','BS-M020-T124-V003'),
 (124,4,20,'period_id','BS-M020-T124-V004'),
 (124,5,20,'account_id','BS-M020-T124-V005'),
 (124,6,20,'currency','BS-M020-T124-V006'),
 (124,7,20,'period_from','BS-M020-T124-V007'),
 (124,8,20,'period_until','BS-M020-T124-V008'),
 (124,9,20,'opening_balance_minor','BS-M020-T124-V009'),
 (124,10,20,'closing_balance_minor','BS-M020-T124-V010'),
 (124,11,20,'accounting_mode','BS-M020-T124-V011'),
 (124,12,20,'period_status','BS-M020-T124-V012'),
 (124,13,20,'valid_from','BS-M020-T124-V013'),
 (124,14,20,'valid_until','BS-M020-T124-V014'),
 (124,15,20,'source_document_id','BS-M020-T124-V015'),
 (124,16,20,'recorded_by','BS-M020-T124-V016'),
 (124,17,20,'recorded_at','BS-M020-T124-V017'),
 (124,18,20,'revision','BS-M020-T124-V018'),
 (124,19,20,'predecessor_revision','BS-M020-T124-V019'),
 (125,1,20,'organization_id','BS-M020-T125-V001'),
 (125,2,20,'case_id','BS-M020-T125-V002'),
 (125,3,20,'client_id','BS-M020-T125-V003'),
 (125,4,20,'reconciliation_id','BS-M020-T125-V004'),
 (125,5,20,'period_id','BS-M020-T125-V005'),
 (125,6,20,'period_revision','BS-M020-T125-V006'),
 (125,7,20,'account_id','BS-M020-T125-V007'),
 (125,8,20,'entry_id','BS-M020-T125-V008'),
 (125,9,20,'reconciliation_status','BS-M020-T125-V009'),
 (125,10,20,'reason','BS-M020-T125-V010'),
 (125,11,20,'valid_from','BS-M020-T125-V011'),
 (125,12,20,'valid_until','BS-M020-T125-V012'),
 (125,13,20,'source_document_id','BS-M020-T125-V013'),
 (125,14,20,'recorded_by','BS-M020-T125-V014'),
 (125,15,20,'recorded_at','BS-M020-T125-V015'),
 (125,16,20,'revision','BS-M020-T125-V016'),
 (125,17,20,'predecessor_revision','BS-M020-T125-V017'),
 (126,1,20,'organization_id','BS-M020-T126-V001'),
 (126,2,20,'case_id','BS-M020-T126-V002'),
 (126,3,20,'client_id','BS-M020-T126-V003'),
 (126,4,20,'link_id','BS-M020-T126-V004'),
 (126,5,20,'account_id','BS-M020-T126-V005'),
 (126,6,20,'entry_id','BS-M020-T126-V006'),
 (126,7,20,'document_id','BS-M020-T126-V007'),
 (126,8,20,'link_status','BS-M020-T126-V008'),
 (126,9,20,'valid_from','BS-M020-T126-V009'),
 (126,10,20,'valid_until','BS-M020-T126-V010'),
 (126,11,20,'recorded_by','BS-M020-T126-V011'),
 (126,12,20,'recorded_at','BS-M020-T126-V012'),
 (126,13,20,'revision','BS-M020-T126-V013'),
 (126,14,20,'predecessor_revision','BS-M020-T126-V014'),
 (127,1,20,'organization_id','BS-M020-T127-V001'),
 (127,2,20,'case_id','BS-M020-T127-V002'),
 (127,3,20,'client_id','BS-M020-T127-V003'),
 (127,4,20,'record_id','BS-M020-T127-V004'),
 (127,5,20,'account_id','BS-M020-T127-V005'),
 (127,6,20,'entry_id','BS-M020-T127-V006'),
 (127,7,20,'evidence_status','BS-M020-T127-V007'),
 (127,8,20,'reason','BS-M020-T127-V008'),
 (127,9,20,'valid_from','BS-M020-T127-V009'),
 (127,10,20,'valid_until','BS-M020-T127-V010'),
 (127,11,20,'source_document_id','BS-M020-T127-V011'),
 (127,12,20,'recorded_by','BS-M020-T127-V012'),
 (127,13,20,'recorded_at','BS-M020-T127-V013'),
 (127,14,20,'revision','BS-M020-T127-V014'),
 (127,15,20,'predecessor_revision','BS-M020-T127-V015'),
 (128,1,20,'organization_id','BS-M020-T128-V001'),
 (128,2,20,'case_id','BS-M020-T128-V002'),
 (128,3,20,'client_id','BS-M020-T128-V003'),
 (128,4,20,'record_id','BS-M020-T128-V004'),
 (128,5,20,'position_revision','BS-M020-T128-V005'),
 (128,6,20,'location_description','BS-M020-T128-V006'),
 (128,7,20,'inventory_tag','BS-M020-T128-V007'),
 (128,8,20,'acquired_on','BS-M020-T128-V008'),
 (128,9,20,'condition_label','BS-M020-T128-V009'),
 (128,10,20,'inventory_state','BS-M020-T128-V010'),
 (128,11,20,'valid_from','BS-M020-T128-V011'),
 (128,12,20,'valid_until','BS-M020-T128-V012'),
 (128,13,20,'source_document_id','BS-M020-T128-V013'),
 (128,14,20,'recorded_by','BS-M020-T128-V014'),
 (128,15,20,'recorded_at','BS-M020-T128-V015'),
 (128,16,20,'revision','BS-M020-T128-V016'),
 (128,17,20,'predecessor_revision','BS-M020-T128-V017'),
 (129,1,21,'organization_id','BS-M021-T129-V001'),
 (129,2,21,'account_id','BS-M021-T129-V002'),
 (129,3,21,'currency','BS-M021-T129-V003'),
 (129,4,21,'account_label','BS-M021-T129-V004'),
 (129,5,21,'masked_account_ref','BS-M021-T129-V005'),
 (129,6,21,'recorded_by','BS-M021-T129-V006'),
 (129,7,21,'recorded_at','BS-M021-T129-V007'),
 (130,1,21,'organization_id','BS-M021-T130-V001'),
 (130,2,21,'account_id','BS-M021-T130-V002'),
 (130,3,21,'entry_id','BS-M021-T130-V003'),
 (130,4,21,'currency','BS-M021-T130-V004'),
 (130,5,21,'booked_on','BS-M021-T130-V005'),
 (130,6,21,'amount_minor','BS-M021-T130-V006'),
 (130,7,21,'external_ref','BS-M021-T130-V007'),
 (130,8,21,'description','BS-M021-T130-V008'),
 (130,9,21,'recorded_by','BS-M021-T130-V009'),
 (130,10,21,'recorded_at','BS-M021-T130-V010'),
 (131,1,21,'organization_id','BS-M021-T131-V001'),
 (131,2,21,'claim_id','BS-M021-T131-V002'),
 (131,3,21,'case_id','BS-M021-T131-V003'),
 (131,4,21,'client_id','BS-M021-T131-V004'),
 (131,5,21,'currency','BS-M021-T131-V005'),
 (131,6,21,'period_from','BS-M021-T131-V006'),
 (131,7,21,'period_until','BS-M021-T131-V007'),
 (131,8,21,'recorded_by','BS-M021-T131-V008'),
 (131,9,21,'recorded_at','BS-M021-T131-V009'),
 (132,1,21,'organization_id','BS-M021-T132-V001'),
 (132,2,21,'claim_id','BS-M021-T132-V002'),
 (132,3,21,'case_id','BS-M021-T132-V003'),
 (132,4,21,'client_id','BS-M021-T132-V004'),
 (132,5,21,'claim_status','BS-M021-T132-V005'),
 (132,6,21,'claimed_minor','BS-M021-T132-V006'),
 (132,7,21,'assessed_minor','BS-M021-T132-V007'),
 (132,8,21,'source_document_id','BS-M021-T132-V008'),
 (132,9,21,'reference_number','BS-M021-T132-V009'),
 (132,10,21,'valid_from','BS-M021-T132-V010'),
 (132,11,21,'valid_until','BS-M021-T132-V011'),
 (132,12,21,'recorded_by','BS-M021-T132-V012'),
 (132,13,21,'recorded_at','BS-M021-T132-V013'),
 (132,14,21,'revision','BS-M021-T132-V014'),
 (132,15,21,'predecessor_revision','BS-M021-T132-V015'),
 (133,1,21,'organization_id','BS-M021-T133-V001'),
 (133,2,21,'allocation_id','BS-M021-T133-V002'),
 (133,3,21,'claim_id','BS-M021-T133-V003'),
 (133,4,21,'account_id','BS-M021-T133-V004'),
 (133,5,21,'entry_id','BS-M021-T133-V005'),
 (133,6,21,'currency','BS-M021-T133-V006'),
 (133,7,21,'amount_minor','BS-M021-T133-V007'),
 (133,8,21,'reverses_allocation_id','BS-M021-T133-V008'),
 (133,9,21,'recorded_by','BS-M021-T133-V009'),
 (133,10,21,'recorded_at','BS-M021-T133-V010'),
 (134,1,22,'organization_id','BS-M022-T134-V001'),
 (134,2,22,'case_id','BS-M022-T134-V002'),
 (134,3,22,'client_id','BS-M022-T134-V003'),
 (134,4,22,'client_membership_id','BS-M022-T134-V004'),
 (134,5,22,'binding_state','BS-M022-T134-V005'),
 (134,6,22,'reason','BS-M022-T134-V006'),
 (134,7,22,'recorded_by','BS-M022-T134-V007'),
 (134,8,22,'recorded_at','BS-M022-T134-V008'),
 (134,9,22,'revision','BS-M022-T134-V009'),
 (134,10,22,'predecessor_revision','BS-M022-T134-V010'),
 (135,1,22,'organization_id','BS-M022-T135-V001'),
 (135,2,22,'case_id','BS-M022-T135-V002'),
 (135,3,22,'client_id','BS-M022-T135-V003'),
 (135,4,22,'draft_id','BS-M022-T135-V004'),
 (135,5,22,'owner_membership_id','BS-M022-T135-V005'),
 (135,6,22,'draft_kind','BS-M022-T135-V006'),
 (135,7,22,'recorded_by','BS-M022-T135-V007'),
 (135,8,22,'recorded_at','BS-M022-T135-V008'),
 (136,1,22,'organization_id','BS-M022-T136-V001'),
 (136,2,22,'case_id','BS-M022-T136-V002'),
 (136,3,22,'client_id','BS-M022-T136-V003'),
 (136,4,22,'draft_id','BS-M022-T136-V004'),
 (136,5,22,'protected_storage_ref','BS-M022-T136-V005'),
 (136,6,22,'content_hash','BS-M022-T136-V006'),
 (136,7,22,'draft_state','BS-M022-T136-V007'),
 (136,8,22,'recorded_by','BS-M022-T136-V008'),
 (136,9,22,'recorded_at','BS-M022-T136-V009'),
 (136,10,22,'revision','BS-M022-T136-V010'),
 (136,11,22,'predecessor_revision','BS-M022-T136-V011'),
 (137,1,22,'organization_id','BS-M022-T137-V001'),
 (137,2,22,'case_id','BS-M022-T137-V002'),
 (137,3,22,'client_id','BS-M022-T137-V003'),
 (137,4,22,'share_id','BS-M022-T137-V004'),
 (137,5,22,'draft_id','BS-M022-T137-V005'),
 (137,6,22,'draft_revision','BS-M022-T137-V006'),
 (137,7,22,'recipient_membership_id','BS-M022-T137-V007'),
 (137,8,22,'share_state','BS-M022-T137-V008'),
 (137,9,22,'purpose','BS-M022-T137-V009'),
 (137,10,22,'expires_at','BS-M022-T137-V010'),
 (137,11,22,'recorded_by','BS-M022-T137-V011'),
 (137,12,22,'recorded_at','BS-M022-T137-V012'),
 (137,13,22,'revision','BS-M022-T137-V013'),
 (137,14,22,'predecessor_revision','BS-M022-T137-V014'),
 (138,1,22,'organization_id','BS-M022-T138-V001'),
 (138,2,22,'case_id','BS-M022-T138-V002'),
 (138,3,22,'client_id','BS-M022-T138-V003'),
 (138,4,22,'goal_id','BS-M022-T138-V004'),
 (138,5,22,'goal_label','BS-M022-T138-V005'),
 (138,6,22,'client_wish','BS-M022-T138-V006'),
 (138,7,22,'support_plan','BS-M022-T138-V007'),
 (138,8,22,'goal_state','BS-M022-T138-V008'),
 (138,9,22,'review_due','BS-M022-T138-V009'),
 (138,10,22,'valid_from','BS-M022-T138-V010'),
 (138,11,22,'valid_until','BS-M022-T138-V011'),
 (138,12,22,'source_document_id','BS-M022-T138-V012'),
 (138,13,22,'recorded_by','BS-M022-T138-V013'),
 (138,14,22,'recorded_at','BS-M022-T138-V014'),
 (138,15,22,'revision','BS-M022-T138-V015'),
 (138,16,22,'predecessor_revision','BS-M022-T138-V016'),
 (139,1,22,'organization_id','BS-M022-T139-V001'),
 (139,2,22,'case_id','BS-M022-T139-V002'),
 (139,3,22,'client_id','BS-M022-T139-V003'),
 (139,4,22,'share_id','BS-M022-T139-V004'),
 (139,5,22,'module_code','BS-M022-T139-V005'),
 (139,6,22,'recipient_membership_id','BS-M022-T139-V006'),
 (139,7,22,'sharing_decision','BS-M022-T139-V007'),
 (139,8,22,'reason','BS-M022-T139-V008'),
 (139,9,22,'review_at','BS-M022-T139-V009'),
 (139,10,22,'valid_from','BS-M022-T139-V010'),
 (139,11,22,'valid_until','BS-M022-T139-V011'),
 (139,12,22,'recorded_by','BS-M022-T139-V012'),
 (139,13,22,'recorded_at','BS-M022-T139-V013'),
 (139,14,22,'revision','BS-M022-T139-V014'),
 (139,15,22,'predecessor_revision','BS-M022-T139-V015'),
 (140,1,22,'organization_id','BS-M022-T140-V001'),
 (140,2,22,'case_id','BS-M022-T140-V002'),
 (140,3,22,'client_id','BS-M022-T140-V003'),
 (140,4,22,'job_id','BS-M022-T140-V004'),
 (140,5,22,'job_kind','BS-M022-T140-V005'),
 (140,6,22,'temporary_object_key','BS-M022-T140-V006'),
 (140,7,22,'expires_at','BS-M022-T140-V007'),
 (140,8,22,'recorded_by','BS-M022-T140-V008'),
 (140,9,22,'recorded_at','BS-M022-T140-V009'),
 (141,1,22,'organization_id','BS-M022-T141-V001'),
 (141,2,22,'case_id','BS-M022-T141-V002'),
 (141,3,22,'client_id','BS-M022-T141-V003'),
 (141,4,22,'note_id','BS-M022-T141-V004'),
 (141,5,22,'note_kind','BS-M022-T141-V005'),
 (141,6,22,'note_state','BS-M022-T141-V006'),
 (141,7,22,'note_text','BS-M022-T141-V007'),
 (141,8,22,'reviewed_at','BS-M022-T141-V008'),
 (141,9,22,'valid_from','BS-M022-T141-V009'),
 (141,10,22,'valid_until','BS-M022-T141-V010'),
 (141,11,22,'source_document_id','BS-M022-T141-V011'),
 (141,12,22,'recorded_by','BS-M022-T141-V012'),
 (141,13,22,'recorded_at','BS-M022-T141-V013'),
 (141,14,22,'revision','BS-M022-T141-V014'),
 (141,15,22,'predecessor_revision','BS-M022-T141-V015'),
 (142,1,22,'organization_id','BS-M022-T142-V001'),
 (142,2,22,'case_id','BS-M022-T142-V002'),
 (142,3,22,'client_id','BS-M022-T142-V003'),
 (142,4,22,'report_id','BS-M022-T142-V004'),
 (142,5,22,'period_id','BS-M022-T142-V005'),
 (142,6,22,'period_revision','BS-M022-T142-V006'),
 (142,7,22,'report_state','BS-M022-T142-V007'),
 (142,8,22,'report_text','BS-M022-T142-V008'),
 (142,9,22,'reviewed_at','BS-M022-T142-V009'),
 (142,10,22,'valid_from','BS-M022-T142-V010'),
 (142,11,22,'valid_until','BS-M022-T142-V011'),
 (142,12,22,'source_document_id','BS-M022-T142-V012'),
 (142,13,22,'recorded_by','BS-M022-T142-V013'),
 (142,14,22,'recorded_at','BS-M022-T142-V014'),
 (142,15,22,'revision','BS-M022-T142-V015'),
 (142,16,22,'predecessor_revision','BS-M022-T142-V016'),
 (143,1,22,'organization_id','BS-M022-T143-V001'),
 (143,2,22,'case_id','BS-M022-T143-V002'),
 (143,3,22,'client_id','BS-M022-T143-V003'),
 (143,4,22,'report_id','BS-M022-T143-V004'),
 (143,5,22,'note_id','BS-M022-T143-V005'),
 (143,6,22,'report_revision','BS-M022-T143-V006'),
 (143,7,22,'note_revision','BS-M022-T143-V007'),
 (143,8,22,'recorded_by','BS-M022-T143-V008'),
 (143,9,22,'recorded_at','BS-M022-T143-V009'),
 (144,1,22,'organization_id','BS-M022-T144-V001'),
 (144,2,22,'case_id','BS-M022-T144-V002'),
 (144,3,22,'client_id','BS-M022-T144-V003'),
 (144,4,22,'report_id','BS-M022-T144-V004'),
 (144,5,22,'document_id','BS-M022-T144-V005'),
 (144,6,22,'report_revision','BS-M022-T144-V006'),
 (144,7,22,'source_locator','BS-M022-T144-V007'),
 (144,8,22,'recorded_by','BS-M022-T144-V008'),
 (144,9,22,'recorded_at','BS-M022-T144-V009'),
 (145,1,23,'organization_id','BS-M023-T145-V001'),
 (145,2,23,'package_id','BS-M023-T145-V002'),
 (145,3,23,'schema_version','BS-M023-T145-V003'),
 (145,4,23,'package_code','BS-M023-T145-V004'),
 (145,5,23,'source_reference','BS-M023-T145-V005'),
 (145,6,23,'package_hash','BS-M023-T145-V006'),
 (145,7,23,'region_id','BS-M023-T145-V007'),
 (145,8,23,'protected_storage_ref','BS-M023-T145-V008'),
 (145,9,23,'valid_from','BS-M023-T145-V009'),
 (145,10,23,'valid_until','BS-M023-T145-V010'),
 (145,11,23,'recorded_by','BS-M023-T145-V011'),
 (145,12,23,'recorded_at','BS-M023-T145-V012'),
 (145,13,23,'revision','BS-M023-T145-V013'),
 (145,14,23,'predecessor_revision','BS-M023-T145-V014'),
 (146,1,23,'organization_id','BS-M023-T146-V001'),
 (146,2,23,'package_id','BS-M023-T146-V002'),
 (146,3,23,'package_revision','BS-M023-T146-V003'),
 (146,4,23,'review_state','BS-M023-T146-V004'),
 (146,5,23,'reason','BS-M023-T146-V005'),
 (146,6,23,'recorded_by','BS-M023-T146-V006'),
 (146,7,23,'recorded_at','BS-M023-T146-V007'),
 (146,8,23,'revision','BS-M023-T146-V008'),
 (146,9,23,'predecessor_revision','BS-M023-T146-V009'),
 (147,1,23,'organization_id','BS-M023-T147-V001'),
 (147,2,23,'package_id','BS-M023-T147-V002'),
 (147,3,23,'package_revision','BS-M023-T147-V003'),
 (147,4,23,'rule_key','BS-M023-T147-V004'),
 (147,5,23,'rule_kind','BS-M023-T147-V005'),
 (147,6,23,'form_code','BS-M023-T147-V006'),
 (147,7,23,'data_key','BS-M023-T147-V007'),
 (147,8,23,'type_id','BS-M023-T147-V008'),
 (147,9,23,'type_revision','BS-M023-T147-V009'),
 (147,10,23,'declarative_rule','BS-M023-T147-V010'),
 (147,11,23,'recorded_by','BS-M023-T147-V011'),
 (147,12,23,'recorded_at','BS-M023-T147-V012'),
 (148,1,23,'organization_id','BS-M023-T148-V001'),
 (148,2,23,'case_id','BS-M023-T148-V002'),
 (148,3,23,'client_id','BS-M023-T148-V003'),
 (148,4,23,'session_id','BS-M023-T148-V004'),
 (148,5,23,'entry_mode','BS-M023-T148-V005'),
 (148,6,23,'initiative_id','BS-M023-T148-V006'),
 (148,7,23,'application_id','BS-M023-T148-V007'),
 (148,8,23,'form_code','BS-M023-T148-V008'),
 (148,9,23,'session_state','BS-M023-T148-V009'),
 (148,10,23,'valid_from','BS-M023-T148-V010'),
 (148,11,23,'valid_until','BS-M023-T148-V011'),
 (148,12,23,'source_document_id','BS-M023-T148-V012'),
 (148,13,23,'recorded_by','BS-M023-T148-V013'),
 (148,14,23,'recorded_at','BS-M023-T148-V014'),
 (148,15,23,'revision','BS-M023-T148-V015'),
 (148,16,23,'predecessor_revision','BS-M023-T148-V016'),
 (149,1,23,'organization_id','BS-M023-T149-V001'),
 (149,2,23,'case_id','BS-M023-T149-V002'),
 (149,3,23,'client_id','BS-M023-T149-V003'),
 (149,4,23,'answer_id','BS-M023-T149-V004'),
 (149,5,23,'session_id','BS-M023-T149-V005'),
 (149,6,23,'session_revision','BS-M023-T149-V006'),
 (149,7,23,'package_id','BS-M023-T149-V007'),
 (149,8,23,'package_revision','BS-M023-T149-V008'),
 (149,9,23,'rule_key','BS-M023-T149-V009'),
 (149,10,23,'answer_state','BS-M023-T149-V010'),
 (149,11,23,'candidate_value','BS-M023-T149-V011'),
 (149,12,23,'valid_from','BS-M023-T149-V012'),
 (149,13,23,'valid_until','BS-M023-T149-V013'),
 (149,14,23,'source_document_id','BS-M023-T149-V014'),
 (149,15,23,'recorded_by','BS-M023-T149-V015'),
 (149,16,23,'recorded_at','BS-M023-T149-V016'),
 (149,17,23,'revision','BS-M023-T149-V017'),
 (149,18,23,'predecessor_revision','BS-M023-T149-V018'),
 (150,1,23,'organization_id','BS-M023-T150-V001'),
 (150,2,23,'connector_id','BS-M023-T150-V002'),
 (150,3,23,'connector_kind','BS-M023-T150-V003'),
 (150,4,23,'provider_code','BS-M023-T150-V004'),
 (150,5,23,'connector_state','BS-M023-T150-V005'),
 (150,6,23,'secret_reference','BS-M023-T150-V006'),
 (150,7,23,'configuration_json','BS-M023-T150-V007'),
 (150,8,23,'valid_from','BS-M023-T150-V008'),
 (150,9,23,'valid_until','BS-M023-T150-V009'),
 (150,10,23,'recorded_by','BS-M023-T150-V010'),
 (150,11,23,'recorded_at','BS-M023-T150-V011'),
 (150,12,23,'revision','BS-M023-T150-V012'),
 (150,13,23,'predecessor_revision','BS-M023-T150-V013'),
 (151,1,23,'organization_id','BS-M023-T151-V001'),
 (151,2,23,'case_id','BS-M023-T151-V002'),
 (151,3,23,'client_id','BS-M023-T151-V003'),
 (151,4,23,'sync_id','BS-M023-T151-V004'),
 (151,5,23,'connector_id','BS-M023-T151-V005'),
 (151,6,23,'connector_revision','BS-M023-T151-V006'),
 (151,7,23,'work_record_id','BS-M023-T151-V007'),
 (151,8,23,'work_revision','BS-M023-T151-V008'),
 (151,9,23,'external_event_ref','BS-M023-T151-V009'),
 (151,10,23,'sync_state','BS-M023-T151-V010'),
 (151,11,23,'external_version','BS-M023-T151-V011'),
 (151,12,23,'sync_at','BS-M023-T151-V012'),
 (151,13,23,'recorded_by','BS-M023-T151-V013'),
 (151,14,23,'recorded_at','BS-M023-T151-V014'),
 (151,15,23,'revision','BS-M023-T151-V015'),
 (151,16,23,'predecessor_revision','BS-M023-T151-V016'),
 (152,1,23,'organization_id','BS-M023-T152-V001'),
 (152,2,23,'route_id','BS-M023-T152-V002'),
 (152,3,23,'plan_date','BS-M023-T152-V003'),
 (152,4,23,'route_state','BS-M023-T152-V004'),
 (152,5,23,'estimated_travel_minutes','BS-M023-T152-V005'),
 (152,6,23,'recorded_by','BS-M023-T152-V006'),
 (152,7,23,'recorded_at','BS-M023-T152-V007'),
 (152,8,23,'revision','BS-M023-T152-V008'),
 (152,9,23,'predecessor_revision','BS-M023-T152-V009'),
 (153,1,23,'organization_id','BS-M023-T153-V001'),
 (153,2,23,'case_id','BS-M023-T153-V002'),
 (153,3,23,'client_id','BS-M023-T153-V003'),
 (153,4,23,'route_id','BS-M023-T153-V004'),
 (153,5,23,'visit_id','BS-M023-T153-V005'),
 (153,6,23,'route_revision','BS-M023-T153-V006'),
 (153,7,23,'visit_revision','BS-M023-T153-V007'),
 (153,8,23,'stop_no','BS-M023-T153-V008'),
 (153,9,23,'estimated_arrival','BS-M023-T153-V009'),
 (153,10,23,'estimated_travel_minutes','BS-M023-T153-V010'),
 (153,11,23,'recorded_by','BS-M023-T153-V011'),
 (153,12,23,'recorded_at','BS-M023-T153-V012'),
 (154,1,23,'organization_id','BS-M023-T154-V001'),
 (154,2,23,'case_id','BS-M023-T154-V002'),
 (154,3,23,'client_id','BS-M023-T154-V003'),
 (154,4,23,'job_id','BS-M023-T154-V004'),
 (154,5,23,'exchange_kind','BS-M023-T154-V005'),
 (154,6,23,'job_state','BS-M023-T154-V006'),
 (154,7,23,'manifest_hash','BS-M023-T154-V007'),
 (154,8,23,'protected_manifest_ref','BS-M023-T154-V008'),
 (154,9,23,'purpose','BS-M023-T154-V009'),
 (154,10,23,'recorded_by','BS-M023-T154-V010'),
 (154,11,23,'recorded_at','BS-M023-T154-V011'),
 (154,12,23,'revision','BS-M023-T154-V012'),
 (154,13,23,'predecessor_revision','BS-M023-T154-V013'),
 (155,1,23,'organization_id','BS-M023-T155-V001'),
 (155,2,23,'case_id','BS-M023-T155-V002'),
 (155,3,23,'client_id','BS-M023-T155-V003'),
 (155,4,23,'job_id','BS-M023-T155-V004'),
 (155,5,23,'document_id','BS-M023-T155-V005'),
 (155,6,23,'job_revision','BS-M023-T155-V006'),
 (155,7,23,'content_hash','BS-M023-T155-V007'),
 (155,8,23,'recorded_by','BS-M023-T155-V008'),
 (155,9,23,'recorded_at','BS-M023-T155-V009'),
 (156,1,24,'table_id','BS-M024-T156-V001'),
 (156,2,24,'table_migration','BS-M024-T156-V002'),
 (156,3,24,'table_name','BS-M024-T156-V003'),
 (156,4,24,'table_code','BS-M024-T156-V004'),
 (157,1,24,'table_id','BS-M024-T157-V001'),
 (157,2,24,'field_id','BS-M024-T157-V002'),
 (157,3,24,'field_migration','BS-M024-T157-V003'),
 (157,4,24,'column_name','BS-M024-T157-V004'),
 (157,5,24,'field_code','BS-M024-T157-V005'),
 (157,6,24,'definition_hash','BS-M024-T157-V006'),
 (157,7,24,'data_type','BS-M024-T157-V007'),
 (157,8,24,'column_type','BS-M024-T157-V008'),
 (157,9,24,'char_length','BS-M024-T157-V009'),
 (157,10,24,'numeric_precision','BS-M024-T157-V010'),
 (157,11,24,'numeric_scale','BS-M024-T157-V011'),
 (157,12,24,'datetime_precision','BS-M024-T157-V012'),
 (157,13,24,'nullable_flag','BS-M024-T157-V013'),
 (157,14,24,'required_on_insert','BS-M024-T157-V014'),
 (157,15,24,'generated_flag','BS-M024-T157-V015'),
 (158,1,24,'error_type','BS-M024-T158-V001'),
 (158,2,24,'label_de','BS-M024-T158-V002'),
 (158,3,24,'label_en','BS-M024-T158-V003'),
 (159,1,24,'object_kind','BS-M024-T159-V001'),
 (159,2,24,'object_scope','BS-M024-T159-V002'),
 (159,3,24,'object_name','BS-M024-T159-V003'),
 (159,4,24,'definition_hash','BS-M024-T159-V004'),
 (160,1,24,'table_id','BS-M024-T160-V001'),
 (160,2,24,'constraint_name','BS-M024-T160-V002'),
 (160,3,24,'field_id','BS-M024-T160-V003'),
 (160,4,24,'position_no','BS-M024-T160-V004');
INSERT INTO db_integrity_fields
 SELECT s.table_id,s.field_id,s.field_migration,s.column_name,s.field_code,l.definition_hash,l.data_type,l.column_type,l.char_length,l.numeric_precision,l.numeric_scale,l.datetime_precision,l.nullable_flag,l.required_on_insert,l.generated_flag
 FROM bs_seed_fields s JOIN db_integrity_tables t ON t.table_id=s.table_id
 JOIN db_integrity_live_fields l ON l.table_name=t.table_name AND l.column_name=s.column_name;

-- Constraint names are MySQL's actual names. Each composite rule maps ALL affected field codes.
INSERT INTO db_integrity_constraint_fields
 SELECT t.table_id,k.CONSTRAINT_NAME,f.field_id,k.ORDINAL_POSITION
 FROM information_schema.KEY_COLUMN_USAGE k JOIN db_integrity_tables t ON t.table_name=k.TABLE_NAME
 JOIN db_integrity_fields f ON f.table_id=t.table_id AND f.column_name=k.COLUMN_NAME
 WHERE k.TABLE_SCHEMA=DATABASE();
INSERT INTO db_integrity_constraint_fields
 SELECT t.table_id,tc.CONSTRAINT_NAME,f.field_id,f.field_id
 FROM information_schema.TABLE_CONSTRAINTS tc JOIN information_schema.CHECK_CONSTRAINTS ck ON ck.CONSTRAINT_SCHEMA=tc.CONSTRAINT_SCHEMA AND ck.CONSTRAINT_NAME=tc.CONSTRAINT_NAME
 JOIN db_integrity_tables t ON t.table_name=tc.TABLE_NAME JOIN db_integrity_fields f ON f.table_id=t.table_id
 WHERE tc.TABLE_SCHEMA=DATABASE() AND tc.CONSTRAINT_TYPE='CHECK' AND LOCATE(CONCAT(CHAR(96),f.column_name,CHAR(96)),ck.CHECK_CLAUSE)>0;

CREATE TEMPORARY TABLE bs_seed_objects(object_kind VARCHAR(24),object_scope VARCHAR(160),object_name VARCHAR(128),PRIMARY KEY(object_kind,object_scope,object_name));
INSERT INTO bs_seed_objects VALUES
 ('TRIGGER','changes','changes_no_update'),
 ('TRIGGER','changes','changes_no_delete'),
 ('TRIGGER','application_versions','versions_no_update'),
 ('TRIGGER','application_versions','versions_no_delete'),
 ('PROCEDURE','','append_confirmed_change'),
 ('TRIGGER','funds_request_events','funds_request_events_no_update'),
 ('TRIGGER','funds_request_events','funds_request_events_no_delete'),
 ('TRIGGER','funds_requests','funds_requests_no_update'),
 ('TRIGGER','funds_requests','funds_requests_no_delete'),
 ('PROCEDURE','','submit_funds_request'),
 ('PROCEDURE','','transition_funds_request'),
 ('TRIGGER','institution_field_values','institution_values_no_update'),
 ('TRIGGER','institution_field_values','institution_values_no_delete'),
 ('TRIGGER','court_order_scopes','order_scope_before_insert'),
 ('TRIGGER','court_order_verifications','order_verify_before_insert'),
 ('TRIGGER','client_module_events','module_event_before_insert'),
 ('TRIGGER','court_order_revisions','order_rev_no_update'),
 ('TRIGGER','court_order_revisions','order_rev_no_delete'),
 ('TRIGGER','court_order_scopes','order_scope_no_update'),
 ('TRIGGER','court_order_scopes','order_scope_no_delete'),
 ('TRIGGER','court_order_verifications','order_verify_no_update'),
 ('TRIGGER','court_order_verifications','order_verify_no_delete'),
 ('TRIGGER','client_support_profiles','support_profile_no_update'),
 ('TRIGGER','client_support_profiles','support_profile_no_delete'),
 ('TRIGGER','client_module_events','module_event_no_update'),
 ('TRIGGER','client_module_events','module_event_no_delete'),
 ('TRIGGER','form_template_fields','form_mapping_insert'),
 ('TRIGGER','form_template_approvals','form_template_approve'),
 ('TRIGGER','form_template_approvals','form_approval_withdraw'),
 ('TRIGGER','form_template_approvals','form_approval_no_delete'),
 ('TRIGGER','form_fill_revisions','form_fill_approved'),
 ('TRIGGER','form_outputs','form_output_approved'),
 ('TRIGGER','form_template_versions','form_version_no_update'),
 ('TRIGGER','form_template_versions','form_version_no_delete'),
 ('TRIGGER','form_template_fields','form_mapping_no_update'),
 ('TRIGGER','form_template_fields','form_mapping_no_delete'),
 ('TRIGGER','form_fill_revisions','form_fill_no_update'),
 ('TRIGGER','form_fill_revisions','form_fill_no_delete'),
 ('TRIGGER','form_outputs','form_output_no_update'),
 ('TRIGGER','form_outputs','form_output_no_delete'),
 ('TRIGGER','form_template_versions','form_template_period_insert'),
 ('TRIGGER','form_families','form_family_period_update'),
 ('TRIGGER','form_fill_revisions','form_fill_period_insert'),
 ('TRIGGER','client_fact_series','fact_series_no_update'),
 ('TRIGGER','client_fact_series','fact_series_no_delete'),
 ('TRIGGER','client_fact_revisions','fact_revision_no_update'),
 ('TRIGGER','client_fact_revisions','fact_revision_no_delete'),
 ('FUNCTION','','fact_has_permission'),
 ('PROCEDURE','','create_client_fact_series'),
 ('PROCEDURE','','append_client_fact'),
 ('PROCEDURE','','get_client_fact_as_of'),
 ('TRIGGER','client_network_versions','network_profile_before_insert'),
 ('TRIGGER','client_network_versions','network_profile_no_update'),
 ('TRIGGER','client_network_versions','network_profile_no_delete'),
 ('TRIGGER','client_employment_versions','employment_profile_before_insert'),
 ('TRIGGER','client_employment_versions','employment_profile_no_update'),
 ('TRIGGER','client_employment_versions','employment_profile_no_delete'),
 ('TRIGGER','client_benefit_versions','benefit_profile_before_insert'),
 ('TRIGGER','client_benefit_versions','benefit_profile_no_update'),
 ('TRIGGER','client_benefit_versions','benefit_profile_no_delete'),
 ('TRIGGER','client_health_condition_versions','condition_profile_before_insert'),
 ('TRIGGER','client_health_condition_versions','condition_profile_no_update'),
 ('TRIGGER','client_health_condition_versions','condition_profile_no_delete'),
 ('TRIGGER','client_disability_decision_versions','disability_profile_before_insert'),
 ('TRIGGER','client_disability_decision_versions','disability_profile_no_update'),
 ('TRIGGER','client_disability_decision_versions','disability_profile_no_delete'),
 ('TRIGGER','client_disability_decision_marks','marks_profile_before_insert'),
 ('TRIGGER','client_disability_decision_marks','marks_profile_no_update'),
 ('TRIGGER','client_disability_decision_marks','marks_profile_no_delete'),
 ('TRIGGER','client_care_grade_versions','caregrade_profile_before_insert'),
 ('TRIGGER','client_care_grade_versions','caregrade_profile_no_update'),
 ('TRIGGER','client_care_grade_versions','caregrade_profile_no_delete'),
 ('TRIGGER','client_household_member_versions','household_profile_before_insert'),
 ('TRIGGER','client_household_member_versions','household_profile_no_update'),
 ('TRIGGER','client_household_member_versions','household_profile_no_delete'),
 ('TRIGGER','case_work_item_versions','workitem_profile_before_insert'),
 ('TRIGGER','case_work_item_versions','workitem_profile_no_update'),
 ('TRIGGER','case_work_item_versions','workitem_profile_no_delete'),
 ('TRIGGER','case_correspondence_versions','correspondence_profile_before_insert'),
 ('TRIGGER','case_correspondence_versions','correspondence_profile_no_update'),
 ('TRIGGER','case_correspondence_versions','correspondence_profile_no_delete'),
 ('TRIGGER','client_contract_versions','contract_profile_before_insert'),
 ('TRIGGER','client_contract_versions','contract_profile_no_update'),
 ('TRIGGER','client_contract_versions','contract_profile_no_delete'),
 ('TRIGGER','client_financial_accounts','account_profile_before_insert'),
 ('TRIGGER','client_financial_accounts','account_profile_no_update'),
 ('TRIGGER','client_financial_accounts','account_profile_no_delete'),
 ('TRIGGER','client_ledger_entries','ledger_profile_before_insert'),
 ('TRIGGER','client_ledger_entries','ledger_profile_no_update'),
 ('TRIGGER','client_ledger_entries','ledger_profile_no_delete'),
 ('TRIGGER','client_financial_position_versions','position_profile_before_insert'),
 ('TRIGGER','client_financial_position_versions','position_profile_no_update'),
 ('TRIGGER','client_financial_position_versions','position_profile_no_delete'),
 ('PROCEDURE','','get_case_health_profile'),
 ('TRIGGER','court_extraction_candidates','extraction_intake_insert'),
 ('TRIGGER','case_intake_question_versions','question_intake_insert'),
 ('TRIGGER','case_guardian_notice_versions','notice_intake_insert'),
 ('TRIGGER','court_extraction_candidates','extraction_intake_no_update'),
 ('TRIGGER','court_extraction_candidates','extraction_intake_no_delete'),
 ('TRIGGER','case_intake_question_versions','question_intake_no_update'),
 ('TRIGGER','case_intake_question_versions','question_intake_no_delete'),
 ('TRIGGER','case_guardian_notice_versions','notice_intake_no_update'),
 ('TRIGGER','case_guardian_notice_versions','notice_intake_no_delete'),
 ('TRIGGER','privacy_notice_records','privacy_notice_insert'),
 ('TRIGGER','disclosure_review_versions','disclosure_review_insert'),
 ('TRIGGER','insurance_contract_details','insurance_details_insert'),
 ('TRIGGER','privacy_notice_records','privacy_notice_no_update'),
 ('TRIGGER','privacy_notice_records','privacy_notice_no_delete'),
 ('TRIGGER','disclosure_review_versions','disclosure_review_no_update'),
 ('TRIGGER','disclosure_review_versions','disclosure_review_no_delete'),
 ('TRIGGER','insurance_contract_details','insurance_details_no_update'),
 ('TRIGGER','insurance_contract_details','insurance_details_no_delete'),
 ('TRIGGER','form_transfer_events','transfer_event_no_update'),
 ('TRIGGER','form_transfer_events','transfer_event_no_delete'),
 ('TRIGGER','form_outputs','form_output_transfer_conflicts'),
 ('PROCEDURE','','transfer_verified_form_field'),
 ('TRIGGER','case_logical_addresses','logical_case_before_insert'),
 ('TRIGGER','qr_data_targets','qr_target_before_insert'),
 ('TRIGGER','case_logical_addresses','logical_case_no_update'),
 ('TRIGGER','case_logical_addresses','logical_case_no_delete'),
 ('TRIGGER','qr_data_targets','qr_target_no_update'),
 ('TRIGGER','qr_data_targets','qr_target_no_delete'),
 ('TRIGGER','qr_access_links','qr_link_no_update'),
 ('TRIGGER','qr_access_links','qr_link_no_delete'),
 ('TRIGGER','qr_link_revocations','qr_revoke_no_update'),
 ('TRIGGER','qr_link_revocations','qr_revoke_no_delete'),
 ('TRIGGER','qr_access_events','qr_event_no_update'),
 ('TRIGGER','qr_access_events','qr_event_no_delete'),
 ('FUNCTION','','qr_resolvable_revision'),
 ('PROCEDURE','','issue_qr_reference'),
 ('PROCEDURE','','redeem_qr_reference'),
 ('PROCEDURE','','revoke_qr_reference'),
 ('VIEW','localized_labels','localized_labels'),
 ('TRIGGER','practice_office_permissions','bp_practice_office_permissions_bu'),
 ('TRIGGER','practice_office_permissions','bp_practice_office_permissions_bd'),
 ('TRIGGER','practice_office_permission_revocations','bp_practice_office_permission_revocations_bu'),
 ('TRIGGER','practice_office_permission_revocations','bp_practice_office_permission_revocations_bd'),
 ('TRIGGER','initiative_types','bp_initiative_types_bi'),
 ('TRIGGER','initiative_types','bp_initiative_types_bu'),
 ('TRIGGER','initiative_types','bp_initiative_types_bd'),
 ('TRIGGER','initiative_type_versions','bp_initiative_type_versions_bi'),
 ('TRIGGER','initiative_type_versions','bp_initiative_type_versions_bu'),
 ('TRIGGER','initiative_type_versions','bp_initiative_type_versions_bd'),
 ('TRIGGER','initiative_field_definitions','bp_initiative_field_definitions_bi'),
 ('TRIGGER','initiative_field_definitions','bp_initiative_field_definitions_bu'),
 ('TRIGGER','initiative_field_definitions','bp_initiative_field_definitions_bd'),
 ('TRIGGER','initiatives','bp_initiatives_bi'),
 ('TRIGGER','initiatives','bp_initiatives_bu'),
 ('TRIGGER','initiatives','bp_initiatives_bd'),
 ('TRIGGER','initiative_revisions','bp_initiative_revisions_bi'),
 ('TRIGGER','initiative_revisions','bp_initiative_revisions_bu'),
 ('TRIGGER','initiative_revisions','bp_initiative_revisions_bd'),
 ('TRIGGER','initiative_field_values','bp_initiative_field_values_bi'),
 ('TRIGGER','initiative_field_values','bp_initiative_field_values_bu'),
 ('TRIGGER','initiative_field_values','bp_initiative_field_values_bd'),
 ('FUNCTION','','practice_has_office_permission'),
 ('VIEW','initiative_latest','initiative_latest'),
 ('TRIGGER','initiative_party_assignments','bp_initiative_party_assignments_bi'),
 ('TRIGGER','initiative_party_assignments','bp_initiative_party_assignments_bu'),
 ('TRIGGER','initiative_party_assignments','bp_initiative_party_assignments_bd'),
 ('TRIGGER','initiative_application_links','bp_initiative_application_links_bi'),
 ('TRIGGER','initiative_application_links','bp_initiative_application_links_bu'),
 ('TRIGGER','initiative_application_links','bp_initiative_application_links_bd'),
 ('TRIGGER','initiative_document_links','bp_initiative_document_links_bi'),
 ('TRIGGER','initiative_document_links','bp_initiative_document_links_bu'),
 ('TRIGGER','initiative_document_links','bp_initiative_document_links_bd'),
 ('TRIGGER','initiative_work_item_links','bp_initiative_work_item_links_bi'),
 ('TRIGGER','initiative_work_item_links','bp_initiative_work_item_links_bu'),
 ('TRIGGER','initiative_work_item_links','bp_initiative_work_item_links_bd'),
 ('TRIGGER','initiative_correspondence_links','bp_initiative_correspondence_links_bi'),
 ('TRIGGER','initiative_correspondence_links','bp_initiative_correspondence_links_bu'),
 ('TRIGGER','initiative_correspondence_links','bp_initiative_correspondence_links_bd'),
 ('TRIGGER','initiative_benefit_links','bp_initiative_benefit_links_bi'),
 ('TRIGGER','initiative_benefit_links','bp_initiative_benefit_links_bu'),
 ('TRIGGER','initiative_benefit_links','bp_initiative_benefit_links_bd'),
 ('TRIGGER','initiative_contract_links','bp_initiative_contract_links_bi'),
 ('TRIGGER','initiative_contract_links','bp_initiative_contract_links_bu'),
 ('TRIGGER','initiative_contract_links','bp_initiative_contract_links_bd'),
 ('TRIGGER','initiative_position_links','bp_initiative_position_links_bi'),
 ('TRIGGER','initiative_position_links','bp_initiative_position_links_bu'),
 ('TRIGGER','initiative_position_links','bp_initiative_position_links_bd'),
 ('TRIGGER','initiative_dependencies','bp_initiative_dependencies_bi'),
 ('TRIGGER','initiative_dependencies','bp_initiative_dependencies_bu'),
 ('TRIGGER','initiative_dependencies','bp_initiative_dependencies_bd'),
 ('TRIGGER','office_intake_items','bp_office_intake_items_bi'),
 ('TRIGGER','office_intake_items','bp_office_intake_items_bu'),
 ('TRIGGER','office_intake_items','bp_office_intake_items_bd'),
 ('TRIGGER','office_intake_events','bp_office_intake_events_bi'),
 ('TRIGGER','office_intake_events','bp_office_intake_events_bu'),
 ('TRIGGER','office_intake_events','bp_office_intake_events_bd'),
 ('TRIGGER','practice_work_item_details','bp_practice_work_item_details_bi'),
 ('TRIGGER','practice_work_item_details','bp_practice_work_item_details_bu'),
 ('TRIGGER','practice_work_item_details','bp_practice_work_item_details_bd'),
 ('TRIGGER','practice_evidence_requirements','bp_practice_evidence_requirements_bi'),
 ('TRIGGER','practice_evidence_requirements','bp_practice_evidence_requirements_bu'),
 ('TRIGGER','practice_evidence_requirements','bp_practice_evidence_requirements_bd'),
 ('TRIGGER','practice_evidence_document_links','bp_practice_evidence_document_links_bi'),
 ('TRIGGER','practice_evidence_document_links','bp_practice_evidence_document_links_bu'),
 ('TRIGGER','practice_evidence_document_links','bp_practice_evidence_document_links_bd'),
 ('TRIGGER','practice_workflow_versions','bp_practice_workflow_versions_bi'),
 ('TRIGGER','practice_workflow_versions','bp_practice_workflow_versions_bu'),
 ('TRIGGER','practice_workflow_versions','bp_practice_workflow_versions_bd'),
 ('TRIGGER','practice_case_events','bp_practice_case_events_bi'),
 ('TRIGGER','practice_case_events','bp_practice_case_events_bu'),
 ('TRIGGER','practice_case_events','bp_practice_case_events_bd'),
 ('TRIGGER','practice_workflow_suggestions','bp_practice_workflow_suggestions_bi'),
 ('TRIGGER','practice_workflow_suggestions','bp_practice_workflow_suggestions_bu'),
 ('TRIGGER','practice_workflow_suggestions','bp_practice_workflow_suggestions_bd'),
 ('TRIGGER','practice_suggestion_decisions','bp_practice_suggestion_decisions_bi'),
 ('TRIGGER','practice_suggestion_decisions','bp_practice_suggestion_decisions_bu'),
 ('TRIGGER','practice_suggestion_decisions','bp_practice_suggestion_decisions_bd'),
 ('TRIGGER','practice_correspondence_context','bp_practice_correspondence_context_bi'),
 ('TRIGGER','practice_correspondence_context','bp_practice_correspondence_context_bu'),
 ('TRIGGER','practice_correspondence_context','bp_practice_correspondence_context_bd'),
 ('TRIGGER','practice_dispatch_events','bp_practice_dispatch_events_bi'),
 ('TRIGGER','practice_dispatch_events','bp_practice_dispatch_events_bu'),
 ('TRIGGER','practice_dispatch_events','bp_practice_dispatch_events_bd'),
 ('VIEW','office_intake_latest','office_intake_latest'),
 ('TRIGGER','practice_emergency_contacts','bp_practice_emergency_contacts_bi'),
 ('TRIGGER','practice_emergency_contacts','bp_practice_emergency_contacts_bu'),
 ('TRIGGER','practice_emergency_contacts','bp_practice_emergency_contacts_bd'),
 ('TRIGGER','practice_guardian_substitutions','bp_practice_guardian_substitutions_bi'),
 ('TRIGGER','practice_guardian_substitutions','bp_practice_guardian_substitutions_bu'),
 ('TRIGGER','practice_guardian_substitutions','bp_practice_guardian_substitutions_bd'),
 ('TRIGGER','practice_report_periods','bp_practice_report_periods_bi'),
 ('TRIGGER','practice_report_periods','bp_practice_report_periods_bu'),
 ('TRIGGER','practice_report_periods','bp_practice_report_periods_bd'),
 ('TRIGGER','practice_medication_versions','bp_practice_medication_versions_bi'),
 ('TRIGGER','practice_medication_versions','bp_practice_medication_versions_bu'),
 ('TRIGGER','practice_medication_versions','bp_practice_medication_versions_bd'),
 ('TRIGGER','practice_aid_versions','bp_practice_aid_versions_bi'),
 ('TRIGGER','practice_aid_versions','bp_practice_aid_versions_bu'),
 ('TRIGGER','practice_aid_versions','bp_practice_aid_versions_bd'),
 ('TRIGGER','practice_visit_policies','bp_practice_visit_policies_bi'),
 ('TRIGGER','practice_visit_policies','bp_practice_visit_policies_bu'),
 ('TRIGGER','practice_visit_policies','bp_practice_visit_policies_bd'),
 ('TRIGGER','practice_visit_events','bp_practice_visit_events_bi'),
 ('TRIGGER','practice_visit_events','bp_practice_visit_events_bu'),
 ('TRIGGER','practice_visit_events','bp_practice_visit_events_bd'),
 ('VIEW','practice_calendar_latest','practice_calendar_latest'),
 ('VIEW','practice_timeline_latest','practice_timeline_latest'),
 ('TRIGGER','practice_account_management','bp_practice_account_management_bi'),
 ('TRIGGER','practice_account_management','bp_practice_account_management_bu'),
 ('TRIGGER','practice_account_management','bp_practice_account_management_bd'),
 ('TRIGGER','practice_accounting_periods','bp_practice_accounting_periods_bi'),
 ('TRIGGER','practice_accounting_periods','bp_practice_accounting_periods_bu'),
 ('TRIGGER','practice_accounting_periods','bp_practice_accounting_periods_bd'),
 ('TRIGGER','practice_ledger_reconciliations','bp_practice_ledger_reconciliations_bi'),
 ('TRIGGER','practice_ledger_reconciliations','bp_practice_ledger_reconciliations_bu'),
 ('TRIGGER','practice_ledger_reconciliations','bp_practice_ledger_reconciliations_bd'),
 ('TRIGGER','practice_ledger_evidence_links','bp_practice_ledger_evidence_links_bi'),
 ('TRIGGER','practice_ledger_evidence_links','bp_practice_ledger_evidence_links_bu'),
 ('TRIGGER','practice_ledger_evidence_links','bp_practice_ledger_evidence_links_bd'),
 ('TRIGGER','practice_ledger_evidence_status','bp_practice_ledger_evidence_status_bi'),
 ('TRIGGER','practice_ledger_evidence_status','bp_practice_ledger_evidence_status_bu'),
 ('TRIGGER','practice_ledger_evidence_status','bp_practice_ledger_evidence_status_bd'),
 ('TRIGGER','practice_inventory_details','bp_practice_inventory_details_bi'),
 ('TRIGGER','practice_inventory_details','bp_practice_inventory_details_bu'),
 ('TRIGGER','practice_inventory_details','bp_practice_inventory_details_bd'),
 ('TRIGGER','practice_office_accounts','bp_practice_office_accounts_bi'),
 ('TRIGGER','practice_office_accounts','bp_practice_office_accounts_bu'),
 ('TRIGGER','practice_office_accounts','bp_practice_office_accounts_bd'),
 ('TRIGGER','practice_office_ledger_entries','bp_practice_office_ledger_entries_bi'),
 ('TRIGGER','practice_office_ledger_entries','bp_practice_office_ledger_entries_bu'),
 ('TRIGGER','practice_office_ledger_entries','bp_practice_office_ledger_entries_bd'),
 ('TRIGGER','practice_remuneration_claims','bp_practice_remuneration_claims_bi'),
 ('TRIGGER','practice_remuneration_claims','bp_practice_remuneration_claims_bu'),
 ('TRIGGER','practice_remuneration_claims','bp_practice_remuneration_claims_bd'),
 ('TRIGGER','practice_remuneration_revisions','bp_practice_remuneration_revisions_bi'),
 ('TRIGGER','practice_remuneration_revisions','bp_practice_remuneration_revisions_bu'),
 ('TRIGGER','practice_remuneration_revisions','bp_practice_remuneration_revisions_bd'),
 ('TRIGGER','practice_remuneration_allocations','bp_practice_remuneration_allocations_bi'),
 ('TRIGGER','practice_remuneration_allocations','bp_practice_remuneration_allocations_bu'),
 ('TRIGGER','practice_remuneration_allocations','bp_practice_remuneration_allocations_bd'),
 ('PROCEDURE','','practice_allocate_remuneration'),
 ('VIEW','practice_remuneration_balances','practice_remuneration_balances'),
 ('TRIGGER','practice_client_identity_versions','bp_practice_client_identity_versions_bi'),
 ('TRIGGER','practice_client_identity_versions','bp_practice_client_identity_versions_bu'),
 ('TRIGGER','practice_client_identity_versions','bp_practice_client_identity_versions_bd'),
 ('TRIGGER','practice_private_drafts','bp_practice_private_drafts_bi'),
 ('TRIGGER','practice_private_drafts','bp_practice_private_drafts_bu'),
 ('TRIGGER','practice_private_drafts','bp_practice_private_drafts_bd'),
 ('TRIGGER','practice_private_draft_versions','bp_practice_private_draft_versions_bi'),
 ('TRIGGER','practice_private_draft_versions','bp_practice_private_draft_versions_bu'),
 ('TRIGGER','practice_private_draft_versions','bp_practice_private_draft_versions_bd'),
 ('TRIGGER','practice_private_share_versions','bp_practice_private_share_versions_bi'),
 ('TRIGGER','practice_private_share_versions','bp_practice_private_share_versions_bu'),
 ('TRIGGER','practice_private_share_versions','bp_practice_private_share_versions_bd'),
 ('TRIGGER','practice_client_goal_versions','bp_practice_client_goal_versions_bi'),
 ('TRIGGER','practice_client_goal_versions','bp_practice_client_goal_versions_bu'),
 ('TRIGGER','practice_client_goal_versions','bp_practice_client_goal_versions_bd'),
 ('TRIGGER','practice_case_sharing_versions','bp_practice_case_sharing_versions_bi'),
 ('TRIGGER','practice_case_sharing_versions','bp_practice_case_sharing_versions_bu'),
 ('TRIGGER','practice_case_sharing_versions','bp_practice_case_sharing_versions_bd'),
 ('TRIGGER','practice_transient_media_jobs','bp_practice_transient_media_jobs_bi'),
 ('TRIGGER','practice_note_versions','bp_practice_note_versions_bi'),
 ('TRIGGER','practice_note_versions','bp_practice_note_versions_bu'),
 ('TRIGGER','practice_note_versions','bp_practice_note_versions_bd'),
 ('TRIGGER','practice_report_versions','bp_practice_report_versions_bi'),
 ('TRIGGER','practice_report_versions','bp_practice_report_versions_bu'),
 ('TRIGGER','practice_report_versions','bp_practice_report_versions_bd'),
 ('TRIGGER','practice_report_note_sources','bp_practice_report_note_sources_bi'),
 ('TRIGGER','practice_report_note_sources','bp_practice_report_note_sources_bu'),
 ('TRIGGER','practice_report_note_sources','bp_practice_report_note_sources_bd'),
 ('TRIGGER','practice_report_document_sources','bp_practice_report_document_sources_bi'),
 ('TRIGGER','practice_report_document_sources','bp_practice_report_document_sources_bu'),
 ('TRIGGER','practice_report_document_sources','bp_practice_report_document_sources_bd'),
 ('FUNCTION','','practice_is_client_actor'),
 ('PROCEDURE','','practice_get_private_draft'),
 ('TRIGGER','practice_rule_packages','bp_practice_rule_packages_bi'),
 ('TRIGGER','practice_rule_packages','bp_practice_rule_packages_bu'),
 ('TRIGGER','practice_rule_packages','bp_practice_rule_packages_bd'),
 ('TRIGGER','practice_rule_package_reviews','bp_practice_rule_package_reviews_bi'),
 ('TRIGGER','practice_rule_package_reviews','bp_practice_rule_package_reviews_bu'),
 ('TRIGGER','practice_rule_package_reviews','bp_practice_rule_package_reviews_bd'),
 ('TRIGGER','practice_rule_items','bp_practice_rule_items_bi'),
 ('TRIGGER','practice_rule_items','bp_practice_rule_items_bu'),
 ('TRIGGER','practice_rule_items','bp_practice_rule_items_bd'),
 ('TRIGGER','practice_assistance_sessions','bp_practice_assistance_sessions_bi'),
 ('TRIGGER','practice_assistance_sessions','bp_practice_assistance_sessions_bu'),
 ('TRIGGER','practice_assistance_sessions','bp_practice_assistance_sessions_bd'),
 ('TRIGGER','practice_assistance_answers','bp_practice_assistance_answers_bi'),
 ('TRIGGER','practice_assistance_answers','bp_practice_assistance_answers_bu'),
 ('TRIGGER','practice_assistance_answers','bp_practice_assistance_answers_bd'),
 ('TRIGGER','practice_connector_versions','bp_practice_connector_versions_bi'),
 ('TRIGGER','practice_connector_versions','bp_practice_connector_versions_bu'),
 ('TRIGGER','practice_connector_versions','bp_practice_connector_versions_bd'),
 ('TRIGGER','practice_calendar_sync_events','bp_practice_calendar_sync_events_bi'),
 ('TRIGGER','practice_calendar_sync_events','bp_practice_calendar_sync_events_bu'),
 ('TRIGGER','practice_calendar_sync_events','bp_practice_calendar_sync_events_bd'),
 ('TRIGGER','practice_route_plans','bp_practice_route_plans_bi'),
 ('TRIGGER','practice_route_plans','bp_practice_route_plans_bu'),
 ('TRIGGER','practice_route_plans','bp_practice_route_plans_bd'),
 ('TRIGGER','practice_route_stops','bp_practice_route_stops_bi'),
 ('TRIGGER','practice_route_stops','bp_practice_route_stops_bu'),
 ('TRIGGER','practice_route_stops','bp_practice_route_stops_bd'),
 ('TRIGGER','practice_exchange_jobs','bp_practice_exchange_jobs_bi'),
 ('TRIGGER','practice_exchange_jobs','bp_practice_exchange_jobs_bu'),
 ('TRIGGER','practice_exchange_jobs','bp_practice_exchange_jobs_bd'),
 ('TRIGGER','practice_exchange_documents','bp_practice_exchange_documents_bi'),
 ('TRIGGER','practice_exchange_documents','bp_practice_exchange_documents_bu'),
 ('TRIGGER','practice_exchange_documents','bp_practice_exchange_documents_bd'),
 ('VIEW','practice_approved_rules','practice_approved_rules');

DELIMITER //
CREATE PROCEDURE db_integrity_verify_bootstrap()
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M024-T000-V000-E001: integrity checks disabled'; END IF;
 IF (SELECT COUNT(*) FROM db_integrity_tables)<>160
 OR (SELECT COUNT(*) FROM db_integrity_fields)<>1746
 OR (SELECT COUNT(*) FROM db_integrity_live_fields)<>1746
 OR EXISTS(SELECT 1 FROM db_integrity_live_fields l LEFT JOIN db_integrity_tables t ON t.table_name=l.table_name LEFT JOIN db_integrity_fields f ON f.table_id=t.table_id AND f.column_name=l.column_name WHERE f.field_id IS NULL)
 OR EXISTS(SELECT 1 FROM bs_seed_objects s LEFT JOIN db_integrity_live_objects a ON a.object_kind=s.object_kind AND a.object_scope=s.object_scope AND a.object_name=s.object_name WHERE a.object_name IS NULL)
 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M024-T000-V000-E013: existing schema does not match the fixed manifest'; END IF;
END//
DELIMITER ;
CALL db_integrity_verify_bootstrap();
DROP PROCEDURE db_integrity_verify_bootstrap;
DROP TEMPORARY TABLE bs_seed_fields;
DROP TEMPORARY TABLE bs_seed_objects;

DELIMITER //
CREATE PROCEDURE db_diagnostic_reset()
SQL SECURITY DEFINER
BEGIN
 DROP TEMPORARY TABLE IF EXISTS bs_integrity_findings;
 CREATE TEMPORARY TABLE bs_integrity_findings(
   finding_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
   severity ENUM('ERROR','WARNING') NOT NULL,
   error_code VARCHAR(48) NOT NULL,
   table_name VARCHAR(160) NOT NULL,
   field_name VARCHAR(128) NOT NULL,
   detail VARCHAR(500) NOT NULL
 ) ENGINE=InnoDB;
END//

-- Lightweight manifest check plus optional deep existing foreign-key scan.
CREATE PROCEDURE db_integrity_collect(IN p_deep BOOLEAN)
SQL SECURITY DEFINER
BEGIN
 DECLARE done BOOLEAN DEFAULT FALSE;
 DECLARE v_table VARCHAR(64); DECLARE v_parent VARCHAR(64); DECLARE v_constraint VARCHAR(64);
 DECLARE v_nonnull TEXT; DECLARE v_join TEXT; DECLARE v_code VARCHAR(48); DECLARE v_fields VARCHAR(128);
 DECLARE fk_cursor CURSOR FOR
  SELECT k.TABLE_NAME,k.REFERENCED_TABLE_NAME,k.CONSTRAINT_NAME,
   GROUP_CONCAT(CONCAT('c.`',k.COLUMN_NAME,'` IS NOT NULL') ORDER BY k.ORDINAL_POSITION SEPARATOR ' AND '),
   GROUP_CONCAT(CONCAT('p.`',k.REFERENCED_COLUMN_NAME,'`=c.`',k.COLUMN_NAME,'`') ORDER BY k.ORDINAL_POSITION SEPARATOR ' AND '),
   MIN(f.field_code),LEFT(GROUP_CONCAT(k.COLUMN_NAME ORDER BY k.ORDINAL_POSITION SEPARATOR ','),128)
  FROM information_schema.KEY_COLUMN_USAGE k JOIN db_integrity_tables t ON t.table_name=k.TABLE_NAME
  JOIN db_integrity_fields f ON f.table_id=t.table_id AND f.column_name=k.COLUMN_NAME
  WHERE k.TABLE_SCHEMA=DATABASE() AND k.REFERENCED_TABLE_SCHEMA=DATABASE()
  GROUP BY k.TABLE_NAME,k.REFERENCED_TABLE_NAME,k.CONSTRAINT_NAME;
 DECLARE CONTINUE HANDLER FOR NOT FOUND SET done=TRUE;
 CALL db_diagnostic_reset();
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   INSERT INTO bs_integrity_findings(severity,error_code,table_name,field_name,detail)
   VALUES ('ERROR','BS-M024-T000-V000-E001','','','FOREIGN_KEY_CHECKS and UNIQUE_CHECKS must be enabled');
 END IF;
 INSERT INTO bs_integrity_findings(severity,error_code,table_name,field_name,detail)
 SELECT 'ERROR',CONCAT(f.field_code,'-E013'),t.table_name,f.column_name,
 IF(l.column_name IS NULL,'Registered field missing','Field definition differs from baseline')
 FROM db_integrity_fields f JOIN db_integrity_tables t USING(table_id)
 LEFT JOIN db_integrity_live_fields l ON l.table_name=t.table_name AND l.column_name=f.column_name
 WHERE l.column_name IS NULL OR BINARY l.definition_hash<>BINARY f.definition_hash;
 INSERT INTO bs_integrity_findings(severity,error_code,table_name,field_name,detail)
 SELECT 'ERROR',CONCAT(COALESCE(t.table_code,'BS-M024-T000'),'-V000-E013'),l.table_name,l.column_name,'Unregistered field'
 FROM db_integrity_live_fields l LEFT JOIN db_integrity_tables t ON t.table_name=l.table_name
 LEFT JOIN db_integrity_fields f ON f.table_id=t.table_id AND f.column_name=l.column_name
 WHERE f.field_id IS NULL;
 INSERT INTO bs_integrity_findings(severity,error_code,table_name,field_name,detail)
 SELECT 'ERROR',CONCAT(COALESCE(t.table_code,'BS-M024-T000'),'-V000-E013'),o.object_scope,o.object_name,
 CONCAT(o.object_kind,IF(l.object_name IS NULL,' missing',' definition differs from baseline'))
 FROM db_integrity_objects o LEFT JOIN db_integrity_live_objects l ON l.object_kind=o.object_kind AND l.object_scope=o.object_scope AND l.object_name=o.object_name
 LEFT JOIN db_integrity_tables t ON t.table_name=SUBSTRING_INDEX(o.object_scope,'.',1)
 WHERE l.object_name IS NULL OR BINARY l.definition_hash<>BINARY o.definition_hash;
 INSERT INTO bs_integrity_findings(severity,error_code,table_name,field_name,detail)
 SELECT 'ERROR',CONCAT(COALESCE(t.table_code,'BS-M024-T000'),'-V000-E013'),l.object_scope,l.object_name,CONCAT('Unregistered ',l.object_kind)
 FROM db_integrity_live_objects l LEFT JOIN db_integrity_objects o ON l.object_kind=o.object_kind AND l.object_scope=o.object_scope AND l.object_name=o.object_name
 LEFT JOIN db_integrity_tables t ON t.table_name=SUBSTRING_INDEX(l.object_scope,'.',1)
 WHERE o.object_name IS NULL;
 IF p_deep AND NOT EXISTS(SELECT 1 FROM bs_integrity_findings WHERE severity='ERROR') THEN
   OPEN fk_cursor;
   read_loop: LOOP
     FETCH fk_cursor INTO v_table,v_parent,v_constraint,v_nonnull,v_join,v_code,v_fields;
     IF done THEN LEAVE read_loop; END IF;
     SET @bs_integrity_count=0;
     SET @bs_integrity_sql=CONCAT('SELECT COUNT(*) INTO @bs_integrity_count FROM `',v_table,'` c WHERE ',v_nonnull,' AND NOT EXISTS (SELECT 1 FROM `',v_parent,'` p WHERE ',v_join,')');
     PREPARE bs_integrity_stmt FROM @bs_integrity_sql;
     EXECUTE bs_integrity_stmt; DEALLOCATE PREPARE bs_integrity_stmt;
     IF @bs_integrity_count>0 THEN
       INSERT INTO bs_integrity_findings(severity,error_code,table_name,field_name,detail)
       VALUES ('ERROR',CONCAT(v_code,'-E017'),v_table,v_fields,CONCAT(v_constraint,': ',@bs_integrity_count,' orphaned row(s)'));
     END IF;
   END LOOP;
   CLOSE fk_cursor;
 END IF;
 SET @bs_integrity_sql=NULL; SET @bs_integrity_count=NULL;
END//

CREATE PROCEDURE db_self_check(IN p_deep BOOLEAN)
SQL SECURITY DEFINER
BEGIN
 CALL db_integrity_collect(p_deep);
 SELECT severity,error_code,table_name,field_name,detail FROM bs_integrity_findings ORDER BY finding_id;
 SELECT IF(COUNT(*)>0,'FAIL','PASS') AS integrity_status,
 (SELECT COUNT(*) FROM db_integrity_tables) AS registered_tables,
 (SELECT COUNT(*) FROM db_integrity_fields) AS registered_fields,
 COUNT(*) AS error_count FROM bs_integrity_findings WHERE severity='ERROR';
 DROP TEMPORARY TABLE bs_integrity_findings;
END//

CREATE PROCEDURE db_abort_on_diagnostics()
SQL SECURITY DEFINER
BEGIN
 DECLARE v_message VARCHAR(128) DEFAULT NULL;
 SELECT MIN(CONCAT(error_code,': ',LEFT(detail,80))) INTO v_message FROM bs_integrity_findings WHERE severity='ERROR';
 IF v_message IS NOT NULL THEN
   DROP TEMPORARY TABLE bs_integrity_findings;
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT=v_message;
 END IF;
 DROP TEMPORARY TABLE bs_integrity_findings;
END//

CREATE PROCEDURE db_assert_integrity(IN p_deep BOOLEAN)
SQL SECURITY DEFINER
BEGIN
 CALL db_integrity_collect(p_deep);
 CALL db_abort_on_diagnostics();
END//

-- Read-only proposed payload validation: never writes domain data.
-- Full SQL CHECK, uniqueness, concurrency and stored business rules are still enforced by the actual statement.
CREATE PROCEDURE db_candidate_collect(IN p_table VARCHAR(64),IN p_operation VARCHAR(10),IN p_values JSON)
SQL SECURITY DEFINER
proc: BEGIN
 DECLARE done BOOLEAN DEFAULT FALSE;
 DECLARE v_tid SMALLINT UNSIGNED; DECLARE v_tcode VARCHAR(24);
 DECLARE v_old_gc BIGINT UNSIGNED DEFAULT NULL; DECLARE v_check_clause LONGTEXT; DECLARE v_projection LONGTEXT; DECLARE v_charset VARCHAR(64);
 DECLARE v_col VARCHAR(64); DECLARE v_code VARCHAR(32); DECLARE v_type VARCHAR(64); DECLARE v_coltype TEXT;
 DECLARE v_max BIGINT UNSIGNED; DECLARE v_prec INT UNSIGNED; DECLARE v_scale INT UNSIGNED;
 DECLARE v_nullable BOOLEAN; DECLARE v_required BOOLEAN; DECLARE v_generated BOOLEAN;
 DECLARE v_json JSON; DECLARE v_kind VARCHAR(32); DECLARE v_text TEXT; DECLARE v_path VARCHAR(100);
 DECLARE v_err CHAR(4); DECLARE v_min DECIMAL(65,0); DECLARE v_upper DECIMAL(65,0); DECLARE v_num DECIMAL(65,0);
 DECLARE v_year INT; DECLARE v_month INT; DECLARE v_day INT; DECLARE v_days INT;
 DECLARE v_from VARCHAR(64); DECLARE v_constraint VARCHAR(64); DECLARE v_comparison TEXT; DECLARE v_fk_code VARCHAR(32);
 DECLARE v_fk_fields VARCHAR(128); DECLARE v_fk_kind CHAR(4); DECLARE v_supplied INT; DECLARE v_members INT;
 DECLARE c_fields CURSOR FOR SELECT f.column_name,f.field_code,f.data_type,f.column_type,f.char_length,f.numeric_precision,f.numeric_scale,f.nullable_flag,f.required_on_insert,f.generated_flag,c.CHARACTER_SET_NAME
  FROM db_integrity_fields f JOIN information_schema.COLUMNS c ON c.TABLE_SCHEMA=DATABASE() AND c.TABLE_NAME=p_table AND c.COLUMN_NAME=f.column_name WHERE f.table_id=v_tid ORDER BY f.field_id;
 DECLARE c_refs CURSOR FOR
  SELECT k.REFERENCED_TABLE_NAME,k.CONSTRAINT_NAME,
   GROUP_CONCAT(CONCAT('p.`',k.REFERENCED_COLUMN_NAME,'`=',IF(f.data_type IN ('binary','varbinary'),'UNHEX(',''),
       'JSON_UNQUOTE(JSON_EXTRACT(@bs_check_values,',QUOTE(CONCAT('$."',k.COLUMN_NAME,'"')), '))',IF(f.data_type IN ('binary','varbinary'),')','')) ORDER BY k.ORDINAL_POSITION SEPARATOR ' AND '),
   MIN(f.field_code),LEFT(GROUP_CONCAT(k.COLUMN_NAME ORDER BY k.ORDINAL_POSITION SEPARATOR ','),128),'E009',
   SUM(IF(JSON_CONTAINS_PATH(p_values,'one',CONCAT('$."',k.COLUMN_NAME,'"')) AND JSON_TYPE(JSON_EXTRACT(p_values,CONCAT('$."',k.COLUMN_NAME,'"'))) <> 'NULL',1,0)),COUNT(*)
  FROM information_schema.KEY_COLUMN_USAGE k JOIN db_integrity_fields f ON f.table_id=v_tid AND f.column_name=k.COLUMN_NAME
  WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME=p_table AND k.REFERENCED_TABLE_SCHEMA=DATABASE()
  GROUP BY k.REFERENCED_TABLE_NAME,k.CONSTRAINT_NAME
  UNION ALL
  SELECT s.TABLE_NAME,s.INDEX_NAME,
   GROUP_CONCAT(CONCAT('p.`',s.COLUMN_NAME,'`=',IF(f.data_type IN ('binary','varbinary'),'UNHEX(',''),
     'JSON_UNQUOTE(JSON_EXTRACT(@bs_check_values,',QUOTE(CONCAT('$."',s.COLUMN_NAME,'"')), '))',IF(f.data_type IN ('binary','varbinary'),')','')) ORDER BY s.SEQ_IN_INDEX SEPARATOR ' AND '),
   MIN(f.field_code),LEFT(GROUP_CONCAT(s.COLUMN_NAME ORDER BY s.SEQ_IN_INDEX SEPARATOR ','),128),'E010',
   SUM(IF(JSON_CONTAINS_PATH(p_values,'one',CONCAT('$."',s.COLUMN_NAME,'"')) AND JSON_TYPE(JSON_EXTRACT(p_values,CONCAT('$."',s.COLUMN_NAME,'"'))) <> 'NULL',1,0)),COUNT(*)
  FROM information_schema.STATISTICS s JOIN db_integrity_fields f ON f.table_id=v_tid AND f.column_name=s.COLUMN_NAME
  WHERE s.TABLE_SCHEMA=DATABASE() AND s.TABLE_NAME=p_table AND s.NON_UNIQUE=0 AND p_operation='insert' AND s.SUB_PART IS NULL
  GROUP BY s.TABLE_NAME,s.INDEX_NAME;
 DECLARE c_checks CURSOR FOR
  SELECT cf.constraint_name,MAX(ck.CHECK_CLAUSE),
   GROUP_CONCAT(CONCAT('CASE WHEN JSON_TYPE(JSON_EXTRACT(@bs_check_values,',QUOTE(CONCAT('$."',f.column_name,'"')), '))=',QUOTE('NULL'),' THEN NULL ELSE ',
   CASE
    WHEN f.data_type='json' THEN CONCAT('JSON_EXTRACT(@bs_check_values,',QUOTE(CONCAT('$."',f.column_name,'"')),')')
    WHEN f.data_type IN ('binary','varbinary','blob','tinyblob','mediumblob','longblob') THEN CONCAT('UNHEX(JSON_UNQUOTE(JSON_EXTRACT(@bs_check_values,',QUOTE(CONCAT('$."',f.column_name,'"')), ')))')
    WHEN f.data_type IN ('tinyint','smallint','mediumint','int','bigint') THEN CONCAT('CAST(CASE JSON_TYPE(JSON_EXTRACT(@bs_check_values,',QUOTE(CONCAT('$."',f.column_name,'"')), ')) WHEN ',QUOTE('BOOLEAN'),' THEN IF(JSON_UNQUOTE(JSON_EXTRACT(@bs_check_values,',QUOTE(CONCAT('$."',f.column_name,'"')), '))=',QUOTE('true'),',1,0) ELSE JSON_UNQUOTE(JSON_EXTRACT(@bs_check_values,',QUOTE(CONCAT('$."',f.column_name,'"')), ')) END AS DECIMAL(65,0))')
    WHEN f.data_type IN ('decimal','numeric') THEN CONCAT('CAST(JSON_UNQUOTE(JSON_EXTRACT(@bs_check_values,',QUOTE(CONCAT('$."',f.column_name,'"')), ')) AS DECIMAL(',f.numeric_precision,',',f.numeric_scale,'))')
    WHEN f.data_type='date' THEN CONCAT('CAST(JSON_UNQUOTE(JSON_EXTRACT(@bs_check_values,',QUOTE(CONCAT('$."',f.column_name,'"')), ')) AS DATE)')
    WHEN f.data_type IN ('datetime','timestamp') THEN CONCAT('CAST(JSON_UNQUOTE(JSON_EXTRACT(@bs_check_values,',QUOTE(CONCAT('$."',f.column_name,'"')), ')) AS DATETIME(6))')
    WHEN c.CHARACTER_SET_NAME IS NOT NULL AND c.COLLATION_NAME IS NOT NULL THEN CONCAT('CONVERT(JSON_UNQUOTE(JSON_EXTRACT(@bs_check_values,',QUOTE(CONCAT('$."',f.column_name,'"')), ')) USING ',c.CHARACTER_SET_NAME,') COLLATE ',c.COLLATION_NAME)
    ELSE CONCAT('JSON_UNQUOTE(JSON_EXTRACT(@bs_check_values,',QUOTE(CONCAT('$."',f.column_name,'"')), '))')
   END,' END AS `',f.column_name,'`') ORDER BY f.field_id SEPARATOR ','),
   MIN(f.field_code),LEFT(GROUP_CONCAT(f.column_name ORDER BY f.field_id SEPARATOR ','),128),
   SUM(IF(JSON_CONTAINS_PATH(p_values,'one',CONCAT('$."',f.column_name,'"')),1,0)),COUNT(*)
  FROM db_integrity_constraint_fields cf JOIN db_integrity_fields f USING(table_id,field_id)
  JOIN information_schema.TABLE_CONSTRAINTS tc ON tc.TABLE_SCHEMA=DATABASE() AND tc.TABLE_NAME=p_table AND tc.CONSTRAINT_NAME=cf.constraint_name AND tc.CONSTRAINT_TYPE='CHECK' AND tc.ENFORCED='YES'
  JOIN information_schema.CHECK_CONSTRAINTS ck ON ck.CONSTRAINT_SCHEMA=tc.CONSTRAINT_SCHEMA AND ck.CONSTRAINT_NAME=tc.CONSTRAINT_NAME
  JOIN information_schema.COLUMNS c ON c.TABLE_SCHEMA=DATABASE() AND c.TABLE_NAME=p_table AND c.COLUMN_NAME=f.column_name
  WHERE cf.table_id=v_tid GROUP BY cf.constraint_name;
 DECLARE CONTINUE HANDLER FOR NOT FOUND SET done=TRUE;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN IF v_old_gc IS NOT NULL THEN SET SESSION group_concat_max_len=v_old_gc; END IF; SET @bs_check_values=NULL; SET @bs_integrity_sql=NULL; SET @bs_integrity_count=NULL; RESIGNAL; END;
 CALL db_diagnostic_reset();
 SELECT MAX(table_id),MAX(table_code) INTO v_tid,v_tcode FROM db_integrity_tables WHERE table_name=p_table;
 IF v_tid IS NULL OR p_operation IS NULL OR p_operation NOT IN ('insert','update') OR p_values IS NULL OR JSON_TYPE(p_values)<>'OBJECT' THEN
   INSERT INTO bs_integrity_findings(severity,error_code,table_name,field_name,detail) VALUES('ERROR',CONCAT(COALESCE(v_tcode,'BS-M024-T000'),'-V000-E002'),COALESCE(p_table,''),'','Unknown table, operation or non-object payload');
   LEAVE proc;
 END IF;
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   INSERT INTO bs_integrity_findings(severity,error_code,table_name,field_name,detail) VALUES('ERROR',CONCAT(v_tcode,'-V000-E001'),p_table,'','Session integrity checks disabled');
 END IF;
 -- Unknown field keys are not echoed (a malformed key may contain private content).
 IF EXISTS(SELECT 1 FROM JSON_TABLE(JSON_KEYS(p_values),'$[*]' COLUMNS(k VARCHAR(1024) PATH '$')) j
 LEFT JOIN db_integrity_fields f ON f.table_id=v_tid AND BINARY f.column_name=BINARY j.k WHERE f.field_id IS NULL) THEN
   INSERT INTO bs_integrity_findings(severity,error_code,table_name,field_name,detail) VALUES('ERROR',CONCAT(v_tcode,'-V000-E002'),p_table,'','Payload contains unregistered field(s)');
 END IF;
 SET v_old_gc=@@SESSION.group_concat_max_len; SET SESSION group_concat_max_len=32768;
 OPEN c_fields;
 field_loop: LOOP
   FETCH c_fields INTO v_col,v_code,v_type,v_coltype,v_max,v_prec,v_scale,v_nullable,v_required,v_generated,v_charset;
   IF done THEN LEAVE field_loop; END IF;
   SET v_err=NULL; SET v_path=CONCAT('$."',v_col,'"');
   IF NOT JSON_CONTAINS_PATH(p_values,'one',v_path) THEN
      IF p_operation='insert' AND v_required THEN SET v_err='E003'; END IF;
   ELSE
      SET v_json=JSON_EXTRACT(p_values,v_path); SET v_kind=JSON_TYPE(v_json); SET v_text=JSON_UNQUOTE(v_json);
      IF v_generated THEN SET v_err='E015';
      ELSEIF v_kind='NULL' THEN IF NOT v_nullable THEN SET v_err='E004'; END IF;
      ELSEIF v_type='json' THEN SET v_err=NULL;
      ELSEIF v_type IN ('char','varchar','tinytext','text','mediumtext','longtext') THEN
         IF v_kind<>'STRING' THEN SET v_err='E005'; ELSEIF v_max IS NOT NULL AND CHAR_LENGTH(v_text)>v_max THEN SET v_err='E006'; END IF;
      ELSEIF v_type IN ('binary','varbinary','blob','tinyblob','mediumblob','longblob') THEN
         IF v_kind<>'STRING' THEN SET v_err='E005'; ELSEIF CHAR_LENGTH(v_text) MOD 2<>0 OR NOT REGEXP_LIKE(v_text,'^[0-9A-Fa-f]*$','c') THEN SET v_err='E008';
         ELSEIF v_max IS NOT NULL AND (CHAR_LENGTH(v_text)/2>v_max OR (v_type='binary' AND CHAR_LENGTH(v_text)/2<>v_max)) THEN SET v_err='E006'; END IF;
      ELSEIF v_type='enum' THEN
         IF v_kind<>'STRING' THEN SET v_err='E005'; ELSEIF LOCATE(CONCAT(CHAR(39),v_text,CHAR(39)),v_coltype)=0 THEN SET v_err='E008'; END IF;
      ELSEIF v_type IN ('tinyint','smallint','mediumint','int','bigint') THEN
         IF v_kind='BOOLEAN' AND v_coltype LIKE 'tinyint(1)%' THEN SET v_err=NULL;
         ELSEIF v_kind NOT IN ('INTEGER','UNSIGNED INTEGER') THEN SET v_err='E005';
         ELSE
           SET v_upper=CASE v_type WHEN 'tinyint' THEN 127 WHEN 'smallint' THEN 32767 WHEN 'mediumint' THEN 8388607 WHEN 'int' THEN 2147483647 ELSE 9223372036854775807 END;
           SET v_min=-v_upper-1;
           IF LOCATE('unsigned',v_coltype)>0 THEN SET v_min=0; SET v_upper=v_upper*2+1; END IF;
           SET v_num=CAST(v_text AS DECIMAL(65,0));
           IF v_num<v_min OR v_num>v_upper THEN SET v_err='E007'; END IF;
         END IF;
      ELSEIF v_type IN ('decimal','numeric') THEN
         IF v_kind NOT IN ('INTEGER','UNSIGNED INTEGER','DOUBLE','DECIMAL') THEN SET v_err='E005';
         ELSEIF NOT REGEXP_LIKE(v_text,'^-?[0-9]+([.][0-9]+)?$','c') THEN SET v_err='E008';
         ELSEIF (LOCATE('unsigned',v_coltype)>0 AND LEFT(v_text,1)='-') OR CHAR_LENGTH(TRIM(LEADING '-' FROM SUBSTRING_INDEX(v_text,'.',1)))>v_prec-v_scale
         OR (LOCATE('.',v_text)>0 AND CHAR_LENGTH(SUBSTRING_INDEX(v_text,'.',-1))>v_scale) THEN SET v_err='E007'; END IF;
      ELSEIF v_type IN ('date','datetime','timestamp') THEN
         IF v_kind<>'STRING' THEN SET v_err='E005';
         ELSEIF (v_type='date' AND NOT REGEXP_LIKE(v_text,'^[0-9]{4}-[0-9]{2}-[0-9]{2}$','c')) OR
         (v_type<>'date' AND NOT REGEXP_LIKE(v_text,'^[0-9]{4}-[0-9]{2}-[0-9]{2}[ T]([01][0-9]|2[0-3]):[0-5][0-9]:[0-5][0-9]([.][0-9]{1,6})?$','c')) THEN SET v_err='E008';
         ELSE
           SET v_year=CAST(SUBSTRING(v_text,1,4) AS UNSIGNED); SET v_month=CAST(SUBSTRING(v_text,6,2) AS UNSIGNED); SET v_day=CAST(SUBSTRING(v_text,9,2) AS UNSIGNED);
           SET v_days=CASE WHEN v_month IN (1,3,5,7,8,10,12) THEN 31 WHEN v_month IN (4,6,9,11) THEN 30 WHEN v_month=2 THEN IF(MOD(v_year,400)=0 OR (MOD(v_year,4)=0 AND MOD(v_year,100)<>0),29,28) ELSE 0 END;
           IF v_year<1000 OR v_day<1 OR v_day>v_days THEN SET v_err='E008'; END IF;
         END IF;
      ELSE
         INSERT INTO bs_integrity_findings(severity,error_code,table_name,field_name,detail) VALUES('WARNING',CONCAT(v_code,'-E014'),p_table,v_col,'Type requires native SQL validation');
      END IF;
   END IF;
   IF v_err IS NULL AND JSON_CONTAINS_PATH(p_values,'one',v_path) AND v_kind='STRING' AND v_charset='ascii' AND LENGTH(v_text)<>CHAR_LENGTH(v_text) THEN SET v_err='E008'; END IF;
   IF v_err IS NOT NULL THEN
      INSERT INTO bs_integrity_findings(severity,error_code,table_name,field_name,detail)
       SELECT 'ERROR',CONCAT(v_code,'-',v_err),p_table,v_col,label_en FROM db_integrity_error_types WHERE error_type=v_err;
   END IF;
 END LOOP;
 CLOSE c_fields;
 IF NOT EXISTS(SELECT 1 FROM bs_integrity_findings WHERE severity='ERROR') THEN
   SET done=FALSE; SET @bs_check_values=p_values;
   OPEN c_refs;
   ref_loop: LOOP
     FETCH c_refs INTO v_from,v_constraint,v_comparison,v_fk_code,v_fk_fields,v_fk_kind,v_supplied,v_members;
     IF done THEN LEAVE ref_loop; END IF;
     IF v_supplied=v_members THEN
       SET @bs_integrity_count=0;
       SET @bs_integrity_sql=CONCAT('SELECT EXISTS(SELECT 1 FROM `',v_from,'` p WHERE ',v_comparison,') INTO @bs_integrity_count');
       PREPARE bs_integrity_stmt FROM @bs_integrity_sql;
       EXECUTE bs_integrity_stmt; DEALLOCATE PREPARE bs_integrity_stmt;
       IF (v_fk_kind='E009' AND @bs_integrity_count=0) OR (v_fk_kind='E010' AND @bs_integrity_count=1) THEN
         INSERT INTO bs_integrity_findings(severity,error_code,table_name,field_name,detail)
           SELECT 'ERROR',CONCAT(f.field_code,'-',v_fk_kind),p_table,f.column_name,CONCAT(v_constraint,': ',label_en)
           FROM db_integrity_constraint_fields cf JOIN db_integrity_fields f USING(table_id,field_id)
           JOIN db_integrity_error_types e ON e.error_type=v_fk_kind
           WHERE cf.table_id=v_tid AND cf.constraint_name=v_constraint;
         IF ROW_COUNT()=0 THEN
           INSERT INTO bs_integrity_findings(severity,error_code,table_name,field_name,detail) VALUES('ERROR',CONCAT(v_fk_code,'-',v_fk_kind),p_table,v_fk_fields,v_constraint);
         END IF;
       END IF;
     ELSEIF p_operation='update' AND v_supplied>0 THEN
       INSERT INTO bs_integrity_findings(severity,error_code,table_name,field_name,detail) VALUES('WARNING',CONCAT(v_fk_code,'-E014'),p_table,v_fk_fields,CONCAT(v_constraint,': partial update requires existing row context'));
     END IF;
   END LOOP;
   CLOSE c_refs;
   -- Evaluate installed CHECK expressions only when every referenced field is supplied.
   -- The SQL clause comes from the registered schema, never from the payload.
   IF NOT EXISTS(SELECT 1 FROM bs_integrity_findings WHERE severity='ERROR') THEN
     SET done=FALSE;
     OPEN c_checks;
     check_loop: LOOP
       FETCH c_checks INTO v_constraint,v_check_clause,v_projection,v_fk_code,v_fk_fields,v_supplied,v_members;
       IF done THEN LEAVE check_loop; END IF;
       IF v_supplied=v_members THEN
         SET @bs_integrity_count=1;
         SET @bs_integrity_sql=CONCAT('SELECT COALESCE((',v_check_clause,'),TRUE) INTO @bs_integrity_count FROM (SELECT ',v_projection,') proposed');
         PREPARE bs_integrity_stmt FROM @bs_integrity_sql;
         EXECUTE bs_integrity_stmt; DEALLOCATE PREPARE bs_integrity_stmt;
         IF @bs_integrity_count=0 THEN
           INSERT INTO bs_integrity_findings(severity,error_code,table_name,field_name,detail)
            SELECT 'ERROR',CONCAT(f.field_code,'-E011'),p_table,f.column_name,CONCAT(v_constraint,': check constraint violation')
            FROM db_integrity_constraint_fields cf JOIN db_integrity_fields f USING(table_id,field_id)
            WHERE cf.table_id=v_tid AND cf.constraint_name=v_constraint;
         END IF;
       ELSEIF p_operation='update' AND v_supplied>0 THEN
         INSERT INTO bs_integrity_findings(severity,error_code,table_name,field_name,detail) VALUES('WARNING',CONCAT(v_fk_code,'-E014'),p_table,v_fk_fields,CONCAT(v_constraint,': partial update requires existing row context'));
       END IF;
     END LOOP;
     CLOSE c_checks;
   END IF;
 
 END IF;
 SET SESSION group_concat_max_len=v_old_gc;
 SET @bs_check_values=NULL; SET @bs_integrity_sql=NULL; SET @bs_integrity_count=NULL;
END//

CREATE PROCEDURE db_validate_candidate(IN p_table VARCHAR(64),IN p_operation VARCHAR(10),IN p_values JSON)
SQL SECURITY DEFINER
BEGIN
 CALL db_candidate_collect(p_table,p_operation,p_values);
 SELECT severity,error_code,table_name,field_name,detail FROM bs_integrity_findings ORDER BY finding_id;
 SELECT IF(EXISTS(SELECT 1 FROM bs_integrity_findings WHERE severity='ERROR'),'FAIL','PASS') AS preflight_status;
 DROP TEMPORARY TABLE bs_integrity_findings;
END//

CREATE PROCEDURE db_assert_candidate(IN p_table VARCHAR(64),IN p_operation VARCHAR(10),IN p_values JSON)
SQL SECURITY DEFINER
BEGIN
 CALL db_candidate_collect(p_table,p_operation,p_values);
 CALL db_abort_on_diagnostics();
END//

-- Decode native MySQL error number and the supplied table/column/constraint context.
-- Multiple field codes are intentional for composite constraints. V000 if no exact field identified.
CREATE PROCEDURE db_resolve_error(IN p_table VARCHAR(64),IN p_column VARCHAR(64),IN p_constraint VARCHAR(64),IN p_errno INT)
SQL SECURITY DEFINER
BEGIN
 DECLARE v_type CHAR(4); DECLARE v_tid SMALLINT UNSIGNED; DECLARE v_tcode VARCHAR(24);
 SET v_type=CASE WHEN p_errno=1364 THEN 'E003' WHEN p_errno=1048 THEN 'E004'
 WHEN p_errno=1406 THEN 'E006' WHEN p_errno=1264 THEN 'E007' WHEN p_errno IN (1292,1366,1265) THEN 'E008'
 WHEN p_errno IN (1451,1452) THEN 'E009' WHEN p_errno=1062 THEN 'E010' WHEN p_errno=3819 THEN 'E011'
 WHEN p_errno=1644 THEN 'E012' ELSE 'E016' END;
 SELECT MAX(table_id),MAX(table_code) INTO v_tid,v_tcode FROM db_integrity_tables WHERE table_name=p_table;
 IF EXISTS(SELECT 1 FROM db_integrity_fields f WHERE f.table_id=v_tid AND (f.column_name=p_column OR EXISTS(SELECT 1 FROM db_integrity_constraint_fields cf WHERE cf.table_id=f.table_id AND cf.field_id=f.field_id AND cf.constraint_name=p_constraint))) THEN
   SELECT CONCAT(f.field_code,'-',v_type) AS error_code,p_table AS table_name,f.column_name AS field_name,f.field_migration AS migration_no,p_errno AS mysql_errno,e.label_de,e.label_en
   FROM db_integrity_fields f JOIN db_integrity_error_types e ON e.error_type=v_type
   WHERE f.table_id=v_tid AND (f.column_name=p_column OR EXISTS(SELECT 1 FROM db_integrity_constraint_fields cf WHERE cf.table_id=f.table_id AND cf.field_id=f.field_id AND cf.constraint_name=p_constraint)) ORDER BY f.field_id;
 ELSE
   SELECT CONCAT(COALESCE(v_tcode,'BS-M024-T000'),'-V000-',v_type) AS error_code,p_table AS table_name,NULL AS field_name,p_errno AS mysql_errno,e.label_de,e.label_en FROM db_integrity_error_types e WHERE e.error_type=v_type;
 END IF;
END//
DELIMITER ;

-- Lightweight session guard on every registered base table, before existing checks.
DELIMITER //
CREATE TRIGGER bs_guard_t001_bi BEFORE INSERT ON organizations FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T001-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t001_bu BEFORE UPDATE ON organizations FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T001-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t001_bd BEFORE DELETE ON organizations FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T001-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t002_bi BEFORE INSERT ON users FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T002-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t002_bu BEFORE UPDATE ON users FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T002-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t002_bd BEFORE DELETE ON users FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T002-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t003_bi BEFORE INSERT ON memberships FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T003-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t003_bu BEFORE UPDATE ON memberships FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T003-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t003_bd BEFORE DELETE ON memberships FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T003-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t004_bi BEFORE INSERT ON clients FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T004-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t004_bu BEFORE UPDATE ON clients FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T004-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t004_bd BEFORE DELETE ON clients FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T004-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t005_bi BEFORE INSERT ON cases FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T005-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t005_bu BEFORE UPDATE ON cases FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T005-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t005_bd BEFORE DELETE ON cases FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T005-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t006_bi BEFORE INSERT ON case_permissions FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T006-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t006_bu BEFORE UPDATE ON case_permissions FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T006-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t006_bd BEFORE DELETE ON case_permissions FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T006-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t007_bi BEFORE INSERT ON case_references FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T007-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t007_bu BEFORE UPDATE ON case_references FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T007-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t007_bd BEFORE DELETE ON case_references FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T007-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t008_bi BEFORE INSERT ON applications FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T008-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t008_bu BEFORE UPDATE ON applications FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T008-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t008_bd BEFORE DELETE ON applications FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T008-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t009_bi BEFORE INSERT ON changes FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T009-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t009_bu BEFORE UPDATE ON changes FOR EACH ROW PRECEDES changes_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T009-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t009_bd BEFORE DELETE ON changes FOR EACH ROW PRECEDES changes_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T009-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t010_bi BEFORE INSERT ON application_versions FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T010-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t010_bu BEFORE UPDATE ON application_versions FOR EACH ROW PRECEDES versions_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T010-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t010_bd BEFORE DELETE ON application_versions FOR EACH ROW PRECEDES versions_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T010-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t011_bi BEFORE INSERT ON imports FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T011-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t011_bu BEFORE UPDATE ON imports FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T011-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t011_bd BEFORE DELETE ON imports FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T011-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t012_bi BEFORE INSERT ON import_items FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T012-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t012_bu BEFORE UPDATE ON import_items FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T012-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t012_bd BEFORE DELETE ON import_items FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T012-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t013_bi BEFORE INSERT ON status_events FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T013-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t013_bu BEFORE UPDATE ON status_events FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T013-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t013_bd BEFORE DELETE ON status_events FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T013-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t014_bi BEFORE INSERT ON documents FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T014-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t014_bu BEFORE UPDATE ON documents FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T014-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t014_bd BEFORE DELETE ON documents FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T014-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t015_bi BEFORE INSERT ON messages FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T015-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t015_bu BEFORE UPDATE ON messages FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T015-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t015_bd BEFORE DELETE ON messages FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T015-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t016_bi BEFORE INSERT ON audit_log FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T016-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t016_bu BEFORE UPDATE ON audit_log FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T016-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t016_bd BEFORE DELETE ON audit_log FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T016-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t017_bi BEFORE INSERT ON labels FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T017-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t017_bu BEFORE UPDATE ON labels FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T017-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t017_bd BEFORE DELETE ON labels FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M001-T017-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t018_bi BEFORE INSERT ON financial_snapshots FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M003-T018-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t018_bu BEFORE UPDATE ON financial_snapshots FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M003-T018-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t018_bd BEFORE DELETE ON financial_snapshots FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M003-T018-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t019_bi BEFORE INSERT ON funds_requests FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M003-T019-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t019_bu BEFORE UPDATE ON funds_requests FOR EACH ROW PRECEDES funds_requests_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M003-T019-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t019_bd BEFORE DELETE ON funds_requests FOR EACH ROW PRECEDES funds_requests_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M003-T019-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t020_bi BEFORE INSERT ON funds_request_events FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M003-T020-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t020_bu BEFORE UPDATE ON funds_request_events FOR EACH ROW PRECEDES funds_request_events_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M003-T020-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t020_bd BEFORE DELETE ON funds_request_events FOR EACH ROW PRECEDES funds_request_events_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M003-T020-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t021_bi BEFORE INSERT ON regions FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M004-T021-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t021_bu BEFORE UPDATE ON regions FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M004-T021-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t021_bd BEFORE DELETE ON regions FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M004-T021-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t022_bi BEFORE INSERT ON client_contacts FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M004-T022-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t022_bu BEFORE UPDATE ON client_contacts FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M004-T022-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t022_bd BEFORE DELETE ON client_contacts FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M004-T022-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t023_bi BEFORE INSERT ON client_addresses FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M004-T023-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t023_bu BEFORE UPDATE ON client_addresses FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M004-T023-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t023_bd BEFORE DELETE ON client_addresses FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M004-T023-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t024_bi BEFORE INSERT ON authorities FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M004-T024-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t024_bu BEFORE UPDATE ON authorities FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M004-T024-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t024_bd BEFORE DELETE ON authorities FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M004-T024-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t025_bi BEFORE INSERT ON authority_regions FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M004-T025-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t025_bu BEFORE UPDATE ON authority_regions FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M004-T025-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t025_bd BEFORE DELETE ON authority_regions FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M004-T025-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t026_bi BEFORE INSERT ON case_authorities FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M004-T026-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t026_bu BEFORE UPDATE ON case_authorities FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M004-T026-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t026_bd BEFORE DELETE ON case_authorities FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M004-T026-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t027_bi BEFORE INSERT ON application_authorities FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M004-T027-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t027_bu BEFORE UPDATE ON application_authorities FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M004-T027-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t027_bd BEFORE DELETE ON application_authorities FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M004-T027-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t028_bi BEFORE INSERT ON institution_types FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M005-T028-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t028_bu BEFORE UPDATE ON institution_types FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M005-T028-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t028_bd BEFORE DELETE ON institution_types FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M005-T028-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t029_bi BEFORE INSERT ON institution_field_definitions FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M005-T029-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t029_bu BEFORE UPDATE ON institution_field_definitions FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M005-T029-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t029_bd BEFORE DELETE ON institution_field_definitions FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M005-T029-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t030_bi BEFORE INSERT ON institution_field_options FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M005-T030-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t030_bu BEFORE UPDATE ON institution_field_options FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M005-T030-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t030_bd BEFORE DELETE ON institution_field_options FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M005-T030-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t031_bi BEFORE INSERT ON institution_field_values FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M005-T031-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t031_bu BEFORE UPDATE ON institution_field_values FOR EACH ROW PRECEDES institution_values_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M005-T031-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t031_bd BEFORE DELETE ON institution_field_values FOR EACH ROW PRECEDES institution_values_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M005-T031-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t032_bi BEFORE INSERT ON guardianship_scope_types FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M006-T032-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t032_bu BEFORE UPDATE ON guardianship_scope_types FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M006-T032-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t032_bd BEFORE DELETE ON guardianship_scope_types FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M006-T032-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t033_bi BEFORE INSERT ON module_catalog FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M006-T033-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t033_bu BEFORE UPDATE ON module_catalog FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M006-T033-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t033_bd BEFORE DELETE ON module_catalog FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M006-T033-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t034_bi BEFORE INSERT ON court_order_revisions FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M006-T034-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t034_bu BEFORE UPDATE ON court_order_revisions FOR EACH ROW PRECEDES order_rev_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M006-T034-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t034_bd BEFORE DELETE ON court_order_revisions FOR EACH ROW PRECEDES order_rev_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M006-T034-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t035_bi BEFORE INSERT ON court_order_scopes FOR EACH ROW PRECEDES order_scope_before_insert
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M006-T035-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t035_bu BEFORE UPDATE ON court_order_scopes FOR EACH ROW PRECEDES order_scope_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M006-T035-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t035_bd BEFORE DELETE ON court_order_scopes FOR EACH ROW PRECEDES order_scope_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M006-T035-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t036_bi BEFORE INSERT ON court_order_verifications FOR EACH ROW PRECEDES order_verify_before_insert
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M006-T036-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t036_bu BEFORE UPDATE ON court_order_verifications FOR EACH ROW PRECEDES order_verify_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M006-T036-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t036_bd BEFORE DELETE ON court_order_verifications FOR EACH ROW PRECEDES order_verify_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M006-T036-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t037_bi BEFORE INSERT ON client_support_profiles FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M006-T037-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t037_bu BEFORE UPDATE ON client_support_profiles FOR EACH ROW PRECEDES support_profile_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M006-T037-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t037_bd BEFORE DELETE ON client_support_profiles FOR EACH ROW PRECEDES support_profile_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M006-T037-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t038_bi BEFORE INSERT ON client_module_events FOR EACH ROW PRECEDES module_event_before_insert
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M006-T038-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t038_bu BEFORE UPDATE ON client_module_events FOR EACH ROW PRECEDES module_event_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M006-T038-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t038_bd BEFORE DELETE ON client_module_events FOR EACH ROW PRECEDES module_event_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M006-T038-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t039_bi BEFORE INSERT ON form_families FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M007-T039-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t039_bu BEFORE UPDATE ON form_families FOR EACH ROW PRECEDES form_family_period_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M007-T039-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t039_bd BEFORE DELETE ON form_families FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M007-T039-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t040_bi BEFORE INSERT ON form_data_fields FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M007-T040-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t040_bu BEFORE UPDATE ON form_data_fields FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M007-T040-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t040_bd BEFORE DELETE ON form_data_fields FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M007-T040-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t041_bi BEFORE INSERT ON form_template_versions FOR EACH ROW PRECEDES form_template_period_insert
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M007-T041-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t041_bu BEFORE UPDATE ON form_template_versions FOR EACH ROW PRECEDES form_version_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M007-T041-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t041_bd BEFORE DELETE ON form_template_versions FOR EACH ROW PRECEDES form_version_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M007-T041-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t042_bi BEFORE INSERT ON form_template_fields FOR EACH ROW PRECEDES form_mapping_insert
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M007-T042-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t042_bu BEFORE UPDATE ON form_template_fields FOR EACH ROW PRECEDES form_mapping_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M007-T042-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t042_bd BEFORE DELETE ON form_template_fields FOR EACH ROW PRECEDES form_mapping_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M007-T042-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t043_bi BEFORE INSERT ON form_template_approvals FOR EACH ROW PRECEDES form_template_approve
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M007-T043-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t043_bu BEFORE UPDATE ON form_template_approvals FOR EACH ROW PRECEDES form_approval_withdraw
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M007-T043-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t043_bd BEFORE DELETE ON form_template_approvals FOR EACH ROW PRECEDES form_approval_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M007-T043-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t044_bi BEFORE INSERT ON form_fill_revisions FOR EACH ROW PRECEDES form_fill_approved
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M007-T044-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t044_bu BEFORE UPDATE ON form_fill_revisions FOR EACH ROW PRECEDES form_fill_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M007-T044-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t044_bd BEFORE DELETE ON form_fill_revisions FOR EACH ROW PRECEDES form_fill_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M007-T044-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t045_bi BEFORE INSERT ON form_outputs FOR EACH ROW PRECEDES form_output_approved
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M007-T045-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t045_bu BEFORE UPDATE ON form_outputs FOR EACH ROW PRECEDES form_output_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M007-T045-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t045_bd BEFORE DELETE ON form_outputs FOR EACH ROW PRECEDES form_output_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M007-T045-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t046_bi BEFORE INSERT ON form_domains FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M008-T046-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t046_bu BEFORE UPDATE ON form_domains FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M008-T046-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t046_bd BEFORE DELETE ON form_domains FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M008-T046-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t047_bi BEFORE INSERT ON legal_basis_catalog FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M008-T047-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t047_bu BEFORE UPDATE ON legal_basis_catalog FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M008-T047-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t047_bd BEFORE DELETE ON legal_basis_catalog FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M008-T047-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t048_bi BEFORE INSERT ON form_family_domains FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M008-T048-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t048_bu BEFORE UPDATE ON form_family_domains FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M008-T048-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t048_bd BEFORE DELETE ON form_family_domains FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M008-T048-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t049_bi BEFORE INSERT ON form_family_legal_bases FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M008-T049-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t049_bu BEFORE UPDATE ON form_family_legal_bases FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M008-T049-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t049_bd BEFORE DELETE ON form_family_legal_bases FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M008-T049-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t050_bi BEFORE INSERT ON form_family_institution_types FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M008-T050-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t050_bu BEFORE UPDATE ON form_family_institution_types FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M008-T050-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t050_bd BEFORE DELETE ON form_family_institution_types FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M008-T050-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t051_bi BEFORE INSERT ON form_catalog_sources FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M008-T051-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t051_bu BEFORE UPDATE ON form_catalog_sources FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M008-T051-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t051_bd BEFORE DELETE ON form_catalog_sources FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M008-T051-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t052_bi BEFORE INSERT ON form_reuse_policies FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M010-T052-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t052_bu BEFORE UPDATE ON form_reuse_policies FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M010-T052-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t052_bd BEFORE DELETE ON form_reuse_policies FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M010-T052-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t053_bi BEFORE INSERT ON client_fact_series FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M010-T053-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t053_bu BEFORE UPDATE ON client_fact_series FOR EACH ROW PRECEDES fact_series_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M010-T053-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t053_bd BEFORE DELETE ON client_fact_series FOR EACH ROW PRECEDES fact_series_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M010-T053-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t054_bi BEFORE INSERT ON client_fact_revisions FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M010-T054-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t054_bu BEFORE UPDATE ON client_fact_revisions FOR EACH ROW PRECEDES fact_revision_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M010-T054-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t054_bd BEFORE DELETE ON client_fact_revisions FOR EACH ROW PRECEDES fact_revision_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M010-T054-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t055_bi BEFORE INSERT ON client_network_role_types FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T055-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t055_bu BEFORE UPDATE ON client_network_role_types FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T055-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t055_bd BEFORE DELETE ON client_network_role_types FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T055-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t056_bi BEFORE INSERT ON employment_status_types FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T056-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t056_bu BEFORE UPDATE ON employment_status_types FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T056-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t056_bd BEFORE DELETE ON employment_status_types FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T056-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t057_bi BEFORE INSERT ON benefit_programs FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T057-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t057_bu BEFORE UPDATE ON benefit_programs FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T057-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t057_bd BEFORE DELETE ON benefit_programs FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T057-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t058_bi BEFORE INSERT ON disability_mark_types FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T058-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t058_bu BEFORE UPDATE ON disability_mark_types FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T058-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t058_bd BEFORE DELETE ON disability_mark_types FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T058-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t059_bi BEFORE INSERT ON client_network_versions FOR EACH ROW PRECEDES network_profile_before_insert
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T059-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t059_bu BEFORE UPDATE ON client_network_versions FOR EACH ROW PRECEDES network_profile_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T059-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t059_bd BEFORE DELETE ON client_network_versions FOR EACH ROW PRECEDES network_profile_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T059-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t060_bi BEFORE INSERT ON client_employment_versions FOR EACH ROW PRECEDES employment_profile_before_insert
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T060-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t060_bu BEFORE UPDATE ON client_employment_versions FOR EACH ROW PRECEDES employment_profile_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T060-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t060_bd BEFORE DELETE ON client_employment_versions FOR EACH ROW PRECEDES employment_profile_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T060-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t061_bi BEFORE INSERT ON client_benefit_versions FOR EACH ROW PRECEDES benefit_profile_before_insert
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T061-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t061_bu BEFORE UPDATE ON client_benefit_versions FOR EACH ROW PRECEDES benefit_profile_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T061-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t061_bd BEFORE DELETE ON client_benefit_versions FOR EACH ROW PRECEDES benefit_profile_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T061-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t062_bi BEFORE INSERT ON client_health_condition_versions FOR EACH ROW PRECEDES condition_profile_before_insert
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T062-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t062_bu BEFORE UPDATE ON client_health_condition_versions FOR EACH ROW PRECEDES condition_profile_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T062-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t062_bd BEFORE DELETE ON client_health_condition_versions FOR EACH ROW PRECEDES condition_profile_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T062-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t063_bi BEFORE INSERT ON client_disability_decision_versions FOR EACH ROW PRECEDES disability_profile_before_insert
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T063-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t063_bu BEFORE UPDATE ON client_disability_decision_versions FOR EACH ROW PRECEDES disability_profile_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T063-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t063_bd BEFORE DELETE ON client_disability_decision_versions FOR EACH ROW PRECEDES disability_profile_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T063-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t064_bi BEFORE INSERT ON client_disability_decision_marks FOR EACH ROW PRECEDES marks_profile_before_insert
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T064-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t064_bu BEFORE UPDATE ON client_disability_decision_marks FOR EACH ROW PRECEDES marks_profile_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T064-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t064_bd BEFORE DELETE ON client_disability_decision_marks FOR EACH ROW PRECEDES marks_profile_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T064-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t065_bi BEFORE INSERT ON client_care_grade_versions FOR EACH ROW PRECEDES caregrade_profile_before_insert
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T065-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t065_bu BEFORE UPDATE ON client_care_grade_versions FOR EACH ROW PRECEDES caregrade_profile_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T065-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t065_bd BEFORE DELETE ON client_care_grade_versions FOR EACH ROW PRECEDES caregrade_profile_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T065-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t066_bi BEFORE INSERT ON client_household_member_versions FOR EACH ROW PRECEDES household_profile_before_insert
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T066-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t066_bu BEFORE UPDATE ON client_household_member_versions FOR EACH ROW PRECEDES household_profile_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T066-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t066_bd BEFORE DELETE ON client_household_member_versions FOR EACH ROW PRECEDES household_profile_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T066-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t067_bi BEFORE INSERT ON case_work_item_versions FOR EACH ROW PRECEDES workitem_profile_before_insert
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T067-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t067_bu BEFORE UPDATE ON case_work_item_versions FOR EACH ROW PRECEDES workitem_profile_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T067-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t067_bd BEFORE DELETE ON case_work_item_versions FOR EACH ROW PRECEDES workitem_profile_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T067-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t068_bi BEFORE INSERT ON case_correspondence_versions FOR EACH ROW PRECEDES correspondence_profile_before_insert
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T068-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t068_bu BEFORE UPDATE ON case_correspondence_versions FOR EACH ROW PRECEDES correspondence_profile_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T068-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t068_bd BEFORE DELETE ON case_correspondence_versions FOR EACH ROW PRECEDES correspondence_profile_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T068-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t069_bi BEFORE INSERT ON client_contract_versions FOR EACH ROW PRECEDES contract_profile_before_insert
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T069-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t069_bu BEFORE UPDATE ON client_contract_versions FOR EACH ROW PRECEDES contract_profile_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T069-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t069_bd BEFORE DELETE ON client_contract_versions FOR EACH ROW PRECEDES contract_profile_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T069-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t070_bi BEFORE INSERT ON client_financial_accounts FOR EACH ROW PRECEDES account_profile_before_insert
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T070-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t070_bu BEFORE UPDATE ON client_financial_accounts FOR EACH ROW PRECEDES account_profile_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T070-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t070_bd BEFORE DELETE ON client_financial_accounts FOR EACH ROW PRECEDES account_profile_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T070-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t071_bi BEFORE INSERT ON client_ledger_entries FOR EACH ROW PRECEDES ledger_profile_before_insert
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T071-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t071_bu BEFORE UPDATE ON client_ledger_entries FOR EACH ROW PRECEDES ledger_profile_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T071-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t071_bd BEFORE DELETE ON client_ledger_entries FOR EACH ROW PRECEDES ledger_profile_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T071-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t072_bi BEFORE INSERT ON client_financial_position_versions FOR EACH ROW PRECEDES position_profile_before_insert
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T072-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t072_bu BEFORE UPDATE ON client_financial_position_versions FOR EACH ROW PRECEDES position_profile_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T072-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t072_bd BEFORE DELETE ON client_financial_position_versions FOR EACH ROW PRECEDES position_profile_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M011-T072-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t073_bi BEFORE INSERT ON intake_question_catalog FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M012-T073-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t073_bu BEFORE UPDATE ON intake_question_catalog FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M012-T073-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t073_bd BEFORE DELETE ON intake_question_catalog FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M012-T073-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t074_bi BEFORE INSERT ON court_extraction_candidates FOR EACH ROW PRECEDES extraction_intake_insert
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M012-T074-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t074_bu BEFORE UPDATE ON court_extraction_candidates FOR EACH ROW PRECEDES extraction_intake_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M012-T074-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t074_bd BEFORE DELETE ON court_extraction_candidates FOR EACH ROW PRECEDES extraction_intake_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M012-T074-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t075_bi BEFORE INSERT ON case_intake_question_versions FOR EACH ROW PRECEDES question_intake_insert
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M012-T075-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t075_bu BEFORE UPDATE ON case_intake_question_versions FOR EACH ROW PRECEDES question_intake_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M012-T075-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t075_bd BEFORE DELETE ON case_intake_question_versions FOR EACH ROW PRECEDES question_intake_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M012-T075-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t076_bi BEFORE INSERT ON case_guardian_notice_versions FOR EACH ROW PRECEDES notice_intake_insert
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M012-T076-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t076_bu BEFORE UPDATE ON case_guardian_notice_versions FOR EACH ROW PRECEDES notice_intake_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M012-T076-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t076_bd BEFORE DELETE ON case_guardian_notice_versions FOR EACH ROW PRECEDES notice_intake_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M012-T076-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t077_bi BEFORE INSERT ON privacy_notice_records FOR EACH ROW PRECEDES privacy_notice_insert
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M013-T077-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t077_bu BEFORE UPDATE ON privacy_notice_records FOR EACH ROW PRECEDES privacy_notice_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M013-T077-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t077_bd BEFORE DELETE ON privacy_notice_records FOR EACH ROW PRECEDES privacy_notice_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M013-T077-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t078_bi BEFORE INSERT ON disclosure_review_versions FOR EACH ROW PRECEDES disclosure_review_insert
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M013-T078-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t078_bu BEFORE UPDATE ON disclosure_review_versions FOR EACH ROW PRECEDES disclosure_review_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M013-T078-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t078_bd BEFORE DELETE ON disclosure_review_versions FOR EACH ROW PRECEDES disclosure_review_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M013-T078-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t079_bi BEFORE INSERT ON insurance_type_catalog FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M013-T079-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t079_bu BEFORE UPDATE ON insurance_type_catalog FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M013-T079-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t079_bd BEFORE DELETE ON insurance_type_catalog FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M013-T079-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t080_bi BEFORE INSERT ON insurance_contract_details FOR EACH ROW PRECEDES insurance_details_insert
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M013-T080-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t080_bu BEFORE UPDATE ON insurance_contract_details FOR EACH ROW PRECEDES insurance_details_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M013-T080-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t080_bd BEFORE DELETE ON insurance_contract_details FOR EACH ROW PRECEDES insurance_details_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M013-T080-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t081_bi BEFORE INSERT ON form_transfer_events FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M013-T081-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t081_bu BEFORE UPDATE ON form_transfer_events FOR EACH ROW PRECEDES transfer_event_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M013-T081-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t081_bd BEFORE DELETE ON form_transfer_events FOR EACH ROW PRECEDES transfer_event_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M013-T081-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t082_bi BEFORE INSERT ON case_logical_addresses FOR EACH ROW PRECEDES logical_case_before_insert
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M014-T082-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t082_bu BEFORE UPDATE ON case_logical_addresses FOR EACH ROW PRECEDES logical_case_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M014-T082-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t082_bd BEFORE DELETE ON case_logical_addresses FOR EACH ROW PRECEDES logical_case_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M014-T082-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t083_bi BEFORE INSERT ON qr_data_targets FOR EACH ROW PRECEDES qr_target_before_insert
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M014-T083-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t083_bu BEFORE UPDATE ON qr_data_targets FOR EACH ROW PRECEDES qr_target_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M014-T083-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t083_bd BEFORE DELETE ON qr_data_targets FOR EACH ROW PRECEDES qr_target_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M014-T083-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t084_bi BEFORE INSERT ON qr_access_links FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M014-T084-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t084_bu BEFORE UPDATE ON qr_access_links FOR EACH ROW PRECEDES qr_link_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M014-T084-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t084_bd BEFORE DELETE ON qr_access_links FOR EACH ROW PRECEDES qr_link_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M014-T084-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t085_bi BEFORE INSERT ON qr_link_revocations FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M014-T085-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t085_bu BEFORE UPDATE ON qr_link_revocations FOR EACH ROW PRECEDES qr_revoke_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M014-T085-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t085_bd BEFORE DELETE ON qr_link_revocations FOR EACH ROW PRECEDES qr_revoke_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M014-T085-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t086_bi BEFORE INSERT ON qr_access_events FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M014-T086-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t086_bu BEFORE UPDATE ON qr_access_events FOR EACH ROW PRECEDES qr_event_no_update
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M014-T086-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t086_bd BEFORE DELETE ON qr_access_events FOR EACH ROW PRECEDES qr_event_no_delete
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M014-T086-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t087_bi BEFORE INSERT ON supported_locales FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M015-T087-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t087_bu BEFORE UPDATE ON supported_locales FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M015-T087-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t087_bd BEFORE DELETE ON supported_locales FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M015-T087-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t088_bi BEFORE INSERT ON practice_office_permissions FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M016-T088-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t088_bu BEFORE UPDATE ON practice_office_permissions FOR EACH ROW PRECEDES bp_practice_office_permissions_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M016-T088-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t088_bd BEFORE DELETE ON practice_office_permissions FOR EACH ROW PRECEDES bp_practice_office_permissions_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M016-T088-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t089_bi BEFORE INSERT ON practice_office_permission_revocations FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M016-T089-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t089_bu BEFORE UPDATE ON practice_office_permission_revocations FOR EACH ROW PRECEDES bp_practice_office_permission_revocations_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M016-T089-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t089_bd BEFORE DELETE ON practice_office_permission_revocations FOR EACH ROW PRECEDES bp_practice_office_permission_revocations_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M016-T089-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t090_bi BEFORE INSERT ON initiative_types FOR EACH ROW PRECEDES bp_initiative_types_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M016-T090-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t090_bu BEFORE UPDATE ON initiative_types FOR EACH ROW PRECEDES bp_initiative_types_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M016-T090-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t090_bd BEFORE DELETE ON initiative_types FOR EACH ROW PRECEDES bp_initiative_types_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M016-T090-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t091_bi BEFORE INSERT ON initiative_type_versions FOR EACH ROW PRECEDES bp_initiative_type_versions_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M016-T091-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t091_bu BEFORE UPDATE ON initiative_type_versions FOR EACH ROW PRECEDES bp_initiative_type_versions_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M016-T091-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t091_bd BEFORE DELETE ON initiative_type_versions FOR EACH ROW PRECEDES bp_initiative_type_versions_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M016-T091-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t092_bi BEFORE INSERT ON initiative_field_definitions FOR EACH ROW PRECEDES bp_initiative_field_definitions_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M016-T092-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t092_bu BEFORE UPDATE ON initiative_field_definitions FOR EACH ROW PRECEDES bp_initiative_field_definitions_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M016-T092-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t092_bd BEFORE DELETE ON initiative_field_definitions FOR EACH ROW PRECEDES bp_initiative_field_definitions_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M016-T092-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t093_bi BEFORE INSERT ON initiatives FOR EACH ROW PRECEDES bp_initiatives_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M016-T093-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t093_bu BEFORE UPDATE ON initiatives FOR EACH ROW PRECEDES bp_initiatives_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M016-T093-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t093_bd BEFORE DELETE ON initiatives FOR EACH ROW PRECEDES bp_initiatives_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M016-T093-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t094_bi BEFORE INSERT ON initiative_revisions FOR EACH ROW PRECEDES bp_initiative_revisions_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M016-T094-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t094_bu BEFORE UPDATE ON initiative_revisions FOR EACH ROW PRECEDES bp_initiative_revisions_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M016-T094-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t094_bd BEFORE DELETE ON initiative_revisions FOR EACH ROW PRECEDES bp_initiative_revisions_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M016-T094-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t095_bi BEFORE INSERT ON initiative_field_values FOR EACH ROW PRECEDES bp_initiative_field_values_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M016-T095-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t095_bu BEFORE UPDATE ON initiative_field_values FOR EACH ROW PRECEDES bp_initiative_field_values_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M016-T095-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t095_bd BEFORE DELETE ON initiative_field_values FOR EACH ROW PRECEDES bp_initiative_field_values_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M016-T095-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t096_bi BEFORE INSERT ON initiative_party_assignments FOR EACH ROW PRECEDES bp_initiative_party_assignments_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M017-T096-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t096_bu BEFORE UPDATE ON initiative_party_assignments FOR EACH ROW PRECEDES bp_initiative_party_assignments_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M017-T096-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t096_bd BEFORE DELETE ON initiative_party_assignments FOR EACH ROW PRECEDES bp_initiative_party_assignments_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M017-T096-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t097_bi BEFORE INSERT ON initiative_application_links FOR EACH ROW PRECEDES bp_initiative_application_links_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M017-T097-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t097_bu BEFORE UPDATE ON initiative_application_links FOR EACH ROW PRECEDES bp_initiative_application_links_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M017-T097-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t097_bd BEFORE DELETE ON initiative_application_links FOR EACH ROW PRECEDES bp_initiative_application_links_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M017-T097-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t098_bi BEFORE INSERT ON initiative_document_links FOR EACH ROW PRECEDES bp_initiative_document_links_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M017-T098-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t098_bu BEFORE UPDATE ON initiative_document_links FOR EACH ROW PRECEDES bp_initiative_document_links_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M017-T098-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t098_bd BEFORE DELETE ON initiative_document_links FOR EACH ROW PRECEDES bp_initiative_document_links_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M017-T098-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t099_bi BEFORE INSERT ON initiative_work_item_links FOR EACH ROW PRECEDES bp_initiative_work_item_links_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M017-T099-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t099_bu BEFORE UPDATE ON initiative_work_item_links FOR EACH ROW PRECEDES bp_initiative_work_item_links_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M017-T099-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t099_bd BEFORE DELETE ON initiative_work_item_links FOR EACH ROW PRECEDES bp_initiative_work_item_links_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M017-T099-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t100_bi BEFORE INSERT ON initiative_correspondence_links FOR EACH ROW PRECEDES bp_initiative_correspondence_links_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M017-T100-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t100_bu BEFORE UPDATE ON initiative_correspondence_links FOR EACH ROW PRECEDES bp_initiative_correspondence_links_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M017-T100-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t100_bd BEFORE DELETE ON initiative_correspondence_links FOR EACH ROW PRECEDES bp_initiative_correspondence_links_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M017-T100-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t101_bi BEFORE INSERT ON initiative_benefit_links FOR EACH ROW PRECEDES bp_initiative_benefit_links_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M017-T101-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t101_bu BEFORE UPDATE ON initiative_benefit_links FOR EACH ROW PRECEDES bp_initiative_benefit_links_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M017-T101-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t101_bd BEFORE DELETE ON initiative_benefit_links FOR EACH ROW PRECEDES bp_initiative_benefit_links_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M017-T101-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t102_bi BEFORE INSERT ON initiative_contract_links FOR EACH ROW PRECEDES bp_initiative_contract_links_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M017-T102-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t102_bu BEFORE UPDATE ON initiative_contract_links FOR EACH ROW PRECEDES bp_initiative_contract_links_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M017-T102-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t102_bd BEFORE DELETE ON initiative_contract_links FOR EACH ROW PRECEDES bp_initiative_contract_links_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M017-T102-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t103_bi BEFORE INSERT ON initiative_position_links FOR EACH ROW PRECEDES bp_initiative_position_links_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M017-T103-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t103_bu BEFORE UPDATE ON initiative_position_links FOR EACH ROW PRECEDES bp_initiative_position_links_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M017-T103-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t103_bd BEFORE DELETE ON initiative_position_links FOR EACH ROW PRECEDES bp_initiative_position_links_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M017-T103-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t104_bi BEFORE INSERT ON initiative_dependencies FOR EACH ROW PRECEDES bp_initiative_dependencies_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M017-T104-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t104_bu BEFORE UPDATE ON initiative_dependencies FOR EACH ROW PRECEDES bp_initiative_dependencies_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M017-T104-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t104_bd BEFORE DELETE ON initiative_dependencies FOR EACH ROW PRECEDES bp_initiative_dependencies_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M017-T104-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t105_bi BEFORE INSERT ON office_intake_items FOR EACH ROW PRECEDES bp_office_intake_items_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M018-T105-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t105_bu BEFORE UPDATE ON office_intake_items FOR EACH ROW PRECEDES bp_office_intake_items_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M018-T105-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t105_bd BEFORE DELETE ON office_intake_items FOR EACH ROW PRECEDES bp_office_intake_items_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M018-T105-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t106_bi BEFORE INSERT ON office_intake_events FOR EACH ROW PRECEDES bp_office_intake_events_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M018-T106-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t106_bu BEFORE UPDATE ON office_intake_events FOR EACH ROW PRECEDES bp_office_intake_events_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M018-T106-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t106_bd BEFORE DELETE ON office_intake_events FOR EACH ROW PRECEDES bp_office_intake_events_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M018-T106-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t107_bi BEFORE INSERT ON practice_work_item_details FOR EACH ROW PRECEDES bp_practice_work_item_details_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M018-T107-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t107_bu BEFORE UPDATE ON practice_work_item_details FOR EACH ROW PRECEDES bp_practice_work_item_details_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M018-T107-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t107_bd BEFORE DELETE ON practice_work_item_details FOR EACH ROW PRECEDES bp_practice_work_item_details_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M018-T107-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t108_bi BEFORE INSERT ON practice_evidence_requirements FOR EACH ROW PRECEDES bp_practice_evidence_requirements_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M018-T108-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t108_bu BEFORE UPDATE ON practice_evidence_requirements FOR EACH ROW PRECEDES bp_practice_evidence_requirements_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M018-T108-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t108_bd BEFORE DELETE ON practice_evidence_requirements FOR EACH ROW PRECEDES bp_practice_evidence_requirements_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M018-T108-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t109_bi BEFORE INSERT ON practice_evidence_document_links FOR EACH ROW PRECEDES bp_practice_evidence_document_links_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M018-T109-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t109_bu BEFORE UPDATE ON practice_evidence_document_links FOR EACH ROW PRECEDES bp_practice_evidence_document_links_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M018-T109-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t109_bd BEFORE DELETE ON practice_evidence_document_links FOR EACH ROW PRECEDES bp_practice_evidence_document_links_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M018-T109-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t110_bi BEFORE INSERT ON practice_workflow_versions FOR EACH ROW PRECEDES bp_practice_workflow_versions_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M018-T110-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t110_bu BEFORE UPDATE ON practice_workflow_versions FOR EACH ROW PRECEDES bp_practice_workflow_versions_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M018-T110-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t110_bd BEFORE DELETE ON practice_workflow_versions FOR EACH ROW PRECEDES bp_practice_workflow_versions_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M018-T110-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t111_bi BEFORE INSERT ON practice_case_events FOR EACH ROW PRECEDES bp_practice_case_events_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M018-T111-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t111_bu BEFORE UPDATE ON practice_case_events FOR EACH ROW PRECEDES bp_practice_case_events_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M018-T111-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t111_bd BEFORE DELETE ON practice_case_events FOR EACH ROW PRECEDES bp_practice_case_events_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M018-T111-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t112_bi BEFORE INSERT ON practice_workflow_suggestions FOR EACH ROW PRECEDES bp_practice_workflow_suggestions_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M018-T112-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t112_bu BEFORE UPDATE ON practice_workflow_suggestions FOR EACH ROW PRECEDES bp_practice_workflow_suggestions_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M018-T112-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t112_bd BEFORE DELETE ON practice_workflow_suggestions FOR EACH ROW PRECEDES bp_practice_workflow_suggestions_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M018-T112-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t113_bi BEFORE INSERT ON practice_suggestion_decisions FOR EACH ROW PRECEDES bp_practice_suggestion_decisions_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M018-T113-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t113_bu BEFORE UPDATE ON practice_suggestion_decisions FOR EACH ROW PRECEDES bp_practice_suggestion_decisions_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M018-T113-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t113_bd BEFORE DELETE ON practice_suggestion_decisions FOR EACH ROW PRECEDES bp_practice_suggestion_decisions_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M018-T113-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t114_bi BEFORE INSERT ON practice_correspondence_context FOR EACH ROW PRECEDES bp_practice_correspondence_context_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M018-T114-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t114_bu BEFORE UPDATE ON practice_correspondence_context FOR EACH ROW PRECEDES bp_practice_correspondence_context_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M018-T114-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t114_bd BEFORE DELETE ON practice_correspondence_context FOR EACH ROW PRECEDES bp_practice_correspondence_context_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M018-T114-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t115_bi BEFORE INSERT ON practice_dispatch_events FOR EACH ROW PRECEDES bp_practice_dispatch_events_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M018-T115-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t115_bu BEFORE UPDATE ON practice_dispatch_events FOR EACH ROW PRECEDES bp_practice_dispatch_events_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M018-T115-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t115_bd BEFORE DELETE ON practice_dispatch_events FOR EACH ROW PRECEDES bp_practice_dispatch_events_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M018-T115-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t116_bi BEFORE INSERT ON practice_emergency_contacts FOR EACH ROW PRECEDES bp_practice_emergency_contacts_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M019-T116-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t116_bu BEFORE UPDATE ON practice_emergency_contacts FOR EACH ROW PRECEDES bp_practice_emergency_contacts_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M019-T116-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t116_bd BEFORE DELETE ON practice_emergency_contacts FOR EACH ROW PRECEDES bp_practice_emergency_contacts_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M019-T116-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t117_bi BEFORE INSERT ON practice_guardian_substitutions FOR EACH ROW PRECEDES bp_practice_guardian_substitutions_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M019-T117-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t117_bu BEFORE UPDATE ON practice_guardian_substitutions FOR EACH ROW PRECEDES bp_practice_guardian_substitutions_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M019-T117-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t117_bd BEFORE DELETE ON practice_guardian_substitutions FOR EACH ROW PRECEDES bp_practice_guardian_substitutions_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M019-T117-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t118_bi BEFORE INSERT ON practice_report_periods FOR EACH ROW PRECEDES bp_practice_report_periods_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M019-T118-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t118_bu BEFORE UPDATE ON practice_report_periods FOR EACH ROW PRECEDES bp_practice_report_periods_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M019-T118-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t118_bd BEFORE DELETE ON practice_report_periods FOR EACH ROW PRECEDES bp_practice_report_periods_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M019-T118-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t119_bi BEFORE INSERT ON practice_medication_versions FOR EACH ROW PRECEDES bp_practice_medication_versions_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M019-T119-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t119_bu BEFORE UPDATE ON practice_medication_versions FOR EACH ROW PRECEDES bp_practice_medication_versions_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M019-T119-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t119_bd BEFORE DELETE ON practice_medication_versions FOR EACH ROW PRECEDES bp_practice_medication_versions_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M019-T119-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t120_bi BEFORE INSERT ON practice_aid_versions FOR EACH ROW PRECEDES bp_practice_aid_versions_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M019-T120-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t120_bu BEFORE UPDATE ON practice_aid_versions FOR EACH ROW PRECEDES bp_practice_aid_versions_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M019-T120-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t120_bd BEFORE DELETE ON practice_aid_versions FOR EACH ROW PRECEDES bp_practice_aid_versions_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M019-T120-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t121_bi BEFORE INSERT ON practice_visit_policies FOR EACH ROW PRECEDES bp_practice_visit_policies_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M019-T121-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t121_bu BEFORE UPDATE ON practice_visit_policies FOR EACH ROW PRECEDES bp_practice_visit_policies_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M019-T121-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t121_bd BEFORE DELETE ON practice_visit_policies FOR EACH ROW PRECEDES bp_practice_visit_policies_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M019-T121-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t122_bi BEFORE INSERT ON practice_visit_events FOR EACH ROW PRECEDES bp_practice_visit_events_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M019-T122-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t122_bu BEFORE UPDATE ON practice_visit_events FOR EACH ROW PRECEDES bp_practice_visit_events_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M019-T122-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t122_bd BEFORE DELETE ON practice_visit_events FOR EACH ROW PRECEDES bp_practice_visit_events_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M019-T122-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t123_bi BEFORE INSERT ON practice_account_management FOR EACH ROW PRECEDES bp_practice_account_management_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M020-T123-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t123_bu BEFORE UPDATE ON practice_account_management FOR EACH ROW PRECEDES bp_practice_account_management_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M020-T123-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t123_bd BEFORE DELETE ON practice_account_management FOR EACH ROW PRECEDES bp_practice_account_management_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M020-T123-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t124_bi BEFORE INSERT ON practice_accounting_periods FOR EACH ROW PRECEDES bp_practice_accounting_periods_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M020-T124-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t124_bu BEFORE UPDATE ON practice_accounting_periods FOR EACH ROW PRECEDES bp_practice_accounting_periods_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M020-T124-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t124_bd BEFORE DELETE ON practice_accounting_periods FOR EACH ROW PRECEDES bp_practice_accounting_periods_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M020-T124-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t125_bi BEFORE INSERT ON practice_ledger_reconciliations FOR EACH ROW PRECEDES bp_practice_ledger_reconciliations_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M020-T125-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t125_bu BEFORE UPDATE ON practice_ledger_reconciliations FOR EACH ROW PRECEDES bp_practice_ledger_reconciliations_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M020-T125-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t125_bd BEFORE DELETE ON practice_ledger_reconciliations FOR EACH ROW PRECEDES bp_practice_ledger_reconciliations_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M020-T125-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t126_bi BEFORE INSERT ON practice_ledger_evidence_links FOR EACH ROW PRECEDES bp_practice_ledger_evidence_links_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M020-T126-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t126_bu BEFORE UPDATE ON practice_ledger_evidence_links FOR EACH ROW PRECEDES bp_practice_ledger_evidence_links_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M020-T126-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t126_bd BEFORE DELETE ON practice_ledger_evidence_links FOR EACH ROW PRECEDES bp_practice_ledger_evidence_links_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M020-T126-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t127_bi BEFORE INSERT ON practice_ledger_evidence_status FOR EACH ROW PRECEDES bp_practice_ledger_evidence_status_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M020-T127-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t127_bu BEFORE UPDATE ON practice_ledger_evidence_status FOR EACH ROW PRECEDES bp_practice_ledger_evidence_status_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M020-T127-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t127_bd BEFORE DELETE ON practice_ledger_evidence_status FOR EACH ROW PRECEDES bp_practice_ledger_evidence_status_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M020-T127-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t128_bi BEFORE INSERT ON practice_inventory_details FOR EACH ROW PRECEDES bp_practice_inventory_details_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M020-T128-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t128_bu BEFORE UPDATE ON practice_inventory_details FOR EACH ROW PRECEDES bp_practice_inventory_details_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M020-T128-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t128_bd BEFORE DELETE ON practice_inventory_details FOR EACH ROW PRECEDES bp_practice_inventory_details_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M020-T128-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t129_bi BEFORE INSERT ON practice_office_accounts FOR EACH ROW PRECEDES bp_practice_office_accounts_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M021-T129-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t129_bu BEFORE UPDATE ON practice_office_accounts FOR EACH ROW PRECEDES bp_practice_office_accounts_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M021-T129-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t129_bd BEFORE DELETE ON practice_office_accounts FOR EACH ROW PRECEDES bp_practice_office_accounts_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M021-T129-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t130_bi BEFORE INSERT ON practice_office_ledger_entries FOR EACH ROW PRECEDES bp_practice_office_ledger_entries_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M021-T130-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t130_bu BEFORE UPDATE ON practice_office_ledger_entries FOR EACH ROW PRECEDES bp_practice_office_ledger_entries_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M021-T130-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t130_bd BEFORE DELETE ON practice_office_ledger_entries FOR EACH ROW PRECEDES bp_practice_office_ledger_entries_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M021-T130-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t131_bi BEFORE INSERT ON practice_remuneration_claims FOR EACH ROW PRECEDES bp_practice_remuneration_claims_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M021-T131-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t131_bu BEFORE UPDATE ON practice_remuneration_claims FOR EACH ROW PRECEDES bp_practice_remuneration_claims_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M021-T131-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t131_bd BEFORE DELETE ON practice_remuneration_claims FOR EACH ROW PRECEDES bp_practice_remuneration_claims_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M021-T131-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t132_bi BEFORE INSERT ON practice_remuneration_revisions FOR EACH ROW PRECEDES bp_practice_remuneration_revisions_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M021-T132-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t132_bu BEFORE UPDATE ON practice_remuneration_revisions FOR EACH ROW PRECEDES bp_practice_remuneration_revisions_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M021-T132-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t132_bd BEFORE DELETE ON practice_remuneration_revisions FOR EACH ROW PRECEDES bp_practice_remuneration_revisions_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M021-T132-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t133_bi BEFORE INSERT ON practice_remuneration_allocations FOR EACH ROW PRECEDES bp_practice_remuneration_allocations_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M021-T133-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t133_bu BEFORE UPDATE ON practice_remuneration_allocations FOR EACH ROW PRECEDES bp_practice_remuneration_allocations_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M021-T133-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t133_bd BEFORE DELETE ON practice_remuneration_allocations FOR EACH ROW PRECEDES bp_practice_remuneration_allocations_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M021-T133-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t134_bi BEFORE INSERT ON practice_client_identity_versions FOR EACH ROW PRECEDES bp_practice_client_identity_versions_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M022-T134-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t134_bu BEFORE UPDATE ON practice_client_identity_versions FOR EACH ROW PRECEDES bp_practice_client_identity_versions_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M022-T134-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t134_bd BEFORE DELETE ON practice_client_identity_versions FOR EACH ROW PRECEDES bp_practice_client_identity_versions_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M022-T134-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t135_bi BEFORE INSERT ON practice_private_drafts FOR EACH ROW PRECEDES bp_practice_private_drafts_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M022-T135-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t135_bu BEFORE UPDATE ON practice_private_drafts FOR EACH ROW PRECEDES bp_practice_private_drafts_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M022-T135-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t135_bd BEFORE DELETE ON practice_private_drafts FOR EACH ROW PRECEDES bp_practice_private_drafts_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M022-T135-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t136_bi BEFORE INSERT ON practice_private_draft_versions FOR EACH ROW PRECEDES bp_practice_private_draft_versions_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M022-T136-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t136_bu BEFORE UPDATE ON practice_private_draft_versions FOR EACH ROW PRECEDES bp_practice_private_draft_versions_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M022-T136-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t136_bd BEFORE DELETE ON practice_private_draft_versions FOR EACH ROW PRECEDES bp_practice_private_draft_versions_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M022-T136-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t137_bi BEFORE INSERT ON practice_private_share_versions FOR EACH ROW PRECEDES bp_practice_private_share_versions_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M022-T137-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t137_bu BEFORE UPDATE ON practice_private_share_versions FOR EACH ROW PRECEDES bp_practice_private_share_versions_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M022-T137-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t137_bd BEFORE DELETE ON practice_private_share_versions FOR EACH ROW PRECEDES bp_practice_private_share_versions_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M022-T137-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t138_bi BEFORE INSERT ON practice_client_goal_versions FOR EACH ROW PRECEDES bp_practice_client_goal_versions_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M022-T138-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t138_bu BEFORE UPDATE ON practice_client_goal_versions FOR EACH ROW PRECEDES bp_practice_client_goal_versions_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M022-T138-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t138_bd BEFORE DELETE ON practice_client_goal_versions FOR EACH ROW PRECEDES bp_practice_client_goal_versions_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M022-T138-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t139_bi BEFORE INSERT ON practice_case_sharing_versions FOR EACH ROW PRECEDES bp_practice_case_sharing_versions_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M022-T139-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t139_bu BEFORE UPDATE ON practice_case_sharing_versions FOR EACH ROW PRECEDES bp_practice_case_sharing_versions_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M022-T139-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t139_bd BEFORE DELETE ON practice_case_sharing_versions FOR EACH ROW PRECEDES bp_practice_case_sharing_versions_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M022-T139-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t140_bi BEFORE INSERT ON practice_transient_media_jobs FOR EACH ROW PRECEDES bp_practice_transient_media_jobs_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M022-T140-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t140_bu BEFORE UPDATE ON practice_transient_media_jobs FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M022-T140-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t140_bd BEFORE DELETE ON practice_transient_media_jobs FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M022-T140-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t141_bi BEFORE INSERT ON practice_note_versions FOR EACH ROW PRECEDES bp_practice_note_versions_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M022-T141-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t141_bu BEFORE UPDATE ON practice_note_versions FOR EACH ROW PRECEDES bp_practice_note_versions_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M022-T141-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t141_bd BEFORE DELETE ON practice_note_versions FOR EACH ROW PRECEDES bp_practice_note_versions_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M022-T141-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t142_bi BEFORE INSERT ON practice_report_versions FOR EACH ROW PRECEDES bp_practice_report_versions_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M022-T142-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t142_bu BEFORE UPDATE ON practice_report_versions FOR EACH ROW PRECEDES bp_practice_report_versions_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M022-T142-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t142_bd BEFORE DELETE ON practice_report_versions FOR EACH ROW PRECEDES bp_practice_report_versions_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M022-T142-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t143_bi BEFORE INSERT ON practice_report_note_sources FOR EACH ROW PRECEDES bp_practice_report_note_sources_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M022-T143-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t143_bu BEFORE UPDATE ON practice_report_note_sources FOR EACH ROW PRECEDES bp_practice_report_note_sources_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M022-T143-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t143_bd BEFORE DELETE ON practice_report_note_sources FOR EACH ROW PRECEDES bp_practice_report_note_sources_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M022-T143-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t144_bi BEFORE INSERT ON practice_report_document_sources FOR EACH ROW PRECEDES bp_practice_report_document_sources_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M022-T144-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t144_bu BEFORE UPDATE ON practice_report_document_sources FOR EACH ROW PRECEDES bp_practice_report_document_sources_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M022-T144-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t144_bd BEFORE DELETE ON practice_report_document_sources FOR EACH ROW PRECEDES bp_practice_report_document_sources_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M022-T144-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t145_bi BEFORE INSERT ON practice_rule_packages FOR EACH ROW PRECEDES bp_practice_rule_packages_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M023-T145-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t145_bu BEFORE UPDATE ON practice_rule_packages FOR EACH ROW PRECEDES bp_practice_rule_packages_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M023-T145-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t145_bd BEFORE DELETE ON practice_rule_packages FOR EACH ROW PRECEDES bp_practice_rule_packages_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M023-T145-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t146_bi BEFORE INSERT ON practice_rule_package_reviews FOR EACH ROW PRECEDES bp_practice_rule_package_reviews_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M023-T146-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t146_bu BEFORE UPDATE ON practice_rule_package_reviews FOR EACH ROW PRECEDES bp_practice_rule_package_reviews_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M023-T146-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t146_bd BEFORE DELETE ON practice_rule_package_reviews FOR EACH ROW PRECEDES bp_practice_rule_package_reviews_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M023-T146-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t147_bi BEFORE INSERT ON practice_rule_items FOR EACH ROW PRECEDES bp_practice_rule_items_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M023-T147-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t147_bu BEFORE UPDATE ON practice_rule_items FOR EACH ROW PRECEDES bp_practice_rule_items_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M023-T147-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t147_bd BEFORE DELETE ON practice_rule_items FOR EACH ROW PRECEDES bp_practice_rule_items_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M023-T147-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t148_bi BEFORE INSERT ON practice_assistance_sessions FOR EACH ROW PRECEDES bp_practice_assistance_sessions_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M023-T148-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t148_bu BEFORE UPDATE ON practice_assistance_sessions FOR EACH ROW PRECEDES bp_practice_assistance_sessions_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M023-T148-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t148_bd BEFORE DELETE ON practice_assistance_sessions FOR EACH ROW PRECEDES bp_practice_assistance_sessions_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M023-T148-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t149_bi BEFORE INSERT ON practice_assistance_answers FOR EACH ROW PRECEDES bp_practice_assistance_answers_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M023-T149-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t149_bu BEFORE UPDATE ON practice_assistance_answers FOR EACH ROW PRECEDES bp_practice_assistance_answers_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M023-T149-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t149_bd BEFORE DELETE ON practice_assistance_answers FOR EACH ROW PRECEDES bp_practice_assistance_answers_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M023-T149-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t150_bi BEFORE INSERT ON practice_connector_versions FOR EACH ROW PRECEDES bp_practice_connector_versions_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M023-T150-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t150_bu BEFORE UPDATE ON practice_connector_versions FOR EACH ROW PRECEDES bp_practice_connector_versions_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M023-T150-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t150_bd BEFORE DELETE ON practice_connector_versions FOR EACH ROW PRECEDES bp_practice_connector_versions_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M023-T150-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t151_bi BEFORE INSERT ON practice_calendar_sync_events FOR EACH ROW PRECEDES bp_practice_calendar_sync_events_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M023-T151-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t151_bu BEFORE UPDATE ON practice_calendar_sync_events FOR EACH ROW PRECEDES bp_practice_calendar_sync_events_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M023-T151-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t151_bd BEFORE DELETE ON practice_calendar_sync_events FOR EACH ROW PRECEDES bp_practice_calendar_sync_events_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M023-T151-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t152_bi BEFORE INSERT ON practice_route_plans FOR EACH ROW PRECEDES bp_practice_route_plans_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M023-T152-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t152_bu BEFORE UPDATE ON practice_route_plans FOR EACH ROW PRECEDES bp_practice_route_plans_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M023-T152-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t152_bd BEFORE DELETE ON practice_route_plans FOR EACH ROW PRECEDES bp_practice_route_plans_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M023-T152-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t153_bi BEFORE INSERT ON practice_route_stops FOR EACH ROW PRECEDES bp_practice_route_stops_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M023-T153-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t153_bu BEFORE UPDATE ON practice_route_stops FOR EACH ROW PRECEDES bp_practice_route_stops_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M023-T153-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t153_bd BEFORE DELETE ON practice_route_stops FOR EACH ROW PRECEDES bp_practice_route_stops_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M023-T153-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t154_bi BEFORE INSERT ON practice_exchange_jobs FOR EACH ROW PRECEDES bp_practice_exchange_jobs_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M023-T154-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t154_bu BEFORE UPDATE ON practice_exchange_jobs FOR EACH ROW PRECEDES bp_practice_exchange_jobs_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M023-T154-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t154_bd BEFORE DELETE ON practice_exchange_jobs FOR EACH ROW PRECEDES bp_practice_exchange_jobs_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M023-T154-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t155_bi BEFORE INSERT ON practice_exchange_documents FOR EACH ROW PRECEDES bp_practice_exchange_documents_bi
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M023-T155-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t155_bu BEFORE UPDATE ON practice_exchange_documents FOR EACH ROW PRECEDES bp_practice_exchange_documents_bu
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M023-T155-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t155_bd BEFORE DELETE ON practice_exchange_documents FOR EACH ROW PRECEDES bp_practice_exchange_documents_bd
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M023-T155-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t156_bi BEFORE INSERT ON db_integrity_tables FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M024-T156-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t156_bu BEFORE UPDATE ON db_integrity_tables FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M024-T156-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t156_bd BEFORE DELETE ON db_integrity_tables FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M024-T156-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t157_bi BEFORE INSERT ON db_integrity_fields FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M024-T157-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t157_bu BEFORE UPDATE ON db_integrity_fields FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M024-T157-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t157_bd BEFORE DELETE ON db_integrity_fields FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M024-T157-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t158_bi BEFORE INSERT ON db_integrity_error_types FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M024-T158-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t158_bu BEFORE UPDATE ON db_integrity_error_types FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M024-T158-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t158_bd BEFORE DELETE ON db_integrity_error_types FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M024-T158-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t159_bi BEFORE INSERT ON db_integrity_objects FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M024-T159-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t159_bu BEFORE UPDATE ON db_integrity_objects FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M024-T159-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t159_bd BEFORE DELETE ON db_integrity_objects FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M024-T159-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t160_bi BEFORE INSERT ON db_integrity_constraint_fields FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M024-T160-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t160_bu BEFORE UPDATE ON db_integrity_constraint_fields FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M024-T160-V000-E001: integrity checks disabled';
 END IF;
END//

CREATE TRIGGER bs_guard_t160_bd BEFORE DELETE ON db_integrity_constraint_fields FOR EACH ROW
BEGIN
 IF @@SESSION.foreign_key_checks<>1 OR @@SESSION.unique_checks<>1 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='BS-M024-T160-V000-E001: integrity checks disabled';
 END IF;
END//
DELIMITER ;

-- Baseline exactly once, after all diagnostic objects and write guards exist.
INSERT INTO db_integrity_objects SELECT object_kind,object_scope,object_name,definition_hash FROM db_integrity_live_objects;
CALL db_assert_integrity(FALSE);
