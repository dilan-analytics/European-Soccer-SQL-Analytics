-- 3  :  TEAM PERFORMANCE ANALYSIS
--   Business Q:  Which teams dominate? Who has best home record?

-- 3.1  All-time team standings — wins, goals, goal difference

     --Let's break the scenario one by one for that we have to create two tables as home_stats and away stats
	 -- for that create 2 temporary tables as home stats and away stats
	 
	 with home_stats as(
	   select home_team_api_id as Team_ID,
	   count(*) as Played,
	   sum(case when home_team_goal > away_team_goal then 1 else 0 end) as Wins,
	   sum( case when home_team_goal = away_team_goal then 1 else 0 end) as Draws,
	   sum(case when home_team_goal < away_team_goal then 1 else 0 end ) as Losses,
	   sum(home_team_goal) as Goals_For,
	   sum(away_team_goal) as Goals_Against
	   from Match
	   group by home_team_api_id
	   ),
	   away_stats as(
	   select away_team_api_id as Team_ID,
	   count(*) as Played,
	   sum(case when home_team_goal < away_team_goal then 1 else 0 end) as Wins,
	   sum( case when home_team_goal = away_team_goal then 1 else 0 end) as Draws,
	   sum(case when home_team_goal > away_team_goal then 1 else 0 end ) as Losses,
	   sum(away_team_goal) as Goals_For,
	   sum(home_team_goal) as Goals_Against
	   from Match
	   group by away_team_api_id
	   )
	   --now create the final output by combining tables
	   select
	        t.team_long_name as Team_Name,
			h.Played+a.Played as Total_Played,
			h.Wins+a.Wins as Total_Wins,
			h.Draws+a.Draws as Total_Draws,
			h.Losses+a.Losses as Total_Losses,
			h.Goals_For+a.Goals_For as Total_Goals_Scored,
			h.Goals_Against+a.Goals_Against as Goals_Conceded,
		   (h.Goals_For + a.Goals_For) - (h.Goals_Against + a.Goals_Against) AS Goal_Diff,
    -- Points (3 for win, 1 for draw)
    (h.Wins + a.Wins) * 3 + (h.Draws + a.Draws) AS Total_Points,
    ROUND(100.0 * (h.Wins + a.Wins) / NULLIF(h.Played + a.Played, 0), 1) AS Win_Percent
	   from home_stats as h
	   join away_stats as a on h.Team_ID = a.Team_ID
	   join Team as t on T.team_api_id = h.Team_ID
	   ORDER BY Total_points DESC
       LIMIT 30;
	   
-- 3.2  Home vs away record per team — measure home advantage


WITH Home_Records AS (
    SELECT
        home_team_api_id                                                            AS Team_id,
        COUNT(*)                                                                    AS Home_played,
        SUM(CASE WHEN home_team_goal > away_team_goal THEN 1 ELSE 0 END)            AS Home_wins
    FROM Match
    GROUP BY home_team_api_id
),
    Away_Records AS (
    SELECT
        away_team_api_id                                                            AS Team_id,
        COUNT(*)                                                                    AS Away_played,
        SUM(CASE WHEN away_team_goal > home_team_goal THEN 1 ELSE 0 END)            AS Away_wins
    FROM Match
    GROUP BY away_team_api_id
)
SELECT
    t.team_long_name,
    ROUND(100.0 * hr.Home_wins / NULLIF(hr.Home_played, 0), 1)  AS Home_win_pct,
    ROUND(100.0 * ar.Away_wins / NULLIF(ar.Away_played, 0), 1)  AS Away_win_pct,
    ROUND(100.0 * hr.Home_wins / NULLIF(hr.Home_played, 0)
        - 100.0 * ar.Away_wins / NULLIF(ar.Away_played, 0), 1)  AS Home_advantage_gap
FROM Team t
JOIN Home_Records hr ON t.team_api_id = hr.team_id
JOIN Away_Records ar ON t.team_api_id = ar.team_id
ORDER BY Home_advantage_gap DESC
LIMIT 20;
	 
-- 3.3  Latest tactical profile of every team 


WITH latest_tactics AS (

    SELECT *
    FROM Team_Attributes ta

    WHERE ta.id IN (
        SELECT MAX(id)
        FROM Team_Attributes
        GROUP BY team_api_id
    )

)

SELECT
    T.team_long_name,

    LT.buildUpPlaySpeed,

    LT.buildUpPlayPassingClass AS passing_style,

    LT.defencePressureClass AS press_style,

    LT.defenceAggressionClass AS aggression,

    LT.chanceCreationShooting,

    LT.defenceDefenderLineClass AS defensive_line,

    substr(LT.date,1,10) AS snapshot_date

FROM latest_tactics LT

JOIN Team T
ON LT.team_api_id = T.team_api_id

ORDER BY LT.chanceCreationShooting DESC;
	 
	 
-- 3.4  Does pressing style affect win rate?

WITH latest_tactics AS (

    SELECT
        team_api_id,
        defencePressureClass

    FROM Team_Attributes ta

    WHERE ta.id IN (
        SELECT MAX(id)
        FROM Team_Attributes
        GROUP BY team_api_id
    )

),

all_results AS (

    SELECT
        home_team_api_id AS team_id,

        CASE
            WHEN home_team_goal > away_team_goal THEN 1
            ELSE 0
        END AS won

    FROM Match

    UNION ALL

    SELECT
        away_team_api_id,

        CASE
            WHEN away_team_goal > home_team_goal THEN 1
            ELSE 0
        END

    FROM Match

)

SELECT
    LT.defencePressureClass AS press_style,

    COUNT(DISTINCT AR.team_id) AS teams,

    SUM(AR.won) AS total_wins,

    COUNT(AR.won) AS total_matches,

    ROUND(
        100.0 * SUM(AR.won) /
        NULLIF(COUNT(AR.won), 0),
        2
    ) AS win_rate_pct

FROM all_results AR

JOIN latest_tactics LT
ON AR.team_id = LT.team_api_id

GROUP BY LT.defencePressureClass

ORDER BY win_rate_pct DESC;

-- 3.5  Passing style vs average goals scored

WITH latest_tactics AS (
    SELECT team_api_id, buildUpPlayPassingClass
    FROM Team_Attributes ta
    WHERE date = (
        SELECT MAX(date)
        FROM Team_Attributes
        WHERE team_api_id = ta.team_api_id
    )
),
goals_by_team AS (
    SELECT home_team_api_id AS team_id, home_team_goal AS goals FROM Match
    UNION ALL
    SELECT away_team_api_id,            away_team_goal FROM Match
)
SELECT
    lt.buildUpPlayPassingClass                                      AS passing_style,
    COUNT(gt.team_id)                                               AS match_observations,
    ROUND(AVG(gt.goals * 1.0), 3)                                   AS avg_goals_per_match
FROM goals_by_team gt
JOIN latest_tactics lt ON gt.team_id = lt.team_api_id
GROUP BY lt.buildUpPlayPassingClass
ORDER BY avg_goals_per_match DESC;


	 