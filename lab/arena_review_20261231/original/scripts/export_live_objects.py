#!/usr/bin/env python3
"""Export complete live schema metadata from the isolated Arena current-main test DB."""
from __future__ import annotations
import csv,json,hashlib
from pathlib import Path
import pymysql

DB='arena_main_20261231_test'
OUT=Path('/home/user/BetreuungsSystem_Arena_Review_20261231/analysis/live_objects')
OUT.mkdir(parents=True,exist_ok=True)
conn=pymysql.connect(host='127.0.0.1',port=3308,user='root',password='',database=DB,
                     cursorclass=pymysql.cursors.DictCursor,autocommit=True)
queries={
 'tables':"SELECT TABLE_NAME,TABLE_TYPE,ENGINE,TABLE_COLLATION,TABLE_ROWS,CREATE_OPTIONS FROM information_schema.TABLES WHERE TABLE_SCHEMA=%s ORDER BY TABLE_NAME",
 'columns':"SELECT TABLE_NAME,COLUMN_NAME,ORDINAL_POSITION,COLUMN_DEFAULT,IS_NULLABLE,DATA_TYPE,CHARACTER_MAXIMUM_LENGTH,NUMERIC_PRECISION,NUMERIC_SCALE,COLUMN_TYPE,COLUMN_KEY,EXTRA,GENERATION_EXPRESSION FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=%s ORDER BY TABLE_NAME,ORDINAL_POSITION",
 'table_constraints':"SELECT TABLE_NAME,CONSTRAINT_NAME,CONSTRAINT_TYPE,ENFORCED FROM information_schema.TABLE_CONSTRAINTS WHERE TABLE_SCHEMA=%s ORDER BY TABLE_NAME,CONSTRAINT_NAME",
 'key_columns':"SELECT TABLE_NAME,CONSTRAINT_NAME,ORDINAL_POSITION,COLUMN_NAME,REFERENCED_TABLE_NAME,REFERENCED_COLUMN_NAME FROM information_schema.KEY_COLUMN_USAGE WHERE TABLE_SCHEMA=%s ORDER BY TABLE_NAME,CONSTRAINT_NAME,ORDINAL_POSITION",
 'referential_constraints':"SELECT CONSTRAINT_NAME,UNIQUE_CONSTRAINT_NAME,MATCH_OPTION,UPDATE_RULE,DELETE_RULE,TABLE_NAME,REFERENCED_TABLE_NAME FROM information_schema.REFERENTIAL_CONSTRAINTS WHERE CONSTRAINT_SCHEMA=%s ORDER BY CONSTRAINT_NAME",
 'indexes':"SELECT TABLE_NAME,INDEX_NAME,NON_UNIQUE,SEQ_IN_INDEX,COLUMN_NAME,SUB_PART,NULLABLE,INDEX_TYPE FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=%s ORDER BY TABLE_NAME,INDEX_NAME,SEQ_IN_INDEX",
 'triggers':"SELECT TRIGGER_NAME,EVENT_MANIPULATION,EVENT_OBJECT_TABLE,ACTION_TIMING,ACTION_STATEMENT,ACTION_ORIENTATION,SQL_MODE,DEFINER,CHARACTER_SET_CLIENT,COLLATION_CONNECTION,DATABASE_COLLATION FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA=%s ORDER BY EVENT_OBJECT_TABLE,TRIGGER_NAME",
 'routines':"SELECT ROUTINE_NAME,ROUTINE_TYPE,DATA_TYPE,ROUTINE_DEFINITION,IS_DETERMINISTIC,SQL_DATA_ACCESS,SECURITY_TYPE,CREATED,LAST_ALTERED,DEFINER,CHARACTER_SET_CLIENT,COLLATION_CONNECTION,DATABASE_COLLATION FROM information_schema.ROUTINES WHERE ROUTINE_SCHEMA=%s ORDER BY ROUTINE_TYPE,ROUTINE_NAME",
 'views':"SELECT TABLE_NAME,VIEW_DEFINITION,CHECK_OPTION,IS_UPDATABLE,DEFINER,SECURITY_TYPE FROM information_schema.VIEWS WHERE TABLE_SCHEMA=%s ORDER BY TABLE_NAME",
 'integrity_tables':"SELECT * FROM db_integrity_tables ORDER BY table_id",
 'integrity_fields':"SELECT * FROM db_integrity_fields ORDER BY table_id,field_id",
 'integrity_objects':"SELECT * FROM db_integrity_objects ORDER BY object_kind,object_scope,object_name",
}
summary={'commit':'f2c705133ec91236bcebfe9b233b92056f4669e1','database':DB,'mysql_version':'8.4.13','queries':{}}
try:
 with conn.cursor() as cur:
  for name,q in queries.items():
   cur.execute(q,(DB,)) if '%s' in q else cur.execute(q); rows=cur.fetchall(); summary['queries'][name]={'rows':len(rows),'columns':list(rows[0].keys()) if rows else []}
   (OUT/(name+'.json')).write_text(json.dumps(rows,ensure_ascii=False,indent=2,default=str),encoding='utf-8')
   if rows:
    with (OUT/(name+'.csv')).open('w',encoding='utf-8',newline='') as h:
     w=csv.DictWriter(h,fieldnames=list(rows[0].keys()),extrasaction='ignore');w.writeheader();w.writerows(rows)
  cur.execute("SELECT TABLE_TYPE,COUNT(*) AS n FROM information_schema.TABLES WHERE TABLE_SCHEMA=%s GROUP BY TABLE_TYPE",(DB,)); table_types=cur.fetchall()
  cur.execute("SELECT ROUTINE_TYPE,COUNT(*) AS n FROM information_schema.ROUTINES WHERE ROUTINE_SCHEMA=%s GROUP BY ROUTINE_TYPE",(DB,)); routine_types=cur.fetchall()
  cur.execute("SELECT COUNT(*) AS n FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA=%s",(DB,)); triggers=cur.fetchone()['n']
  cur.execute("SELECT COUNT(*) AS n FROM db_integrity_tables"); registered_tables=cur.fetchone()['n']
  cur.execute("SELECT COUNT(*) AS n FROM db_integrity_fields"); registered_fields=cur.fetchone()['n']
  cur.execute("SELECT COUNT(*) AS n FROM db_integrity_objects"); registered_objects=cur.fetchone()['n']
  summary['counts']={'table_types':table_types,'routine_types':routine_types,'triggers':triggers,
                     'registered_tables':registered_tables,'registered_fields':registered_fields,'registered_objects':registered_objects}
finally:
 conn.close()
(OUT/'summary.json').write_text(json.dumps(summary,ensure_ascii=False,indent=2,default=str),encoding='utf-8')
print(json.dumps(summary['counts'],ensure_ascii=False,indent=2,default=str))
