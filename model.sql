-- Calculate min/max across the 30 sampled players in each season.
CREATE VIEW impact_scores AS
WITH bounds AS (
    SELECT *,
        MIN(bpm) OVER (PARTITION BY season) AS min_bpm,
        MAX(bpm) OVER (PARTITION BY season) AS max_bpm,
        MIN(ws48) OVER (PARTITION BY season) AS min_ws,
        MAX(ws48) OVER (PARTITION BY season) AS max_ws,
        MIN(usg) OVER (PARTITION BY season) AS min_usg,
        MAX(usg) OVER (PARTITION BY season) AS max_usg
    FROM player_seasons
), normalized AS (
    SELECT player, season, bpm, ws48, usg,
        (bpm-min_bpm)/NULLIF(max_bpm-min_bpm,0) AS b,
        (ws48-min_ws)/NULLIF(max_ws-min_ws,0) AS w,
        (usg-min_usg)/NULLIF(max_usg-min_usg,0) AS u
    FROM bounds
), scored AS (
    SELECT *, 0.5*b + 0.3*w + 0.2*u*w AS impact_score
    FROM normalized
)
SELECT *,
    RANK() OVER (PARTITION BY season ORDER BY impact_score DESC) AS season_rank,
    RANK() OVER (ORDER BY impact_score DESC) AS overall_rank
FROM scored;

CREATE VIEW impact_with_awards AS
SELECT i.*, CASE WHEN a.player IS NULL THEN 0 ELSE 1 END AS first_team
FROM impact_scores i
LEFT JOIN all_nba_first_team a
    ON i.player=a.player AND i.season=a.season;
