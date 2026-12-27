"""Diagnostic help is derived from the live versioned SQL catalog, not new BS IDs."""
import re

# Every currently registered error class has a distinct action. Unknown future
# classes fail the catalog coverage gate rather than silently receiving nonsense.
ACTIONS = {
    "E001": "Speichern gestoppt. Technische Sitzung prüfen lassen; Integritätsprüfungen müssen aktiviert sein.",
    "E002": "Feldzuordnung oder Formularversion prüfen lassen. Unbekannte Felder nicht übernehmen.",
    "E003": "Bitte das erforderliche Feld ausfüllen. Wenn der Wert nicht bekannt ist, Rückfrage stellen.",
    "E004": "Dieses Feld darf keinen NULL-Wert enthalten. Bitte einen zulässigen Wert angeben.",
    "E005": "Bitte den erwarteten Datentyp verwenden; nicht automatisch in einen anderen Typ umwandeln.",
    "E006": "Bitte die Eingabe kürzen oder die sachlich richtige Angabe mit der zuständigen Stelle klären. Nicht automatisch abschneiden.",
    "E007": "Bitte den zulässigen Wertebereich prüfen und den richtigen Wert eintragen.",
    "E008": "Bitte Format, Datum oder zulässige Auswahl prüfen. Keine unbekannte Angabe erfinden.",
    "E009": "Bitte den Verweis und den zugehörigen Datensatz prüfen lassen. Fehlende Datensätze nicht automatisch anlegen.",
    "E010": "Ein eindeutiger Wert oder eine Feldkombination ist bereits vorhanden. Vorhandenen Datensatz prüfen, nicht überschreiben.",
    "E011": "Die Eingabe widerspricht einer Datenbankregel. Bitte die beteiligten Felder und die Anforderung gemeinsam prüfen.",
    "E012": "Die fachliche Regel oder Berechtigung erlaubt diesen Vorgang nicht. Zuständige Person bzw. Betreuer zur Prüfung einbeziehen.",
    "E013": "Technische Schemaabweichung. Keine Migration oder Datenänderung fortsetzen; Administrator informieren.",
    "E014": "Es fehlt Prüfkontext. Die bisherige Prüfung ist nicht vollständig; erforderliche Angaben und Rechte klären.",
    "E015": "Dieses Feld wird vom System berechnet. Bitte die zugrunde liegenden Eingaben prüfen, nicht das Ergebnis überschreiben.",
    "E016": "Unbekannter technischer Fehler. Vorgang nicht freigeben; Originaldiagnose zur technischen Prüfung weitergeben.",
    "E017": "Ein bestehender Verweis ist verwaist. Datenbestand prüfen und gesichert korrigieren lassen; keine automatische Reparatur.",
}
LABELS = {
    "organization_id": "Organisation", "client_id": "Betreute Person", "case_id": "Fall",
    "application_id": "Antrag", "display_name": "Anzeigename", "name": "Name",
    "given_name": "Vorname", "family_name": "Nachname", "birth_date": "Geburtsdatum",
    "street": "Straße", "house_number": "Hausnummer", "postal_code": "Postleitzahl",
    "locality": "Wohnort", "schema_version": "Schemaversion", "period_from": "Zeitraum ab",
    "period_until": "Zeitraum bis", "value_json": "Gespeicherter Sachverhalt",
    "data_key": "Sachverhaltskennung", "revision": "Revision", "field_values": "Formularfeldwerte",
}
LABELS.update({
    "recorded_at":"Erfassungszeitpunkt", "recorded_by":"Erfasst durch", "valid_from":"Gültig ab",
    "valid_until":"Gültig bis", "predecessor_revision":"Vorgängerrevision", "source_document_id":"Quelldokument",
    "record_id":"Datensatzkennung", "label_de":"Deutsche Bezeichnung", "label_en":"Englische Bezeichnung",
    "active":"Aktiv", "reason":"Begründung", "link_id":"Verknüpfungskennung", "authority_id":"Behörde",
    "initiative_id":"Vorgangskennung", "document_id":"Dokument", "currency":"Währung", "account_id":"Konto",
    "form_code":"Formularkennung", "relation_state":"Verknüpfungsstatus", "review_due":"Prüfung fällig am",
    "amount_minor":"Betrag in kleinster Währungseinheit", "region_id":"Region", "field_code":"Feldkennung",
    "order_id":"Auftragskennung", "entry_id":"Eintragskennung", "target_revision":"Zielrevision",
    "effective_from":"Wirksam ab", "effective_until":"Wirksam bis", "purpose":"Zweck",
    "title":"Titel", "status_code":"Statuskennung", "source_url":"Quellenadresse", "law_code":"Gesetzeskennung",
    "template_id":"Vorlage", "sensitive_flag":"Besonders schutzbedürftig", "error_type":"Fehlerart",
    "error_code":"Fehlerkennung", "data_type":"Datentyp", "column_name":"Spaltenname",
    "permission_code":"Berechtigungskennung", "required_flag":"Pflichtfeld", "field_values":"Formularwerte",
    "due_at":"Fällig am", "approved_by":"Genehmigt durch", "approved_at":"Genehmigt am",
    "field_owner":"Zuständigkeit für Feld", "display_order":"Anzeigereihenfolge", "source_code":"Quellenkennung",
    "decision_date":"Entscheidungsdatum", "decision_state":"Entscheidungsstatus", "role_code":"Rollenkennung",
    "membership_id":"Mitgliedschaft", "user_id":"Benutzerkennung", "email":"E-Mail",
    "source_case_id":"Quellfall", "source_application_id":"Quellantrag", "source_revision":"Quellrevision",
    "fact_status":"Sachverhaltsstatus", "birth_year":"Geburtsjahr", "care_grade":"Pflegegrad",
    "client_wishes":"Wünsche der betreuten Person", "client_wish":"Wunsch der betreuten Person",
})
# Compositional German fallback for technical fields, clearly marked as derived
# (not individually approved domain labels). Stable IDs and original names remain visible.
WORDS = dict(line.split("=",1) for line in """
account=Konto
accounting=Buchführung
acknowledgement=Bestätigung
acquired=Erworben
action=Aktion
active=Aktiv
actor=Akteur
address=Anschrift
agreed=Vereinbart
aid=Hilfe
allocation=Zuordnung
amount=Betrag
answer=Antwort
app=Antrag
application=Antrag
approved=Genehmigt
arrangement=Vereinbarung
arrival=Ankunft
art6=Artikel 6
art9=Artikel 9
as=Als
assessed=Festgesetzt
assigned=Zugewiesen
assignment=Zuweisung
at=Zeitpunkt
audit=Audit
authority=Behörde
available=Verfügbar
balance=Saldo
base=Basis
basis=Grundlage
benefit=Leistung
binding=Verbindlichkeit
birth=Geburt
blocked=Gesperrt
body=Inhalt
booked=Gebucht
boolean=Wahrheitswert
by=Durch
candidate=Vorschlag
capacity=Fähigkeit
care=Pflege
case=Fall
catalog=Katalog
categories=Kategorien
change=Änderung
channel=Kanal
char=Zeichen
checked=Geprüft
choice=Auswahl
citation=Fundstelle
claim=Forderung
claimed=Beantragt
classification=Klassifikation
client=Betreute Person
closing=Abschluss
code=Kennung
cohabits=Zusammenwohnen
collection=Erhebung
column=Spalte
condition=Bedingung
configuration=Konfiguration
confirmed=Bestätigt
connector=Schnittstelle
consent=Einwilligung
constraint=Datenbankregel
contact=Kontakt
content=Inhalt
context=Kontext
contract=Vertrag
correspondence=Schriftverkehr
count=Anzahl
counterparty=Gegenpartei
country=Land
court=Gericht
created=Erstellt
currency=Währung
data=Daten
date=Datum
datetime=Datum und Zeit
days=Tage
de=Deutsch
decision=Entscheidung
declarative=Deklarativ
definition=Definition
delivered=Übermittelt
delivery=Zustellung
dependency=Abhängigkeit
depends=Abhängig
description=Beschreibung
detail=Einzelheit
direction=Richtung
dispatch=Versand
display=Anzeige
document=Dokument
domain=Fachbereich
dose=Dosis
draft=Entwurf
due=Fällig
effective=Wirksam
eligible=Berechtigt
email=E-Mail
employer=Arbeitgeber
en=Englisch
enabled=Aktiviert
end=Ende
ends=Endet
entry=Eintrag
error=Fehler
estimated=Geschätzt
event=Ereignis
evidence=Nachweis
exchange=Austausch
expires=Verfällt
express=Ausdrücklich
external=Extern
extraction=Extraktion
fact=Sachverhalt
fetched=Abgerufen
field=Feld
fields=Felder
file=Datei
fill=Ausfüllstand
flag=Merkmal
for=Für
form=Formular
format=Format
from=Von
functional=Funktional
gdb=Grad der Behinderung
generated=Erzeugt
goal=Ziel
grade=Grad
grant=Gewährung
guardian=Betreuer
hash=Prüfsumme
heading=Überschrift
health=Gesundheit
height=Höhe
help=Hilfe
hours=Stunden
household=Haushalt
id=Kennung
idempotency=Wiederholungsschutz
import=Import
imported=Importiert
initiative=Initiative
insert=Einfügen
institution=Einrichtung
insurance=Versicherung
insured=Versichert
intake=Aufnahme
integer=Ganzzahl
interval=Intervall
inventory=Bestand
is=Ist
issuer=Aussteller
item=Position
job=Aufgabe
json=JSON
jurisdiction=Zuständigkeit
key=Schlüssel
kind=Art
label=Bezeichnung
law=Gesetz
legal=Recht
length=Länge
line=Zeile
link=Verknüpfung
linked=Verknüpft
locale=Sprache und Region
locality=Ort
location=Standort
locator=Verweis
login=Anmeldung
maker=Entscheidende Person
management=Verwaltung
manifest=Manifest
mapping=Zuordnung
mark=Markierung
masked=Maskiert
max=Maximum
medication=Medikament
membership=Mitgliedschaft
message=Nachricht
method=Verfahren
migration=Migration
minimization=Minimierung
minor=Kleinste Währungseinheit
minutes=Minuten
mode=Modus
module=Modul
name=Name
native=Nativ
necessity=Erforderlichkeit
network=Netzwerk
no=Nummer
node=Knoten
note=Notiz
notes=Notizen
notice=Mitteilung
nullable=NULL zulässig
number=Nummer
numeric=Numerisch
object=Objekt
occupation=Beruf
occurred=Eingetreten
of=Von
office=Büro
official=Amtlich
on=Am
opening=Eröffnung
option=Auswahl
order=Auftrag oder Reihenfolge
ordered=Angeordnet
ordinal=Position
organization=Organisation
original=Original
outcome=Ergebnis
owner=Zuständig
package=Paket
page=Seite
parent=Übergeordnet
party=Beteiligte
path=Pfad
payload=Nutzdaten
payment=Zahlung
pdf=PDF
period=Zeitraum
permission=Berechtigung
person=Person
pinned=Angeheftet
plan=Plan
policy=Regel
portal=Portal
position=Position
postal=Post-
practice=Praxis
precision=Genauigkeit
predecessor=Vorgänger
preferred=Bevorzugt
prescriber=Verordnende Person
priority=Priorität
program=Programm
proof=Nachweis
protected=Geschützt
provider=Anbieter
pt=Punkte
purpose=Zweck
question=Frage
reason=Begründung
received=Empfangen
recipient=Empfänger
reconciliation=Abgleich
record=Datensatz
recorded=Erfasst
recurring=Wiederkehrend
redemptions=Einlösungen
ref=Verweis
reference=Referenz
region=Region
relation=Beziehung
relationship=Beziehung
released=Freigegeben
render=Darstellung
reply=Antwort
report=Bericht
reporting=Berichtswesen
request=Anfrage
requested=Angefragt
required=Erforderlich
requirement=Anforderung
reservation=Vorbehalt
resolved=Aufgelöst
result=Ergebnis
retrieval=Abruf
reuse=Wiederverwendung
reverses=Storniert
review=Prüfung
reviewed=Geprüft
revision=Revision
revoked=Widerrufen
role=Rolle
route=Route
rule=Regel
scale=Skala
schedule=Zeitplan
schema=Schema
scope=Geltungsbereich
secrecy=Geheimhaltung
secret=Geheimnis
sender=Absender
sensitive=Schutzbedürftig
sent=Gesendet
sequence=Reihenfolge
series=Serie
service=Dienst
session=Sitzung
severity=Schweregrad
sha256=SHA-256
share=Freigabe
sharing=Weitergabe
snapshot=Momentaufnahme
source=Quelle
specialty=Fachgebiet
start=Beginn
starts=Beginnt
state=Zustand
status=Status
step=Schritt
stop=Stopp
storage=Speicher
street=Straße
subject=Betreff
substitute=Vertretung
substitution=Vertretung
suggested=Vorgeschlagen
suggestion=Vorschlag
summary=Zusammenfassung
support=Unterstützung
sync=Synchronisation
system=System
table=Tabelle
tag=Schlagwort
target=Ziel
telephone=Telefon
template=Vorlage
temporary=Vorübergehend
text=Text
thread=Verlauf
timezone=Zeitzone
title=Titel
to=Bis
token=Token
transmission=Übermittlung
travel=Reise
trigger=Trigger
type=Typ
until=Bis
url=URL
user=Benutzer
valid=Gültig
validity=Gültigkeit
value=Wert
valued=Bewertet
values=Werte
verified=Verifiziert
version=Version
visibility=Sichtbarkeit
visit=Besuch
website=Website
weekly=Wöchentlich
width=Breite
wish=Wunsch
wishes=Wünsche
withdrawn=Zurückgenommen
wording=Wortlaut
work=Arbeit
workflow=Arbeitsablauf
workplace=Arbeitsplatz
x=X
xml=XML
y=Y
year=Jahr
""".strip().splitlines())

