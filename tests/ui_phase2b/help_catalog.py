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
        fields[code] = {"table":table,"column":column,"label":LABELS.get(column,column.replace("_"," ")),
                        "label_kind":"friendly" if column in LABELS else "technical",
                        "type":typ,"max_length":int(maxlen) if maxlen else None,
                        "nullable":nullable=="1","generated":generated=="1"}
    return {"errors":errors,"tables":tables,"fields":fields}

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
