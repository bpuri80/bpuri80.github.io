"""Shared helper: build an in-memory SQLite copy of the Chinook database."""
import sqlite3


def load_chinook(path="Chinook_Sqlite.sql"):
    raw = open(path, "rb").read()
    enc = "utf-16" if raw[:2] in (b"\xff\xfe", b"\xfe\xff") else "utf-8-sig"
    con = sqlite3.connect(":memory:")
    con.executescript(raw.decode(enc))
    return con


if __name__ == "__main__":
    con = load_chinook()
    for (t,) in con.execute("SELECT name FROM sqlite_master WHERE type='table'").fetchall():
        cols = [r[1] for r in con.execute(f"PRAGMA table_info([{t}])")]
        n = con.execute(f"SELECT COUNT(*) FROM [{t}]").fetchone()[0]
        print(f"{t} ({n} rows): {', '.join(cols)}")
    print(con.execute("SELECT MIN(InvoiceDate), MAX(InvoiceDate), ROUND(SUM(Total),2) FROM Invoice").fetchone())