def field_label(column):
    if column in LABELS: return LABELS[column], "friendly"
    parts=column.split("_")
    return " · ".join(WORDS.get(p,p) for p in parts), "derived" if all(p in WORDS for p in parts) else "technical"

LABELS.update({"asset_id":"Hinterlegte Signaturgrafik","asset_sha256":"Prüfsumme der Grafik","capture_evidence_document_id":"Nachweis der persönlichen Hinterlegung","request_id":"Einzelfreigabe","document_sha256":"Dokumentprüfsumme","purpose_detail":"Konkreter Verwendungszweck","recipient_label":"Empfänger","signature_method":"Signaturverfahren","policy_evidence_document_id":"Nachweis der Signaturformprüfung","requested_by":"Anfordernder Betreuer","requested_at":"Angefordert am","decided_by":"Freigebende Person","actual_document_sha256":"Prüfsumme des tatsächlichen Dokuments","output_document_id":"Erzeugtes Dokument","output_sha256":"Prüfsumme der Ausgabe","used_by":"Verwendet durch","revoked_by":"Widerrufen durch","decision":"Freigabeentscheidung"})
PATTERN = re.compile(r"BS-M\d{3}-T\d{3}-V\d{3}-E\d{3}")

def make_catalog(query):
    errors = {r[0]: {"de":r[1],"en":r[2],"action":ACTIONS.get(r[0])}
              for r in query("SELECT error_type,label_de,label_en FROM db_integrity_error_types ORDER BY error_type")}
    if set(errors) != set(ACTIONS) or any(not v["action"] for v in errors.values()):
        raise RuntimeError("Fehlerarten-Katalog benötigt ergänzte Hilfetexte")
    tables = {r[0]:r[1] for r in query("SELECT table_code,table_name FROM db_integrity_tables ORDER BY table_id")}
    fields = {}
    for code, table, column, typ, maxlen, nullable, generated in query(
        "SELECT f.field_code,t.table_name,f.column_name,f.column_type,COALESCE(f.char_length,''),f.nullable_flag,f.generated_flag "
        "FROM db_integrity_fields f JOIN db_integrity_tables t USING(table_id) ORDER BY f.table_id,f.field_id"):
        label, kind = field_label(column)
        fields[code] = {"table":table,"column":column,"label":label,
                        "label_kind":kind,
                        "type":typ,"max_length":int(maxlen) if maxlen else None,
                        "nullable":nullable=="1","generated":generated=="1"}
    constraints={}
    for table,name,code in query("SELECT t.table_name,c.constraint_name,f.field_code FROM db_integrity_constraint_fields c JOIN db_integrity_tables t USING(table_id) JOIN db_integrity_fields f USING(table_id,field_id) ORDER BY c.table_id,c.constraint_name,c.position_no"):
        constraints.setdefault(table,{}).setdefault(name,[]).append(code)
    return {"errors":errors,"tables":tables,"fields":fields,"constraints":constraints}

