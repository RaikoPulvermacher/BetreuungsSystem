#!/usr/bin/env python3
"""Disposable CI benchmark; never run against real data or a production database."""
from __future__ import annotations
import json, os, pathlib, re, statistics, subprocess
from datetime import datetime, timezone

DBS = {"guarded": "bench_guarded_test", "unguarded": "bench_unguarded_test"}
ROOT = pathlib.Path(__file__).resolve().parents[1]
OUT = ROOT / "benchmark-results"
OUT.mkdir(exist_ok=True)
assert os.environ.get("GITHUB_ACTIONS") == "true", "CI-only benchmark"
assert os.environ.get("MYSQL_HOST") == "127.0.0.1", "isolated localhost service only"
CLI = ["mysql", "--protocol=TCP", "--host=127.0.0.1", "--port="+os.environ.get("MYSQL_PORT","3306"), "--user="+os.environ.get("MYSQL_USER","root"), "--default-character-set=utf8mb4", "--batch", "--skip-column-names"]

def q(db, sql, error=None):
    assert db is None or db in DBS.values()
    r = subprocess.run(CLI+([db] if db else []), input="SET time_zone='+00:00';\n"+sql, text=True, capture_output=True, timeout=180)
    if error:
        if r.returncode==0 or error not in r.stderr: raise RuntimeError(f"Expected {error}, rc={r.returncode}, stderr={r.stderr}")
        print("EXPECTED_NEGATIVE",db,r.stderr.strip(),flush=True)
        return r.stderr.strip()
    if r.returncode: raise RuntimeError(f"mysql failed: {db}: {r.stderr.strip()} (SQL prefix {sql[:160]!r})")
    return r.stdout.strip()

def uid(n): return f"12345678-1234-1234-1234-{n:012d}"
def lit(s): return "'"+s+"'"
def row(*xs): return "("+",".join(str(x) if isinstance(x,int) else lit(x) for x in xs)+")"
org,user,actor,denied_user,denied,client,case,account=map(uid,range(1,9))
seed = f"""
INSERT INTO organizations (organization_id,name) VALUES {row(org,'Synthetic benchmark')};
INSERT INTO users (user_id,login_name) VALUES {row(user,'benchmark-allowed')},{row(denied_user,'benchmark-denied')};
INSERT INTO memberships (organization_id,membership_id,user_id,role_code) VALUES {row(org,actor,user,'tester')},{row(org,denied,denied_user,'tester')};
INSERT INTO clients (organization_id,client_id,display_name) VALUES {row(org,client,'Synthetic ledger case')};
INSERT INTO cases (organization_id,case_id,client_id,title) VALUES {row(org,case,client,'Synthetic case')};
INSERT INTO case_permissions (organization_id,case_id,membership_id,permission_code,valid_from) VALUES {row(org,case,actor,'finance.ledger.write','2020-01-01')};
INSERT INTO client_financial_accounts (organization_id,case_id,client_id,account_id,account_label,valid_from,recorded_by) VALUES {row(org,case,client,account,'Synthetic account','2020-01-01',actor)};
"""
LEDGER="INSERT INTO client_ledger_entries (organization_id,case_id,client_id,account_id,entry_id,booked_on,amount_minor,recorded_by) VALUES "
CLIENTS="INSERT INTO clients(organization_id,client_id,display_name) VALUES "

def ledger_row(n,who=actor): return row(org,case,client,account,uid(n),'2026-12-27',100,who)

def setup():
    # Fail closed if tables or schemas already exist. Never DROP a DATABASE.
    for db in DBS.values():
        q(None, f"CREATE DATABASE `{db}` CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;")
        files = sorted((ROOT/"database/migrations").glob("*.sql"))
        assert [int(f.name[:3]) for f in files] == list(range(1,26))
        for f in files:
            q(db,f.read_text(encoding="utf-8"))
        integrity=q(db,"CALL db_self_check(TRUE);")
        assert integrity.splitlines()[-1]=="PASS\t170\t1819\t0", integrity[-500:]
        q(db,seed)
        assert q(db,f"SELECT fact_has_permission('{org}','{case}','{actor}','finance.ledger.write'),fact_has_permission('{org}','{case}','{denied}','finance.ledger.write');")=="1\t0"
        print("SCHEMA_INITIAL",db,integrity.splitlines()[-1],flush=True)
    metadata="SELECT TABLE_NAME, COLUMN_NAME, COLUMN_TYPE, IS_NULLABLE, COALESCE(COLUMN_DEFAULT,'NULL'), EXTRA FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() ORDER BY TABLE_NAME,ORDINAL_POSITION;"
    assert q(DBS['guarded'],metadata)==q(DBS['unguarded'],metadata), "column schemas differ"
    constraint_query="SELECT TABLE_NAME,CONSTRAINT_NAME,CONSTRAINT_TYPE FROM information_schema.TABLE_CONSTRAINTS WHERE TABLE_SCHEMA=DATABASE() ORDER BY TABLE_NAME,CONSTRAINT_NAME;"
    assert q(DBS['guarded'],constraint_query)==q(DBS['unguarded'],constraint_query), "constraints differ"
    names=q(DBS['unguarded'],"SELECT TRIGGER_NAME FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA=DATABASE() ORDER BY TRIGGER_NAME;").splitlines()
    assert len(names)==829 and all(re.fullmatch(r"[A-Za-z0-9_]+",n) for n in names)
    # Intentional negative control: only the disposable baseline loses triggers;
    # all native PK/FK/UNIQUE/CHECK constraints and the session settings stay enabled.
    q(DBS['unguarded'],"\n".join(f"DROP TRIGGER `{n}`;" for n in names))
    counts={mode:int(q(db,"SELECT COUNT(*) FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA=DATABASE();")) for mode,db in DBS.items()}
    assert counts=={"guarded":829,"unguarded":0},counts
    assert q(DBS['guarded'],metadata)==q(DBS['unguarded'],metadata)
    assert q(DBS['guarded'],constraint_query)==q(DBS['unguarded'],constraint_query)
    for mode,db in DBS.items():
        assert q(db,"SELECT @@SESSION.foreign_key_checks,@@SESSION.unique_checks;")=="1\t1"
    print("TRIGGER_COUNTS",json.dumps(counts),flush=True)
    return counts

