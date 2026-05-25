-- 0.Data Quality & Exploration


-- 0.1  Understand the database — list all tables
SELECT name AS table_name
FROM sqlite_master
WHERE type = 'table'
ORDER BY name;

-- 0.2  Count number of rows in each table.

SELECT 'Country'AS Table_name, COUNT(*) AS Number_of_Rows FROM Country
UNION ALL SELECT 'League',           COUNT(*) FROM League
UNION ALL SELECT 'Team',             COUNT(*) FROM Team
UNION ALL SELECT 'Team_Attributes',  COUNT(*) FROM Team_Attributes
UNION ALL SELECT 'Player',           COUNT(*) FROM Player
UNION ALL SELECT 'Player_Attributes',COUNT(*) FROM Player_Attributes
UNION ALL SELECT 'Match',            COUNT(*) FROM Match
ORDER BY  Number_of_Rows  DESC;

--0.3  NULL value audit — know data gaps before analysing(identifying each table how mnay nulls in each coulmn)

select count(*) as Total_rows,
  sum(case when id is NULL then 1 ELSE 0 end) as NULL_ID,
  sum(case when name is NULL then 1 ELSE 0 end) as NULL_Name
from Country                     -- identify that Country Table has no null values

select count(*) as Total_rows,
  sum(case when id is NULL then 1 ELSE 0 end) as NULL_ID,
  sum(case when country_id is NULL then 1 else 0 end)as NULL_country_ID,
  sum(case when name is NULL then 1 ELSE 0 end) as NULL_Name
from League    -- No null values in League Tables as well

select count(*) as Total_rows,
  sum(case when id is NULL then 1 ELSE 0 end) as NULL_ID,
  sum(case when country_id is NULL then 1 ELSE 0 end) as NULL_Country_ID,
  sum(case when league_id is NULL then 1 ELSE 0 end) as NULL_League_ID,
  sum(case when season is NULL then 1 ELSE 0 end) as NULL_Season,
  sum(case when stage is NULL then 1 ELSE 0 end) as NULL_Stage,
  sum(case when date is NULL then 1 ELSE 0 end) as NULL_Date,
  sum(case when match_api_id is NULL then 1 ELSE 0 end) as NULL_Match_API_ID,
  sum(case when home_team_api_id is NULL then 1 ELSE 0 end) as NULL_Home_Team_API_ID,
  sum(case when away_team_api_id is NULL then 1 ELSE 0 end) as NULL_Away_Team_API_ID,
  sum(case when home_team_goal is NULL then 1 ELSE 0 end) as NULL_Home_Team_Goal,
  sum(case when away_team_goal is NULL then 1 ELSE 0 end) as NULL_Away_Team_Goal,
  sum(case when home_player_X1 is NULL then 1 ELSE 0 end) as NULL_H1,
  sum(case when home_player_X2 is NULL then 1 ELSE 0 end) as NULL_H2,
  sum(case when home_player_X3 is NULL then 1 ELSE 0 end) as NULL_H3,
  sum(case when home_player_X4 is NULL then 1 ELSE 0 end) as NULL_H4,
  sum(case when home_player_X5 is NULL then 1 ELSE 0 end) as NULL_H5,
  sum(case when home_player_X6 is NULL then 1 ELSE 0 end) as NULL_H6,
  sum(case when home_player_X7 is NULL then 1 ELSE 0 end) as NULL_H7,
  sum(case when home_player_X8 is NULL then 1 ELSE 0 end) as NULL_H8,
  sum(case when home_player_X9 is NULL then 1 ELSE 0 end) as NULL_H9,
  sum(case when home_player_X10 is NULL then 1 ELSE 0 end) as NULL_H10,
  sum(case when home_player_X11 is NULL then 1 ELSE 0 end) as NULL_H11,
  sum(case when home_player_Y1 is NULL then 1 ELSE 0 end) as NULL_A1,
  sum(case when home_player_Y2 is NULL then 1 ELSE 0 end) as NULL_A2,
  sum(case when home_player_Y3 is NULL then 1 ELSE 0 end) as NULL_A3,
  sum(case when home_player_Y4 is NULL then 1 ELSE 0 end) as NULL_A4,
  sum(case when home_player_Y5 is NULL then 1 ELSE 0 end) as NULL_A5,
  sum(case when home_player_Y6 is NULL then 1 ELSE 0 end) as NULL_A6,
  sum(case when home_player_Y7 is NULL then 1 ELSE 0 end) as NULL_A7,
  sum(case when home_player_Y8 is NULL then 1 ELSE 0 end) as NULL_A8,
  sum(case when home_player_Y9 is NULL then 1 ELSE 0 end) as NULL_A9,
  sum(case when home_player_Y10 is NULL then 1 ELSE 0 end) as NULL_A10,
  sum(case when home_player_Y11 is NULL then 1 ELSE 0 end) as NULL_A11
  from Match --Beacuse of too much colimns amalyze only few 

  
  select count(*) as Total_rows,
  sum(case when id is NULL then 1 ELSE 0 end) as NULL_ID,
  sum(case when player_api_id is NULL then 1 else 0 end)as NULL_Player_ID,
  sum(case when player_name is NULL then 1 ELSE 0 end) as NULL_Playr_Name,
  sum(case when player_fifa_api_id is NULL then 1 ELSE 0 end) as NULL_Playr_FIFA_ID,
  sum(case when birthday is NULL then 1 ELSE 0 end) as NULL_Birthday,
  sum(case when height is NULL then 1 ELSE 0 end) as NULL_Hieght,
  sum(case when weight is NULL then 1 ELSE 0 end) as NULL_Weight