def explain(code, catalog, *, detail="", related=(), severity="ERROR"):
    # 'related' must originate in the same actual constraint-resolution result,
    # never all the fields in a table nor unrelated findings from a batch.
    if not PATTERN.fullmatch(code):
        return {"code":code,"title":"Nicht zugeordnete Originaldiagnose","action":"Technische Prüfung erforderlich; keine Feldzuordnung erfinden.",
                "severity":severity,"detail":detail,"verified":False,"related":[]}
    prefix, kind = code.rsplit("-",1)
    field = catalog["fields"].get(prefix)
    table = catalog["tables"].get(prefix.rsplit("-",1)[0]) if prefix.endswith("-V000") else None
    system = prefix=="BS-M024-T000-V000"
    item = catalog["errors"].get(kind)
    if not item or not (field or table or system):
        return {"code":code,"title":"Unbekannte Katalogkennung","action":"Katalogversion und Originaldiagnose prüfen lassen.",
                "severity":severity,"detail":detail,"verified":False,"related":[]}
    title = field["label"] if field else (table or "Datenbanksystem")
    action = item["action"]
    if field and kind=="E006" and field["max_length"] is not None:
        action += f" Zulässige Feldlänge laut Katalog: {field['max_length']}."
    return {"code":code,"title":f"{title}: {item['de']}","cause":item["de"],"action":action,
            "field":field,"table":field["table"] if field else table,"detail":detail,"severity":severity,
            "related":[{"code":c,"field":catalog["fields"].get(c.rsplit("-",1)[0])}
                       for c in related if c!=code and catalog["fields"].get(c.rsplit("-",1)[0])],
            "verified":True}
