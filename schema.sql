CREATE TABLE player_seasons (
    player TEXT NOT NULL,
    season INTEGER NOT NULL,
    bpm REAL NOT NULL,
    ws48 REAL NOT NULL,
    usg REAL NOT NULL CHECK (usg BETWEEN 0 AND 100),
    PRIMARY KEY (player, season)
);
CREATE TABLE all_nba_first_team (
    player TEXT NOT NULL,
    season INTEGER NOT NULL,
    PRIMARY KEY (player, season)
);
