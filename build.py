"""Rebuild the database and export SQL results; Python handles I/O only."""
import csv
import sqlite3
from pathlib import Path

ROOT = Path(__file__).resolve().parent

def build():
    db = ROOT / "nba_impact.sqlite"
    if db.exists():
        db.unlink()
    with sqlite3.connect(db) as con:
        con.executescript((ROOT / "schema.sql").read_text())
        for table, columns in [("player_seasons", 5), ("all_nba_first_team", 2)]:
            with (ROOT / (table + ".csv")).open(newline="") as f:
                reader = csv.reader(f)
                next(reader)
                con.executemany(f"INSERT INTO {table} VALUES ({','.join('?' for _ in range(columns))})", reader)
        con.executescript((ROOT / "model.sql").read_text())
        for name, query in [("rankings", "SELECT * FROM impact_with_awards ORDER BY overall_rank, player, season"),
                            ("season_summary", "SELECT season, COUNT(*) AS n, AVG(impact_score) AS mean, (SUM(impact_score*impact_score)-SUM(impact_score)*SUM(impact_score)/COUNT(*))/(COUNT(*)-1) AS sample_variance FROM impact_scores GROUP BY season ORDER BY season")]:
            cur = con.execute(query)
            with (ROOT / (name + ".csv")).open("w", newline="") as f:
                csv.writer(f).writerows([[d[0] for d in cur.description], *cur.fetchall()])
        assert con.execute("SELECT COUNT(*) FROM impact_scores").fetchone()[0] == 150
        assert con.execute("SELECT COUNT(*) FROM impact_scores WHERE impact_score IS NULL OR impact_score < 0 OR impact_score > 1").fetchone()[0] == 0
        assert con.execute("SELECT COUNT(*) FROM (SELECT season FROM player_seasons GROUP BY season HAVING COUNT(*)=30)").fetchone()[0] == 5
    print("Built", db)

if __name__ == "__main__":
    build()
