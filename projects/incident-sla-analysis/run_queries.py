"""Load incidents.csv into SQLite and run every query in queries.sql.

Run: python run_queries.py            (prints results)
     python run_queries.py > results.txt
"""
import csv
import re
import sqlite3

con = sqlite3.connect(":memory:")
con.execute("""CREATE TABLE incidents (
    incident_id TEXT, application TEXT, app_category TEXT, is_gxp INTEGER, priority TEXT,
    root_cause TEXT, assignment_group TEXT, opened_at TEXT, resolved_at TEXT,
    resolution_hours REAL, sla_hours REAL, reopened INTEGER)""")
with open("incidents.csv", encoding="utf-8") as f:
    r = csv.reader(f)
    next(r)
    con.executemany("INSERT INTO incidents VALUES (?,?,?,?,?,?,?,?,?,?,?,?)", r)

sql = open("queries.sql", encoding="utf-8").read()
for stmt in [s.strip() for s in sql.split(";") if s.strip()]:
    title = re.search(r"-- (Q\d+\..*)", stmt)
    if not re.sub(r"--.*", "", stmt).strip():
        continue  # comment-only fragment
    cur = con.execute(stmt)
    print("\n" + (title.group(1) if title else "Query"))
    cols = [d[0] for d in cur.description]
    print(" | ".join(cols))
    for row in cur.fetchall():
        print(" | ".join(str(v) for v in row))
