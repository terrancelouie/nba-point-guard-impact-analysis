# NBA Point Guard Impact Analysis | SQLite

This project extends my original mathematical investigation into NBA point guard performance, using SQL and Python to calculate impact scores, rank players, and analyze performance across five NBA seasons. Originally conducted in 2024, the project was expanded in 2026.

## Run

The database is already built. Open `nba_impact.sqlite` in a SQLite client (such as DB Browser for SQLite) and execute queries from `analysis.sql` individually, or use the SQLite command-line interface:

```sh
sqlite3 -header -column nba_impact.sqlite < analysis.sql
```

To rebuild the database and CSV outputs from the included raw tables, use Python 3 (with SQLite 3.25+):

```sh
python3 build.py
```

To regenerate the charts:

```sh
python3 -m pip install matplotlib
python3 visualize.py
```

The rebuild replaces the generated database. All analytical scoring and ranking happens in SQL; Python loads CSVs, exports query results and produces charts.

## Files

- `player_seasons.csv`: 150 raw observations extracted from old investigation.
- `all_nba_first_team.csv`: 25 First Team selections from the NBA's official historical award list.
- `schema.sql`: two tables, composite primary keys, usage-range constraint.
- `model.sql`: CTEs, partitioned window functions, scoring, ranking and award join (as reusable SQL views).
- `analysis.sql`: seven queries for sample checks, rankings, leaders, descriptive statistics, histogram frequencies and award comparisons.
- `build.py`: reproducible data import and output export, including basic validation checks.
- `visualize.py`: charts of computed SQL results.
- `rankings.csv`, `season_summary.csv`, `impact_distribution.png`, `top_ten.png`: generated outputs.

## Model

For each metric X, normalize within the sampled players in its season: (X - min(X))/(max(X) - min(X)). SQL's MIN/MAX OVER (PARTITION BY season) retains each observation while calculating its seasonal bounds. NULLIF protects against division by zero. The score is 0.5*B + 0.3*W + 0.2*U*W, where B is normalized BPM, W is normalized WS/48 and U is normalized USG%. Usage is weighted by win-share efficiency; its term is nonnegative and never directly subtracts from a score. RANK() computes both seasonal and pooled ranks using unrounded scores. The awards table is joined on player and season, not player name alone.

## Results and checks

- 150 records, 30 per season; 150 non-null scores in [0,1].
- All 150 scores reproduced the four-decimal reference scores in the original investigation.
- Mean score 0.438951; sample standard deviation 0.230871.
- James Harden (2019) ranked first at 1.0000.
- Seven of the top ten player-season records earned All-NBA First Team (70%). This is descriptive agreement, not proof of predictive validity.

## Sources and limitations

- Original mathematics investigation and recovered project materials: impact-score formula, player-season data, and reference calculations.
- NBA official All-NBA history: https://www.nba.com/news/history-all-nba-teams (season-ending years listed above; checked December 1, 2026).
- The pooled ranking compares season-relative scores, not absolute impact across eras. Point guard selection and team-specific statistics for traded players are subject to limitations in the dataset. BPM and WS/48 may overlap conceptually. The current SQL implementation focuses on impact scoring, player rankings, descriptive statistics and award comparisons.