"""Run every query in queries.sql against the Chinook database.

Run: python run_queries.py              (prints results)
     python run_queries.py > results.txt
"""
import re

from db import load_chinook

con = load_chinook()
sql = open("queries.sql", encoding="utf-8").read()

for stmt in [s.strip() for s in sql.split(";") if s.strip()]:
    if not re.sub(r"--.*", "", stmt).strip():
        continue  # comment-only fragment
    title = re.search(r"-- (Q\d+\..*)", stmt)
    cur = con.execute(stmt)
    print("\n" + (title.group(1) if title else "Query"))
    print(" | ".join(d[0] for d in cur.description))
    for row in cur.fetchall():
        print(" | ".join(str(v) for v in row))
