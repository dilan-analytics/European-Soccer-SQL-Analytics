--   MODULE 5  :  BUSINESS INTELLIGENCE — KPI VIEWS
--   Real-world BI practice: reusable views for dashboards

-- 5.1  VIEW: League summary dashboard


DROP VIEW IF EXISTS vw_league_summary;
CREATE VIEW vw_league_summary AS
SELECT
    c.name                                                          AS country,
    l.name                                                          AS league,
    COUNT(m.id)                                                     AS total_matches,
    SUM(m.home_team_goal + m.away_team_goal)                        AS total_goals,
    ROUND(AVG((m.home_team_goal + m.away_team_goal) * 1.0), 2)     AS avg_goals_per_match,
    ROUND(100.0 * SUM(CASE WHEN m.home_team_goal > m.away_team_goal THEN 1 ELSE 0 END)
          / COUNT(m.id), 1)                                         AS home_win_pct,
    ROUND(100.0 * SUM(CASE WHEN m.home_team_goal = m.away_team_goal THEN 1 ELSE 0 END)
          / COUNT(m.id), 1)                                         AS draw_pct,
    ROUND(100.0 * SUM(CASE WHEN m.home_team_goal < m.away_team_goal THEN 1 ELSE 0 END)
          / COUNT(m.id), 1)                                         AS away_win_pct
FROM Match m
JOIN League  l ON m.league_id  = l.id
JOIN Country c ON l.country_id = c.id
GROUP BY c.name, l.name;  --created VIEW

--Query to view the VIEW
SELECT * FROM vw_league_summary ORDER BY avg_goals_per_match DESC;


-- 5.2  VIEW: Player elite roster (overall_rating >= 85)

DROP VIEW IF EXISTS vw_elite_players;

CREATE VIEW vw_elite_players AS

WITH latest_ratings AS (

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
    lr.potential,
    lr.preferred_foot,

    ROUND(
        (julianday('2016-01-01') - julianday(p.birthday)) / 365.25,
        0
    ) AS approx_age,

    lr.finishing,
    lr.dribbling,
    lr.short_passing,
    lr.sprint_speed,
    lr.reactions,
    lr.date AS rating_date

FROM latest_ratings lr
JOIN Player p
    ON lr.player_api_id = p.player_api_id

WHERE lr.rn = 1
AND lr.overall_rating >= 85;

--Query to view the VIEW
SELECT *
FROM vw_elite_players
ORDER BY overall_rating DESC;

-- 5.3  VIEW: Team season performance card

DROP VIEW IF EXISTS vw_team_season;
CREATE VIEW vw_team_season AS
WITH home AS (
    SELECT season, home_team_api_id AS tid,
           COUNT(*)                                                                 AS played,
           SUM(CASE WHEN home_team_goal > away_team_goal THEN 1 ELSE 0 END)         AS wins,
           SUM(CASE WHEN home_team_goal = away_team_goal THEN 1 ELSE 0 END)         AS draws,
           SUM(home_team_goal) AS gf, SUM(away_team_goal) AS ga
    FROM Match GROUP BY season, home_team_api_id
),
away AS (
    SELECT season, away_team_api_id AS tid,
           COUNT(*)                                                                 AS played,
           SUM(CASE WHEN away_team_goal > home_team_goal THEN 1 ELSE 0 END)         AS wins,
           SUM(CASE WHEN home_team_goal = away_team_goal THEN 1 ELSE 0 END)         AS draws,
           SUM(away_team_goal) AS gf, SUM(home_team_goal) AS ga
    FROM Match GROUP BY season, away_team_api_id
)
SELECT
    t.team_long_name,
    h.season,
    h.played + a.played         AS matches,
    h.wins   + a.wins           AS wins,
    h.draws  + a.draws          AS draws,
    h.gf     + a.gf             AS goals_for,
    h.ga     + a.ga             AS goals_against,
    (h.gf + a.gf) - (h.ga + a.ga)  AS goal_diff,
    (h.wins + a.wins) * 3 + (h.draws + a.draws) AS points
FROM home h
JOIN away a ON h.tid = a.tid AND h.season = a.season
JOIN Team t ON h.tid = t.team_api_id;

-- Use the view — filter to one season:
SELECT * FROM vw_team_season
WHERE season = '2015/2016'
ORDER BY points DESC
LIMIT 20;


