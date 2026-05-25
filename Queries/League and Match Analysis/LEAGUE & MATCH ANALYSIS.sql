--MODULE 1  :  LEAGUE & MATCH ANALYSIS
--Business Question:  Which leagues are most competitive & entertaining?

-- 1.1categorize the leagues under thier country and total number of matches played

select * from Country

select * from League

select * from Match

    -- first  categorize leagues under thier Country
	
	select c.name,l.name
	from Country as c
	JOIN League as l on c.id = l.country_id
	
	-- then find total matches of each league and categorize them under each league and totla matches
	
	select l.name,Count(m.match_api_id) as Total_Matches
	from League as l
	join Match as m on m.league_id = l.id
	GROUP by l.name,m.league_id
	order by Total_Matches DESC
	
	-- Finalize the final output  by joining 2 outputs 
	
--Final output of 
	select c.name as Country_name,l.name as League_name,count(m.match_api_id) as Total_Matches
	from Country as c
	join League as l on c.id = l.country_id
	join Match as m on m.league_id = l.id
	group by l.name,c.name
	order by Total_Matches DESC
	
--1.2 Goals per league — total, home, away, average
   
    -- to get leagues names and thier match stats we neeed to combine both Match and League Tables
	
	SELECT
    l.name                                                  AS league,
    COUNT(*)                                                AS total_matches,
    SUM(m.home_team_goal)                                   AS home_goals,
    SUM(m.away_team_goal)                                   AS away_goals,
    SUM(m.home_team_goal + m.away_team_goal)                AS total_goals,
    ROUND(AVG(m.home_team_goal + m.away_team_goal *1.0), 2) AS avg_goals_per_match
    FROM Match m
    JOIN League l ON m.league_id = l.id
    GROUP BY l.name
    ORDER BY avg_goals_per_match DESC;

-- 1.3  Home advantage analysis — who really benefits from home?

  --break down scenario and find answers one by one 
  -- categorize leagues and thier total number of matches
  
  select 
           L.name as League_Name,
		   count(*) as Total_Matches
  from Match as M
  join League as L on L.id = M.league_id
  group by L.name
  order by Total_Matches DESC
  
 -- then add each league home wins and win percent
 
   select 
           L.name as League_Name,
		   count(*) as Total_Matches,
		   sum(case when M.home_team_goal > M.away_team_goal then 1 else 0 end) as Home_wins,
		   Round(100.0 *sum(case when M.home_team_goal > M.away_team_goal then 1 else 0 end) /count(*),1) || '%' as Home_win_Percent
  from Match as M
  join League as L on L.id = M.league_id
  group by L.name
  order by Total_Matches DESC
  
  --same apply for each away wins and draws
  
    select 
           L.name as League_Name,
		   count(*) as Total_Matches,
		   sum(case when M.home_team_goal > M.away_team_goal then 1 else 0 end) as Home_wins,
		   sum(case when M.home_team_goal = M.away_team_goal then 1 else 0 end) as Draws,
		   sum(case when M.home_team_goal < M.away_team_goal then 1 else 0 end) as Away_wins,
		   Round(100.0 *sum(case when M.home_team_goal > M.away_team_goal then 1 else 0 end) /count(*),1) || '%' as Home_win_Percent,
		   Round(100.0 *sum(case when M.home_team_goal < M.away_team_goal then 1 else 0 end) /count(*),1) || '%' as Away_win_Percent,
		   Round(100.0 *sum(case when M.home_team_goal = M.away_team_goal then 1 else 0 end) /count(*),1) || '%' as Draws_Percent
		   from Match as M
           join League as L on L.id = M.league_id
           group by L.name
           order by Total_Matches DESC
  
   -- final output order by home wins according to Most to least
   
       select 
           L.name as League_Name,
		   count(*) as Total_Matches,
		   sum(case when M.home_team_goal > M.away_team_goal then 1 else 0 end) as Home_wins,
		   sum(case when M.home_team_goal = M.away_team_goal then 1 else 0 end) as Draws,
		   sum(case when M.home_team_goal < M.away_team_goal then 1 else 0 end) as Away_wins,
		   Round(100.0 *sum(case when M.home_team_goal > M.away_team_goal then 1 else 0 end) /count(*),1) || '%' as Home_win_Percent,
		   Round(100.0 *sum(case when M.home_team_goal < M.away_team_goal then 1 else 0 end) /count(*),1) || '%' as Away_win_Percent,
		   Round(100.0 *sum(case when M.home_team_goal = M.away_team_goal then 1 else 0 end) /count(*),1) || '%' as Draws_Percent
		   from Match as M
           join League as L on L.id = M.league_id
           group by L.name
           order by  sum(case when M.home_team_goal > M.away_team_goal then 1 else 0 end) DESC

-- 1.4  Season-by-season results analysis how many matches per season,home wins,away wins,draws and average goasl per each season

