-- Migration 004 · Kontakte und Regionen / Contacts and regions
-- MySQL 8.4 / InnoDB. Keine Echtdaten / No real client data.
SET NAMES utf8mb4;
SET time_zone='+00:00';

-- Regionale Hierarchie / Regional hierarchy: country/state/district/municipality.
CREATE TABLE regions (
 region_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 parent_region_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 region_type ENUM('country','state','district','municipality') NOT NULL,
 region_code VARCHAR(40) CHARACTER SET ascii COLLATE ascii_bin NOT NULL UNIQUE,
 name_de VARCHAR(200) NOT NULL,
 name_en VARCHAR(200) NOT NULL,
 CHECK (parent_region_id IS NULL OR parent_region_id<>region_id),
 FOREIGN KEY (parent_region_id) REFERENCES regions(region_id)
) ENGINE=InnoDB;

-- Öffentliche Verwaltungsregionen; keine Behördendaten / Public administrative regions; no authority data.
INSERT INTO regions(region_id,parent_region_id,region_type,region_code,name_de,name_en) VALUES
 ('40000000-0000-0000-0000-000000000001',NULL,'country','DE','Deutschland','Germany');
INSERT INTO regions(region_id,parent_region_id,region_type,region_code,name_de,name_en) VALUES
 ('40000000-0000-0000-0000-000000000002','40000000-0000-0000-0000-000000000001','state','DE-BW','Baden-Württemberg','Baden-Württemberg'),
 ('40000000-0000-0000-0000-000000000003','40000000-0000-0000-0000-000000000001','state','DE-BY','Bayern','Bavaria'),
 ('40000000-0000-0000-0000-000000000004','40000000-0000-0000-0000-000000000001','state','DE-BE','Berlin','Berlin'),
 ('40000000-0000-0000-0000-000000000005','40000000-0000-0000-0000-000000000001','state','DE-BB','Brandenburg','Brandenburg'),
 ('40000000-0000-0000-0000-000000000006','40000000-0000-0000-0000-000000000001','state','DE-HB','Bremen','Bremen'),
 ('40000000-0000-0000-0000-000000000007','40000000-0000-0000-0000-000000000001','state','DE-HH','Hamburg','Hamburg'),
 ('40000000-0000-0000-0000-000000000008','40000000-0000-0000-0000-000000000001','state','DE-HE','Hessen','Hesse'),
 ('40000000-0000-0000-0000-000000000009','40000000-0000-0000-0000-000000000001','state','DE-MV','Mecklenburg-Vorpommern','Mecklenburg-Western Pomerania'),
 ('40000000-0000-0000-0000-000000000010','40000000-0000-0000-0000-000000000001','state','DE-NI','Niedersachsen','Lower Saxony'),
 ('40000000-0000-0000-0000-000000000011','40000000-0000-0000-0000-000000000001','state','DE-NW','Nordrhein-Westfalen','North Rhine-Westphalia'),
 ('40000000-0000-0000-0000-000000000012','40000000-0000-0000-0000-000000000001','state','DE-RP','Rheinland-Pfalz','Rhineland-Palatinate'),
 ('40000000-0000-0000-0000-000000000013','40000000-0000-0000-0000-000000000001','state','DE-SL','Saarland','Saarland'),
 ('40000000-0000-0000-0000-000000000014','40000000-0000-0000-0000-000000000001','state','DE-SN','Sachsen','Saxony'),
 ('40000000-0000-0000-0000-000000000015','40000000-0000-0000-0000-000000000001','state','DE-ST','Sachsen-Anhalt','Saxony-Anhalt'),
 ('40000000-0000-0000-0000-000000000016','40000000-0000-0000-0000-000000000001','state','DE-SH','Schleswig-Holstein','Schleswig-Holstein'),
 ('40000000-0000-0000-0000-000000000017','40000000-0000-0000-0000-000000000001','state','DE-TH','Thüringen','Thuringia');

-- Kein Login-Kontaktzwang: mehrere optionale Kontakte je Person.
-- No login-contact requirement: multiple optional contacts per client.
CREATE TABLE client_contacts (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 contact_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 channel ENUM('mobile','telephone','email') NOT NULL,
 contact_value VARCHAR(254) NOT NULL,
 preferred BOOLEAN NOT NULL DEFAULT FALSE,
 verified_at DATETIME(6),
 valid_from DATE NOT NULL,
 valid_until DATE,
 recorded_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 PRIMARY KEY (organization_id,client_id,contact_id),
 CHECK (CHAR_LENGTH(TRIM(contact_value))>0),
 CHECK (valid_until IS NULL OR valid_until>=valid_from),
 FOREIGN KEY (organization_id,client_id) REFERENCES clients(organization_id,client_id)
) ENGINE=InnoDB;

