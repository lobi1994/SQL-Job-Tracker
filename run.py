"""Rebuild tracker.db from schema.sql + seed.sql + views.sql and print the results of queries.sql."""
import sqlite3
from pathlib import Path

HERE = Path(__file__).parent
DB = HERE / "tracker.db"


def print_table(cur):
    cols = [d[0] for d in cur.description]
    rows = [["" if v is None else str(v) for v in r] for r in cur.fetchall()]
    widths = [max(len(x) for x in col) for col in zip(cols, *rows)]
    line = lambda vals: "  ".join(v.ljust(w) for v, w in zip(vals, widths))
    print(line(cols))
    print("  ".join("-" * w for w in widths))
    for r in rows:
        print(line(r))
    print()


def main():
    DB.unlink(missing_ok=True)
    con = sqlite3.connect(DB)
    con.executescript((HERE / "schema.sql").read_text(encoding="utf-8"))
    con.executescript((HERE / "seed.sql").read_text(encoding="utf-8"))
    con.executescript((HERE / "views.sql").read_text(encoding="utf-8"))
    con.commit()
    print(f"Built {DB.name}\n")

    blocks = (HERE / "queries.sql").read_text(encoding="utf-8").split("\n\n")
    for block in blocks:
        lines = block.strip().splitlines()
        title = lines[0].lstrip("- ").strip()
        sql = "\n".join(l for l in lines if not l.lstrip().startswith("--"))
        print(f"== {title} ==")
        print_table(con.execute(sql))
    con.close()


if __name__ == "__main__":
    main()