SELECT
    season,
    COUNT(*)                                                                      AS matches,
    SUM(CASE WHEN home_team_goal > away_team_goal THEN 1 ELSE 0 END)             AS home_wins,
    SUM(CASE WHEN home_team_goal = away_team_goal THEN 1 ELSE 0 END)             AS draws,
    SUM(CASE WHEN home_team_goal < away_team_goal THEN 1 ELSE 0 END)             AS away_wins,
    ROUND(AVG((home_team_goal + away_team_goal) * 1.0), 2)                       AS avg_goals
FROM Match
GROUP BY season
ORDER BY season;

-- 1.5  Top 10 highest-scoring matches of all time 
    
	--to get the highest scoring matches all time we require match date,home team,away team,thier goeals seperatly and totla goals and league and season.
	
	--lets do step by step
	       --1. Date,Home Team,Away Team
		   
		       select m.date,
			          ht.team_long_name as Home_Team,
			          at.team_long_name as Away_Team
			   from Match as m
			   join Team as ht on ht.team_api_id = m.home_team_api_id
			   join Team as at on at.team_api_id = m.away_team_api_id
			   
		    --2.Then we get home team goals,away team goals,total goals,league and the season top 10.
		        
			    select   m.home_team_goal as Home_Team_Goals,
				         m.away_team_goal as Away_Team_Goals,
						 m.home_team_goal+m.away_team_goal as Total_Goals,
						 l.name as League_Name,
						 m.season as Season
			    from Match as m
			    join League as l on l.id = m.league_id
				order by Total_Goals DESC
				Limit 10;
			
			  -- Combine both and make final output.
			  
                 select m.date as Date,
			          ht.team_long_name as Home_Team,
			          at.team_long_name as Away_Team,
					  m.home_team_goal as Home_Team_Goals,
				      m.away_team_goal as Away_Team_Goals,
					  m.home_team_goal+m.away_team_goal as Total_Goals,
					  l.name as League_Name,
					   m.season as Season
			   from Match as m
			   join Team as ht on ht.team_api_id = m.home_team_api_id
			   join Team as at on at.team_api_id = m.away_team_api_id
			   join League as l on l.id = m.league_id	
			   order by Total_Goals DESC
			   Limit 10;
			
			
-- 1.6  Average goals per match by year — long-term trend

    SELECT
    substr(date,1,4)                                      AS match_year,  --only extract the relevant part of date
    COUNT(*)                                                AS matches,
    ROUND(AVG((home_team_goal + away_team_goal) * 1.0), 3) AS avg_goals
    FROM Match
    WHERE date IS NOT NULL
    GROUP BY substr(date,1,4)
    ORDER BY match_year;

-- 1.7  Match result classifier — label each match

   -- In here i'm expect to filter data as Home team, Away Team and thier goals  as first step
   
   select 
          substr(M.date,1,10) as Date,
		  Ht.team_long_name as Home_Team,
		  At.team_long_name as Away_Team,
		  M.home_team_goal as Home_Team_Goals,
		  M.away_team_goal as Away_Team_Goals
   from Match as M
   join Team as Ht on Ht.team_api_id = M.home_team_api_id
   join Team as At on At.team_api_id = M.away_team_api_id

-- Now i filter the match results as Home win if Home goals are greater than Away goals,else Away team wins and if both equal then match will draw
    
	select 
          substr(M.date,1,10) as Date,
		  Ht.team_long_name as Home_Team,
		  At.team_long_name as Away_Team,
		  M.home_team_goal as Home_Team_Goals,
		  M.away_team_goal as Away_Team_Goals,
		  CASE
		     when M.home_team_goal > M.away_team_goal then 'Home_Win'
			 when M.home_team_goal = M.away_team_goal then 'Draw'
			 else 'Away_win'
		  END as Match_Result
			 
   from Match as M
   join Team as Ht on Ht.team_api_id = M.home_team_api_id
   join Team as At on At.team_api_id = M.away_team_api_id
   order by Date DESC
   Limit 50;
   
   -- And further we can classify matches as high scoring,goalless or normal match

select 
          substr(M.date,1,10) as Date,
		  Ht.team_long_name as Home_Team,
		  At.team_long_name as Away_Team,
		  M.home_team_goal as Home_Team_Goals,
		  M.away_team_goal as Away_Team_Goals,
		  CASE
		     when M.home_team_goal > M.away_team_goal then 'Home_Win'
			 when M.home_team_goal = M.away_team_goal then 'Draw'
			 else 'Away_win'
		  END as Match_Result,
		  CASE
        WHEN m.home_team_goal + m.away_team_goal >= 5 THEN 'High_Scoring_Match'
        WHEN m.home_team_goal + m.away_team_goal = 0  THEN 'Goalless_Match'
        ELSE 'Normal_Match'
    END                                                         AS match_type
  from Match as M
   join Team as Ht on Ht.team_api_id = M.home_team_api_id
   join Team as At on At.team_api_id = M.away_team_api_id
   order by Date DESC
   Limit 50;


