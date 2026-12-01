# NBA Point Guard Impact Analysis | SQLite

A SQL extension of a prior mathematics investigation. This project ranks 150 sampled NBA point guard player-seasons (30 per year; season-ending years 2019, 2021, 2022, 2023 and 2024).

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

- `player_seasons.csv`: 150 raw observations extracted from the supplied reconstruction, pages 18–22.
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
- All 150 scores reproduced the four-decimal reference scores in the reconstruction.
- Mean score 0.438951; sample standard deviation 0.230871.
- James Harden (2019) ranked first at 1.0000.
- Seven of the top ten player-season records earned All-NBA First Team (70%). This is descriptive agreement, not proof of predictive validity.

## Sources and limitations

- User-supplied `CompleteMathIAReconstruction.pdf`, pages 15–22: recovered formula, reconstructed inputs and reference results. The 2023 sample is the corrected reconstruction, not the originally duplicated 2024 table. The other years were preserved as supplied; raw NBA statistics and eligibility have not been independently audited. Corrected the 2019 spelling of Shai Gilgeous-Alexander to match the other seasons; player names use the ASCII spellings in the source tables.
- NBA official All-NBA history: https://www.nba.com/news/history-all-nba-teams (season-ending years listed above; checked December 1, 2026).
- The pooled ranking compares season-relative scores, not absolute impact across eras. The selection of point guards and use of team-stint statistics for some traded players follow the reconstruction and are not uniform verified eligibility rules. BPM and WS/48 may overlap conceptually. The original IA regression could not be recovered and is not represented as part of this SQL project.
