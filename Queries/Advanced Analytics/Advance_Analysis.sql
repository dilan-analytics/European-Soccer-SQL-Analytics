-- 4  :  ADVANCED ANALYTICS  (Window Functions)

-- 4.1  Rank teams by total goals scored within each season

WITH season_goals AS (
    SELECT season, home_team_api_id AS team_id, SUM(home_team_goal) AS goals
    FROM Match GROUP BY season, home_team_api_id
    UNION ALL
    SELECT season, away_team_api_id, SUM(away_team_goal)
    FROM Match GROUP BY season, away_team_api_id
),
totals AS (
    SELECT t.team_long_name, sg.season, SUM(sg.goals) AS total_goals
    FROM season_goals sg
    JOIN Team t ON sg.team_id = t.team_api_id
    GROUP BY t.team_long_name, sg.season
)
SELECT
    team_long_name,
    season,
    total_goals,
    RANK() OVER (PARTITION BY season ORDER BY total_goals DESC) AS season_rank
FROM totals
ORDER BY season, season_rank
LIMIT 80;

-- 4.2  Each team's single best season ever

WITH season_goals AS (
    SELECT season, home_team_api_id AS team_id, SUM(home_team_goal) AS goals
    FROM Match GROUP BY season, home_team_api_id
    UNION ALL
    SELECT season, away_team_api_id, SUM(away_team_goal)
    FROM Match GROUP BY season, away_team_api_id
),
totals AS (
    SELECT t.team_long_name, t.team_api_id, sg.season, SUM(sg.goals) AS total_goals
    FROM season_goals sg
    JOIN Team t ON sg.team_id = t.team_api_id
    GROUP BY t.team_long_name, t.team_api_id, sg.season
),
ranked AS (
    SELECT
        team_long_name,
        season,
        total_goals,
        ROW_NUMBER() OVER (PARTITION BY team_api_id ORDER BY total_goals DESC) AS rn
    FROM totals
)
SELECT team_long_name, season AS best_season, total_goals
FROM ranked
WHERE rn = 1
ORDER BY total_goals DESC
LIMIT 25;


-- 4.3  Season-over-season change in avg goals (LAG function)

WITH season_avg AS (
    SELECT
        season,
        ROUND(AVG((home_team_goal + away_team_goal) * 1.0), 3) AS avg_goals
    FROM Match
    GROUP BY season
)
SELECT
    season,
    avg_goals,
    LAG(avg_goals) OVER (ORDER BY season)                           AS prev_season,
    ROUND(avg_goals - LAG(avg_goals) OVER (ORDER BY season), 3)     AS change
FROM season_avg
ORDER BY season;


-- 4.4  Cumulative goals per stage within a season

WITH stage_goals AS (
    SELECT
        season,
        stage,
        SUM(home_team_goal + away_team_goal) AS goals_this_stage
    FROM Match
    GROUP BY season, stage
)
SELECT
    season,
    stage,
    goals_this_stage,
    SUM(goals_this_stage) OVER (
        PARTITION BY season
        ORDER BY stage
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_goals
FROM stage_goals
ORDER BY season, stage;


-- 4.5  Player rating journey — track one player over all seasons choose lionel messi

SELECT
    p.player_name,
    pa.date,
    pa.overall_rating,
    pa.potential,
    LAG(pa.overall_rating) OVER (
        PARTITION BY pa.player_api_id ORDER BY pa.date
    )                                                               AS prev_rating,
    pa.overall_rating - LAG(pa.overall_rating) OVER (
        PARTITION BY pa.player_api_id ORDER BY pa.date
    )                                                               AS rating_change
FROM Player_Attributes pa
JOIN Player p ON pa.player_api_id = p.player_api_id
WHERE p.player_name = 'Lionel Messi'
ORDER BY pa.date;

-- 4.6  Percentile rank of all players by overall rating
WITH latest_rating AS (

    SELECT
        pa.*,
        ROW_NUMBER() OVER (
            PARTITION BY player_api_id
            ORDER BY date DESC
        ) AS rn
    FROM Player_Attributes pa
)

SELECT
    p.player_name,
    lr.overall_rating,
    ROUND(
        PERCENT_RANK() OVER (
            ORDER BY lr.overall_rating
        ) * 100,
        1
    ) AS percentile
FROM latest_rating lr
JOIN Player p
    ON lr.player_api_id = p.player_api_id
WHERE lr.rn = 1
AND lr.overall_rating IS NOT NULL
ORDER BY lr.overall_rating DESC
LIMIT 50;


-- 4.7  Moving average of goals — 3-season rolling window

WITH season_avg AS (
    SELECT
        season,
        ROUND(AVG((home_team_goal + away_team_goal) * 1.0), 3) AS avg_goals
    FROM Match
    GROUP BY season
)
SELECT
    season,
    avg_goals,
    ROUND(AVG(avg_goals) OVER (
        ORDER BY season
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ), 3)                                                           AS Rolling_3_Seasons_Average
FROM season_avg
ORDER BY season;