def negative_controls():
    sql=f"START TRANSACTION; SET SESSION foreign_key_checks=0; {CLIENTS}{row(org,uid(900001),'Negative fixture')}; ROLLBACK;"
    err1=q(DBS['guarded'],sql,error="BS-M001-T004-V000-E001")
    q(DBS['unguarded'],sql)
    sql=f"START TRANSACTION; {LEDGER}{ledger_row(900002,denied)}; ROLLBACK;"
    err2=q(DBS['guarded'],sql,error="PROFILE_WRITE_FORBIDDEN")
    q(DBS['unguarded'],sql)
    # Both negative-control writes were rolled back in their isolated sessions.
    for db in DBS.values():
        assert q(db, f"SELECT COUNT(*) FROM clients WHERE client_id='{uid(900001)}';")=='0'
        assert q(db, f"SELECT COUNT(*) FROM client_ledger_entries WHERE entry_id='{uid(900002)}';")=='0'
    print("NEGATIVE_CONTROL: guarded rejected disabled FK and unauthorized ledger insert; no-trigger baseline accepted both then rolled back",flush=True)
    return [err1,err2]

def timed(label, body):
    # Server wall-clock spans SQL statements on the SAME connection (includes
    # each SQL round trip/autocommit, not client start-up or post-check queries).
    return f"SET @bench_started=NOW(6);\n{body}\nSELECT '{label}',TIMESTAMPDIFF(MICROSECOND,@bench_started,NOW(6));\n"

SINGLE=200
BATCH=2000
ROUNDS=7
ROWS={"client_single_insert":SINGLE,"client_single_update":SINGLE,"client_single_delete":SINGLE,"client_batch_insert":BATCH,"client_batch_update":BATCH,"client_batch_delete":BATCH,"ledger_single_insert":SINGLE,"ledger_batch_insert":BATCH,"ledger_read_50":50}

def workload(round_no):
    parts=[]
    for name,count,offset,single in [("single",SINGLE,0,True),("batch",BATCH,1000,False)]:
        ids=range(100000+round_no*10000+offset,100000+round_no*10000+offset+count)
        rows=[row(org,uid(i),'Synthetic client') for i in ids]
        lo,hi=uid(ids.start),uid(ids.stop-1)
        where=f"organization_id='{org}' AND client_id BETWEEN '{lo}' AND '{hi}'"
        pred=lambda i:f"organization_id='{org}' AND client_id='{uid(i)}'"
        insert="\n".join(CLIENTS+x+';' for x in rows) if single else CLIENTS+','.join(rows)+';'
        update="\n".join("UPDATE clients SET display_name='Changed synthetic' WHERE "+pred(i)+';' for i in ids) if single else "UPDATE clients SET display_name='Changed synthetic' WHERE "+where+';'
        delete="\n".join("DELETE FROM clients WHERE "+pred(i)+';' for i in ids) if single else 'DELETE FROM clients WHERE '+where+';'
        parts += [timed(f"client_{name}_insert",insert), f"SELECT 'verify_{name}_insert',COUNT(*) FROM clients WHERE {where};", timed(f"client_{name}_update",update), f"SELECT 'verify_{name}_update',COUNT(*) FROM clients WHERE {where} AND display_name='Changed synthetic';", timed(f"client_{name}_delete",delete), f"SELECT 'verify_{name}_delete',COUNT(*) FROM clients WHERE {where};"]
    for name,count,offset,single in [("single",SINGLE,0,True),("batch",BATCH,1000,False)]:
        ids=range(300000+round_no*10000+offset,300000+round_no*10000+offset+count)
        entries=[ledger_row(i) for i in ids]
        body="\n".join(LEDGER+x+';' for x in entries) if single else LEDGER+','.join(entries)+';'
        parts.append(timed(f"ledger_{name}_insert",body))
        parts.append(f"SELECT 'verify_ledger_{name}',COUNT(*) FROM client_ledger_entries WHERE organization_id='{org}' AND case_id='{case}' AND client_id='{client}' AND account_id='{account}' AND entry_id BETWEEN '{uid(ids.start)}' AND '{uid(ids.stop-1)}';")
    # Read-only aggregation; triggers don't fire, both data sets have identical size.
    parts.append(timed("ledger_read_50", "\n".join(f"SELECT SUM(amount_minor) INTO @balance FROM client_ledger_entries WHERE organization_id='{org}' AND case_id='{case}' AND client_id='{client}' AND account_id='{account}';" for _ in range(50))))
    parts.append("SELECT 'verify_balance',@balance;")
    return "\n".join(parts)

