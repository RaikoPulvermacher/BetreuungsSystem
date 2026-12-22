-- Migration 009: additional official BA form families; actual files imported locally.
SET NAMES utf8mb4;
INSERT INTO form_families(form_code,institution_type,label_de,label_en,source_catalog_url) VALUES
 ('sgb2_eks','jobcenter','SGB II – Einkommen aus Selbstständigkeit','SGB II – self-employment income','https://www.arbeitsagentur.de/arbeitslos-arbeit-finden/downloads-arbeitslos-arbeit-finden'),
 ('sgb2_uh1','jobcenter','SGB II – Unterhalt (Trennung)','SGB II – separation maintenance','https://www.arbeitsagentur.de/arbeitslos-arbeit-finden/downloads-arbeitslos-arbeit-finden'),
 ('sgb2_uh2','jobcenter','SGB II – Unterhalt (Schwangerschaft)','SGB II – pregnancy-related maintenance','https://www.arbeitsagentur.de/arbeitslos-arbeit-finden/downloads-arbeitslos-arbeit-finden'),
 ('sgb2_uh3','jobcenter','SGB II – Kindesunterhalt','SGB II – child support','https://www.arbeitsagentur.de/arbeitslos-arbeit-finden/downloads-arbeitslos-arbeit-finden'),
 ('sgb2_bb','jobcenter','SGB II – besonderer Bedarf','SGB II – special needs','https://www.arbeitsagentur.de/arbeitslos-arbeit-finden/downloads-arbeitslos-arbeit-finden'),
 ('sgb2_sv','jobcenter','SGB II – Sozialversicherung','SGB II – social insurance','https://www.arbeitsagentur.de/arbeitslos-arbeit-finden/downloads-arbeitslos-arbeit-finden'),
 ('sgb2_ve','jobcenter','SGB II – Verantwortungs- und Einstehensgemeinschaft','SGB II – partnership household','https://www.arbeitsagentur.de/arbeitslos-arbeit-finden/downloads-arbeitslos-arbeit-finden');
INSERT INTO form_family_domains(form_code,domain_code) VALUES
 ('sgb2_eks','social_security'),
 ('sgb2_uh1','social_security'),
 ('sgb2_uh2','social_security'),
 ('sgb2_uh3','social_security'),
 ('sgb2_bb','social_security'),
 ('sgb2_sv','social_security'),
 ('sgb2_ve','social_security');
INSERT INTO form_family_legal_bases(form_code,law_code) VALUES
 ('sgb2_eks','sgb2'),
 ('sgb2_uh1','sgb2'),
 ('sgb2_uh2','sgb2'),
 ('sgb2_uh3','sgb2'),
 ('sgb2_bb','sgb2'),
 ('sgb2_sv','sgb2'),
 ('sgb2_ve','sgb2');
INSERT INTO form_family_institution_types(form_code,type_code) VALUES
 ('sgb2_eks','jobcenter'),
 ('sgb2_uh1','jobcenter'),
 ('sgb2_uh2','jobcenter'),
 ('sgb2_uh3','jobcenter'),
 ('sgb2_bb','jobcenter'),
 ('sgb2_sv','jobcenter'),
 ('sgb2_ve','jobcenter');
