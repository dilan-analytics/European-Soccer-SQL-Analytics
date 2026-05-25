--   MODULE 6  :  BONUS CHALLENGE QUERIES
--   Professional-grade questions with creative SQL solutions

-- 6.1  Most entertaining team to watch(highest avg total goals in matches they play, min 50 games)

WITH all_matches AS (
    SELECT home_team_api_id AS team_id, home_team_goal + away_team_goal AS total_goals
    FROM Match
    UNION ALL
    SELECT away_team_api_id, home_team_goal + away_team_goal
    FROM Match
)
SELECT
    t.team_long_name,
    COUNT(*)                                        AS matches_played,
    ROUND(AVG(am.total_goals * 1.0), 2)             AS avg_goals_in_match
FROM all_matches am
JOIN Team t ON am.team_id = t.team_api_id
GROUP BY t.team_long_name
HAVING COUNT(*) >= 50
ORDER BY avg_goals_in_match DESC
LIMIT 15;


-- 6.2  Which league produces the most upsets?

SELECT
    l.name                                                              AS league,
    COUNT(*)                                                            AS matches_with_odds,
    SUM(CASE
        WHEN m.B365H < m.B365A AND m.home_team_goal < m.away_team_goal THEN 1
        WHEN m.B365A < m.B365H AND m.away_team_goal < m.home_team_goal THEN 1
        ELSE 0
    END)                                                                AS upsets,
    ROUND(100.0 * SUM(CASE
        WHEN m.B365H < m.B365A AND m.home_team_goal < m.away_team_goal THEN 1
        WHEN m.B365A < m.B365H AND m.away_team_goal < m.home_team_goal THEN 1
        ELSE 0
    END) / COUNT(*), 1)                                                 AS upset_rate_pct
FROM Match m
JOIN League l ON m.league_id = l.id
WHERE m.B365H IS NOT NULL AND m.B365A IS NOT NULL
GROUP BY l.name
ORDER BY upset_rate_pct DESC;

-- 6.3  Complete player scorecard — composite FIFA-style rating