def run_round(mode,i):
    result=q(DBS[mode],workload(i))
    rows=dict((k,int(v)) for k,v in (line.split('\t') for line in result.splitlines()))
    for name,count in [('single',SINGLE),('batch',BATCH)]:
        assert rows[f'verify_{name}_insert']==count and rows[f'verify_{name}_update']==count and rows[f'verify_{name}_delete']==0, rows
        assert rows[f'verify_ledger_{name}']==count, rows
    assert rows['verify_balance']==100*(i+1)*(SINGLE+BATCH), rows
    samples={k:rows[k] for k in ROWS}
    assert all(v>0 for v in samples.values()),samples
    print("SAMPLE",json.dumps({"mode":mode,"round":i,"warmup":i==0,"microseconds":samples}),flush=True)
    return samples

def main():
    config=q(None,"SELECT VERSION(),@@innodb_flush_log_at_trx_commit,@@sync_binlog,@@log_bin,@@innodb_buffer_pool_size;")
    assert config.startswith("8.4."),config
    print("MYSQL_CONFIG",config,flush=True)
    counts=setup()
    negatives=negative_controls()
    measurements={m:[] for m in DBS}
    for i in range(ROUNDS+1):
        # AB/BA alternating order to reduce systematic warm-up / scheduling bias.
        for mode in (list(DBS) if i%2==0 else list(reversed(DBS))):
            value=run_round(mode,i)
            if i: measurements[mode].append(value)
    expected=(ROUNDS+1)*(SINGLE+BATCH)
    for mode,db in DBS.items():
        assert q(db,"SELECT COUNT(*),SUM(amount_minor) FROM client_ledger_entries;")==f"{expected}\t{100*expected}"
        assert q(db,"SELECT COUNT(*) FROM clients;")=="1"
    final=q(DBS['guarded'],"CALL db_self_check(TRUE);")
    assert final.splitlines()[-1]=="PASS\t170\t1819\t0",final[-1000:]
    result={"timestamp_utc":datetime.now(timezone.utc).isoformat(),"git_sha":os.environ.get('GITHUB_SHA'),"mysql_config":config.split('\t'),"triggers":counts,"rounds":ROUNDS,"warmup_rounds":1,"expected_negative_errors":negatives,"units":ROWS,"raw_microseconds":measurements,"final_guarded_integrity":final.splitlines()[-1],"summary":{}}
    for k,n in ROWS.items():
        a=[x[k]/1000 for x in measurements['guarded']]; b=[x[k]/1000 for x in measurements['unguarded']]
        ma,mb=statistics.median(a),statistics.median(b)
        entry={"units":n,"guarded_ms":round(ma,3),"unguarded_ms":round(mb,3),"delta_ms":round(ma-mb,3),"delta_pct":round((ma/mb-1)*100,2),"guarded_range_ms":[round(min(a),3),round(max(a),3)],"unguarded_range_ms":[round(min(b),3),round(max(b),3)],"paired_ratio_median":round(statistics.median(x/y for x,y in zip(a,b)),4)}
        result['summary'][k]=entry
        print("RESULT",k,json.dumps(entry),flush=True)
    (OUT/'results.json').write_text(json.dumps(result,indent=2),encoding='utf-8')
    lines=["# Trigger benchmark (synthetic MySQL CI)","",f"MySQL: {config}; guarded 829 triggers; baseline 0; {ROUNDS} measured paired rounds + 1 warmup. Native constraints enabled in both. Individual writes autocommit; batch writes one statement/transaction. Median elapsed wall-clock time per workload, including local SQL roundtrips and commits; not CPU-only or production throughput.","", "| Workload | Units | With triggers ms | Without triggers ms | Delta ms | Delta % |", "|---|---:|---:|---:|---:|---:|"]
    for k,e in result['summary'].items(): lines.append(f"| {k} | {e['units']} | {e['guarded_ms']} | {e['unguarded_ms']} | {e['delta_ms']} | {e['delta_pct']} |")
    lines += ["", "Negative controls: only guarded DB rejected disabled integrity checks and unauthorized ledger write. Baseline is deliberately less safe, NOT an equivalent application-centric implementation. No production data. Single shared CI host; no load/concurrency or full end-to-end benchmark.", "", f"Final guarded schema integrity: `{result['final_guarded_integrity']}`."]
    (OUT/'summary.md').write_text('\n'.join(lines)+'\n',encoding='utf-8')
    print('FINAL',result['final_guarded_integrity'],flush=True)

if __name__=='__main__': main()
