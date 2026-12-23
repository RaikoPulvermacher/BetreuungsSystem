-- Migration 015: dynamischer Sprachkatalog / dynamic locale catalog (DB-05 pilot)
-- Existing DE/EN labels and user identifiers remain unchanged. No real data.
SET NAMES utf8mb4;

CREATE TABLE supported_locales (
 locale_code VARCHAR(35) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 native_name VARCHAR(120) CHARACTER SET utf8mb4 NOT NULL,
 CHECK (CHAR_LENGTH(TRIM(native_name))>0)
) ENGINE=InnoDB;

INSERT INTO supported_locales(locale_code,native_name) VALUES
 ('de','Deutsch'),('en','English'),('ru','Русский');

ALTER TABLE labels
 MODIFY locale VARCHAR(35) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 ADD CONSTRAINT fk_labels_locale FOREIGN KEY (locale) REFERENCES supported_locales(locale_code);

ALTER TABLE users
 MODIFY preferred_locale VARCHAR(35) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT 'de',
 ADD CONSTRAINT fk_users_locale FOREIGN KEY (preferred_locale) REFERENCES supported_locales(locale_code);

-- Reviewed pilot UI vocabulary; not an official translation of legal forms.
INSERT INTO labels(domain_code,item_code,locale,label) VALUES
 ('application_type','initial','ru','Первичное заявление'),
 ('application_type','renewal','ru','Заявление о продлении'),
 ('application_type','change_notice','ru','Уведомление об изменении'),
 ('case_status','open','ru','Открыто'),
 ('case_status','closed','ru','Закрыто'),
 ('import_outcome','pending','ru','Ожидает'),
 ('import_outcome','accepted','ru','Принято'),
 ('import_outcome','duplicate','ru','Дубликат'),
 ('import_outcome','conflict','ru','Конфликт'),
 ('import_outcome','rejected','ru','Отклонено'),
 ('application_status','draft','ru','Черновик'),
 ('application_status','ready_for_review','ru','Готово к проверке'),
 ('application_status','released','ru','Разрешено'),
 ('application_status','sent','ru','Отправлено'),
 ('application_status','query_open','ru','Открытый запрос'),
 ('application_status','closed','ru','Закрыто'),
 ('funds_status','submitted','ru','Подано'),
 ('funds_status','under_review','ru','На рассмотрении'),
 ('funds_status','inquiry','ru','Запрос уточнений'),
 ('funds_status','approved','ru','Одобрено'),
 ('funds_status','rejected','ru','Отклонено'),
 ('funds_status','payment_confirmed','ru','Выплата подтверждена'),
 ('funds_status','withdrawn','ru','Отозвано'),
 ('contact_channel','mobile','ru','Мобильный телефон'),
 ('contact_channel','telephone','ru','Телефон'),
 ('contact_channel','email','ru','Электронная почта'),
 ('region_type','country','ru','Страна'),
 ('region_type','state','ru','Федеральная земля'),
 ('region_type','district','ru','Район / город окружного подчинения'),
 ('region_type','municipality','ru','Муниципалитет'),
 ('authority_type','jobcenter','ru','Центр занятости (Jobcenter)'),
 ('authority_type','social_welfare_office','ru','Ведомство социальной помощи'),
 ('authority_type','employment_agency','ru','Агентство по трудоустройству'),
 ('authority_type','local_government','ru','Муниципальная администрация'),
 ('authority_type','other','ru','Другой орган власти');

-- Resolve only known German-baseline keys; missing translations fall back to German.
-- Kein Kopieren personenbezogener Daten / no duplication of personal data.
CREATE VIEW localized_labels AS
 SELECT base.domain_code,base.item_code,l.locale_code AS requested_locale,
        COALESCE(trans.locale,base.locale) AS resolved_locale,
        COALESCE(trans.label,base.label) AS label
 FROM labels base
 CROSS JOIN supported_locales l
 LEFT JOIN labels trans ON trans.domain_code=base.domain_code
  AND trans.item_code=base.item_code AND trans.locale=l.locale_code
 WHERE base.locale='de';