-- Wohnsitzhistorie / Residence history. Region may be unknown initially.
CREATE TABLE client_addresses (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 client_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 address_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 region_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 street_line VARCHAR(240),
 postal_code VARCHAR(20),
 locality VARCHAR(160),
 country_code CHAR(2) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT 'DE',
 valid_from DATE NOT NULL,
 valid_until DATE,
 PRIMARY KEY (organization_id,client_id,address_id),
 CHECK (valid_until IS NULL OR valid_until>=valid_from),
 FOREIGN KEY (organization_id,client_id) REFERENCES clients(organization_id,client_id),
 FOREIGN KEY (region_id) REFERENCES regions(region_id)
) ENGINE=InnoDB;

-- Öffentliche Behördendaten nur mit nachvollziehbarer Quelle.
-- Public authority directory entries require a traceable source.
CREATE TABLE authorities (
 authority_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 authority_type ENUM('jobcenter','social_welfare_office','employment_agency','local_government','other') NOT NULL,
 official_name VARCHAR(240) NOT NULL,
 office_address VARCHAR(500),
 telephone VARCHAR(80),
 email VARCHAR(254),
 website VARCHAR(500),
 source_url VARCHAR(1000) NOT NULL,
 checked_at DATETIME(6) NOT NULL,
 active BOOLEAN NOT NULL DEFAULT TRUE,
 CHECK (CHAR_LENGTH(TRIM(official_name))>0 AND CHAR_LENGTH(TRIM(source_url))>0)
) ENGINE=InnoDB;

CREATE TABLE authority_regions (
 authority_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 region_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 valid_from DATE NOT NULL,
 valid_until DATE,
 source_url VARCHAR(1000) NOT NULL,
 PRIMARY KEY (authority_id,region_id,valid_from),
 CHECK (valid_until IS NULL OR valid_until>=valid_from),
 CHECK (CHAR_LENGTH(TRIM(source_url))>0),
 FOREIGN KEY (authority_id) REFERENCES authorities(authority_id),
 FOREIGN KEY (region_id) REFERENCES regions(region_id)
) ENGINE=InnoDB;

-- Fallbezogene Zuständigkeit ist ausdrücklich bestätigt, nicht automatisch aus PLZ abgeleitet.
-- Case jurisdiction is explicitly confirmed, never inferred automatically from postal code.
CREATE TABLE case_authorities (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 assignment_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 authority_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 reference_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
 purpose_code VARCHAR(60) NOT NULL,
 valid_from DATE NOT NULL,
 valid_until DATE,
 confirmed_by CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 confirmed_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
 PRIMARY KEY (organization_id,case_id,assignment_id),
 INDEX (organization_id,case_id,purpose_code,valid_from),
 CHECK (valid_until IS NULL OR valid_until>=valid_from),
 FOREIGN KEY (organization_id,case_id) REFERENCES cases(organization_id,case_id),
 FOREIGN KEY (organization_id,case_id,reference_id) REFERENCES case_references(organization_id,case_id,reference_id),
 FOREIGN KEY (authority_id) REFERENCES authorities(authority_id),
 FOREIGN KEY (organization_id,confirmed_by) REFERENCES memberships(organization_id,membership_id)
) ENGINE=InnoDB;

-- Ein Antrag kann unabhängig vom allgemeinen Fallziel eine konkrete Behördenzuordnung haben.
-- An application can target a specific authority independently of the general case.
CREATE TABLE application_authorities (
 organization_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 case_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 application_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 assignment_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 linked_from DATE NOT NULL,
 linked_until DATE,
 PRIMARY KEY (organization_id,case_id,application_id,assignment_id,linked_from),
 CHECK (linked_until IS NULL OR linked_until>=linked_from),
 FOREIGN KEY (organization_id,case_id,application_id) REFERENCES applications(organization_id,case_id,application_id),
 FOREIGN KEY (organization_id,case_id,assignment_id) REFERENCES case_authorities(organization_id,case_id,assignment_id)
) ENGINE=InnoDB;

INSERT INTO labels(domain_code,item_code,locale,label) VALUES
 ('contact_channel','mobile','de','Handynummer'),('contact_channel','mobile','en','Mobile phone'),
 ('contact_channel','telephone','de','Telefonnummer'),('contact_channel','telephone','en','Telephone'),
 ('contact_channel','email','de','E-Mail-Adresse'),('contact_channel','email','en','Email address'),
 ('region_type','country','de','Staat'),('region_type','country','en','Country'),
 ('region_type','state','de','Bundesland'),('region_type','state','en','State'),
 ('region_type','district','de','Landkreis / kreisfreie Stadt'),('region_type','district','en','District / independent city'),
 ('region_type','municipality','de','Gemeinde'),('region_type','municipality','en','Municipality'),
 ('authority_type','jobcenter','de','Jobcenter'),('authority_type','jobcenter','en','Jobcenter'),
 ('authority_type','social_welfare_office','de','Sozialamt / Sozialleistungsstelle'),('authority_type','social_welfare_office','en','Social welfare office'),
 ('authority_type','employment_agency','de','Arbeitsagentur'),('authority_type','employment_agency','en','Employment agency'),
 ('authority_type','local_government','de','Kommunalverwaltung'),('authority_type','local_government','en','Local government'),
 ('authority_type','other','de','Sonstige Behörde'),('authority_type','other','en','Other authority');
