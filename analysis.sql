-- 1. Check sample size and normalization ranges.
SELECT season, COUNT(*) AS records, MIN(bpm), MAX(bpm),
       MIN(ws48), MAX(ws48), MIN(usg), MAX(usg)
FROM player_seasons GROUP BY season ORDER BY season;

-- 2. Top ten player-seasons (rank on unrounded scores).
SELECT overall_rank, player, season, ROUND(impact_score,4) AS impact,
       first_team
FROM impact_with_awards ORDER BY overall_rank, player, season LIMIT 10;

-- 3. Seasonal leaders.
SELECT season, player, ROUND(impact_score,4) AS impact
FROM impact_scores WHERE season_rank=1 ORDER BY season;

-- 4. Distribution summary; sample variance via sums of squares.
SELECT season, COUNT(*) AS n, AVG(impact_score) AS mean,
       MIN(impact_score) AS minimum, MAX(impact_score) AS maximum,
       (SUM(impact_score*impact_score)-SUM(impact_score)*SUM(impact_score)/COUNT(*))
       /NULLIF(COUNT(*)-1,0) AS sample_variance
FROM impact_scores GROUP BY season ORDER BY season;

-- 5. Histogram bins: [0,.1), [.1,.2), ... [.9,1].
WITH RECURSIVE bins(bin) AS (
    SELECT 0 UNION ALL SELECT bin+1 FROM bins WHERE bin<9
), counts AS (
    SELECT MIN(9,CAST(impact_score*10 AS INTEGER)) AS bin, COUNT(*) AS n
    FROM impact_scores GROUP BY 1
)
SELECT bins.bin/10.0 AS lower_bound, (bins.bin+1)/10.0 AS upper_bound,
       COALESCE(counts.n,0) AS frequency
FROM bins LEFT JOIN counts USING(bin) ORDER BY bins.bin;

-- 6. First-team recognition among the ten highest-scoring records.
WITH top_ten AS (
    SELECT * FROM impact_with_awards ORDER BY overall_rank, player, season LIMIT 10
)
SELECT COUNT(*) AS seasons, SUM(first_team) AS first_team_count,
       100.0*AVG(first_team) AS first_team_pct FROM top_ten;

-- 7. Compare first-team recipients with other sampled players.
SELECT first_team, COUNT(*) AS n, AVG(impact_score) AS mean_impact
FROM impact_with_awards GROUP BY first_team;