WITH latest_stats AS (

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
    ls.overall_rating,

    -- Attacking score
    ROUND(
        (
            COALESCE(ls.finishing,0) +
            COALESCE(ls.shot_power,0) +
            COALESCE(ls.volleys,0) +
            COALESCE(ls.long_shots,0)
        ) / 4.0,
        1
    ) AS attacking_score,

    -- Pace score
    ROUND(
        (
            COALESCE(ls.acceleration,0) +
            COALESCE(ls.sprint_speed,0)
        ) / 2.0,
        1
    ) AS pace_score,

    -- Technical score
    ROUND(
        (
            COALESCE(ls.dribbling,0) +
            COALESCE(ls.ball_control,0) +
            COALESCE(ls.short_passing,0) +
            COALESCE(ls.long_passing,0)
        ) / 4.0,
        1
    ) AS technical_score,

    -- Physical score
    ROUND(
        (
            COALESCE(ls.strength,0) +
            COALESCE(ls.stamina,0) +
            COALESCE(ls.jumping,0) +
            COALESCE(ls.balance,0)
        ) / 4.0,
        1
    ) AS physical_score,

    -- Defensive score
    ROUND(
        (
            COALESCE(ls.standing_tackle,0) +
            COALESCE(ls.sliding_tackle,0) +
            COALESCE(ls.interceptions,0) +
            COALESCE(ls.marking,0)
        ) / 4.0,
        1
    ) AS defensive_score

FROM latest_stats ls
JOIN Player p
    ON ls.player_api_id = p.player_api_id

WHERE ls.rn = 1
AND ls.overall_rating >= 80

ORDER BY ls.overall_rating DESC
LIMIT 30;

-- 6.4  Full team report card — combine all KPIs in one query

WITH home_stats AS (
    SELECT home_team_api_id AS tid, COUNT(*) AS hm,
           SUM(home_team_goal) AS hgf, SUM(away_team_goal) AS hga,
           SUM(CASE WHEN home_team_goal > away_team_goal THEN 1 ELSE 0 END) AS hw,
           SUM(CASE WHEN home_team_goal = away_team_goal THEN 1 ELSE 0 END) AS hd
    FROM Match GROUP BY home_team_api_id
),
away_stats AS (
    SELECT away_team_api_id AS tid, COUNT(*) AS am,
           SUM(away_team_goal) AS agf, SUM(home_team_goal) AS aga,
           SUM(CASE WHEN away_team_goal > home_team_goal THEN 1 ELSE 0 END) AS aw,
           SUM(CASE WHEN home_team_goal = away_team_goal THEN 1 ELSE 0 END) AS ad
    FROM Match GROUP BY away_team_api_id
)
SELECT
    t.team_long_name                                                AS team,
    h.hm + a.am                                                    AS played,
    (h.hw + a.aw) * 3 + (h.hd + a.ad)                             AS points,
    h.hw + a.aw                                                    AS wins,
    h.hd + a.ad                                                    AS draws,
    (h.hm - h.hw - h.hd) + (a.am - a.aw - a.ad)                   AS losses,
    h.hgf + a.agf                                                  AS goals_for,
    h.hga + a.aga                                                  AS goals_against,
    (h.hgf + a.agf) - (h.hga + a.aga)                             AS goal_diff,
    ROUND(100.0 * (h.hw + a.aw) / NULLIF(h.hm + a.am, 0), 1)     AS win_pct,
    ROUND((h.hgf + a.agf) * 1.0 / NULLIF(h.hm + a.am, 0), 2)     AS goals_per_game
FROM home_stats h
JOIN away_stats a ON h.tid = a.tid
JOIN Team t       ON h.tid = t.team_api_id
ORDER BY points DESC
LIMIT 25;

-- 6.5  Which players appear most in winning lineups?

WITH winning_home_players AS (
    SELECT home_player_1  AS player_id FROM Match WHERE home_team_goal > away_team_goal AND home_player_1  IS NOT NULL
    UNION ALL SELECT home_player_2  FROM Match WHERE home_team_goal > away_team_goal AND home_player_2  IS NOT NULL
    UNION ALL SELECT home_player_3  FROM Match WHERE home_team_goal > away_team_goal AND home_player_3  IS NOT NULL
    UNION ALL SELECT home_player_4  FROM Match WHERE home_team_goal > away_team_goal AND home_player_4  IS NOT NULL
    UNION ALL SELECT home_player_5  FROM Match WHERE home_team_goal > away_team_goal AND home_player_5  IS NOT NULL
    UNION ALL SELECT home_player_6  FROM Match WHERE home_team_goal > away_team_goal AND home_player_6  IS NOT NULL
    UNION ALL SELECT home_player_7  FROM Match WHERE home_team_goal > away_team_goal AND home_player_7  IS NOT NULL
    UNION ALL SELECT home_player_8  FROM Match WHERE home_team_goal > away_team_goal AND home_player_8  IS NOT NULL
    UNION ALL SELECT home_player_9  FROM Match WHERE home_team_goal > away_team_goal AND home_player_9  IS NOT NULL
    UNION ALL SELECT home_player_10 FROM Match WHERE home_team_goal > away_team_goal AND home_player_10 IS NOT NULL
    UNION ALL SELECT home_player_11 FROM Match WHERE home_team_goal > away_team_goal AND home_player_11 IS NOT NULL
)
SELECT
    p.player_name,
    COUNT(*)    AS winning_appearances
FROM winning_home_players wp
JOIN Player p ON wp.player_id = p.player_api_id
GROUP BY p.player_name
ORDER BY winning_appearances DESC
LIMIT 20;


-- ================================================================
--   END OF PROJECT
--   ─────────────────────────────────────────────────────────────
--   Skills demonstrated:
--   SELECT, WHERE, GROUP BY, HAVING, ORDER BY, LIMIT
--   JOIN (INNER), UNION ALL
--   Subqueries (correlated & scalar)
--   CTEs (WITH clause)
--   CASE WHEN
--   Window functions: RANK, ROW_NUMBER, LAG, PERCENT_RANK,
--                     SUM OVER, AVG OVER (rolling)
--   CREATE VIEW / DROP VIEW
--   NULL handling: IS NULL, COALESCE, NULLIF
--   Date functions: SUBSTR, julianday
-- ================================================================