from Player   --No nulls

SELECT
    COUNT(*)                                                   AS total_rows,
    SUM(CASE WHEN overall_rating    IS NULL THEN 1 ELSE 0 END) AS null_overall_rating,
    SUM(CASE WHEN potential         IS NULL THEN 1 ELSE 0 END) AS null_potential,
    SUM(CASE WHEN preferred_foot    IS NULL THEN 1 ELSE 0 END) AS null_foot,
    SUM(CASE WHEN finishing         IS NULL THEN 1 ELSE 0 END) AS null_finishing,
    SUM(CASE WHEN dribbling         IS NULL THEN 1 ELSE 0 END) AS null_dribbling
FROM Player_Attributes;  -- Having nulls 

--Did others the same  null founds in Team and Team Attributes tables as well.


-- 0.4  Data ranges — understand numeric columns by using some functions

    --0.4.1 Player Attributes TABLE(Check minimum,maximum,average ratings)
	
	     select *
		 from Player_Attributes
		 
		 select min(overall_rating)
		 from Player_Attributes
		 where overall_rating is not null;  --since null values present in overall_rating column we need to filter them 
		 
		 select max(overall_rating)
		 from Player_Attributes
		 where overall_rating is not null; --since null values present in overall_rating column we need to filter them 
		 
		 select Round(avg(overall_rating),2)
		 from Player_Attributes
		 where overall_rating is not null; --since null values present in overall_rating column we need to filter them 
		 
		-- all in one QUERY
		
		select min(overall_rating)as Minimum_Rating,max(overall_rating) as Maximum_Raing,round(avg(overall_rating),2) as Average_Rating
		from Player_Attributes
		where overall_rating is not null;
		 
	-- 0.4.2 select number of unique players
		 
		 select count(DISTINCT player_api_id) as Unique_Players
		 from Player_Attributes
		 
	--0.4.3  select maximum,minimum and average goals per match
	
	    select *
	    from Match
		
		select max(home_team_goal+away_team_goal) as max_goals_in_match,
		       min(home_team_goal+away_team_goal) as min_goals_in_match,
			   round(avg(home_team_goal+away_team_goal),2) as avg_goals_in_match
		from Match  --since as previously checked no nulls in columns
		

--0.5 what Seasons covered ?

select * from Match

select  DISTINCT Season from Match

--what leagues are covered/participated ?

select * from League

select DISTINCT name from League





	



	
	


