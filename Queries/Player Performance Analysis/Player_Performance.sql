-- 2.1  Top 25 players by most recent overall rating
SELECT 
    P.player_name,
    PA.overall_rating,
    PA.potential,
    PA.preferred_foot,
    substr(PA.date,1,10)

FROM Player P

JOIN Player_Attributes PA
ON P.player_api_id = PA.player_api_id

WHERE PA.id IN (
    SELECT MAX(id)
    FROM Player_Attributes
    GROUP BY player_api_id
)

ORDER BY PA.overall_rating DESC

LIMIT 25;

-- 2.2  Player potential vs current rating gap

-- 2.2 Player potential vs current rating gap

SELECT
    P.player_name,
    PA.overall_rating,
    PA.potential,

    (PA.potential - PA.overall_rating) AS growth_potential,

    PA.preferred_foot,
    substr(PA.date,1,10) AS rating_date

FROM Player_Attributes PA

JOIN Player P
ON PA.player_api_id = P.player_api_id

WHERE PA.id IN (
    SELECT MAX(id)
    FROM Player_Attributes
    GROUP BY player_api_id
)

AND PA.overall_rating IS NOT NULL
AND PA.potential IS NOT NULL

ORDER BY growth_potential DESC

LIMIT 20;

-- 2.3  Rating comparison by preferred foot
SELECT
    preferred_foot,
    COUNT(DISTINCT player_api_id)                   AS players,
    ROUND(AVG(overall_rating * 1.0), 1)             AS avg_overall_rating,
    ROUND(AVG(finishing      * 1.0), 1)             AS avg_finishing,
    ROUND(AVG(dribbling      * 1.0), 1)             AS avg_dribbling,
    ROUND(AVG(short_passing  * 1.0), 1)             AS avg_passing,
    MAX(overall_rating)                             AS max_rating
FROM Player_Attributes
WHERE preferred_foot IS NOT NULL
GROUP BY preferred_foot;


-- 2.4  Most improved players — 2010 to 2015 rating change

SELECT
    p.player_name,
    early.overall_rating                            AS rating_2010,
    late.overall_rating                             AS rating_2015,
    late.overall_rating - early.overall_rating      AS improvement
FROM Player p
JOIN Player_Attributes early
    ON p.player_api_id = early.player_api_id
    AND early.date LIKE '2010%'
JOIN Player_Attributes late
    ON p.player_api_id = late.player_api_id
    AND late.date LIKE '2015%'
WHERE early.overall_rating IS NOT NULL
  AND late.overall_rating  IS NOT NULL
ORDER BY improvement DESC
LIMIT 20;

-- 2.5  Most declined players — ratings that dropped 2010 → 2015

SELECT
    p.player_name,
    early.overall_rating                            AS rating_2010,
    late.overall_rating                             AS rating_2015,
    early.overall_rating - late.overall_rating      AS decline
FROM Player p
JOIN Player_Attributes early
    ON p.player_api_id = early.player_api_id
    AND early.date LIKE '2010%'
JOIN Player_Attributes late
    ON p.player_api_id = late.player_api_id
    AND late.date LIKE '2015%'
WHERE early.overall_rating IS NOT NULL
  AND late.overall_rating  IS NOT NULL
ORDER BY decline DESC
LIMIT 15;


-- 2.6  Best players per skill category (latest ratings)

-- Best Finishers

SELECT 
    'Finishing' AS skill,
    P.player_name,
    PA.finishing AS score,
    PA.overall_rating

FROM Player_Attributes PA

JOIN Player P
ON PA.player_api_id = P.player_api_id

WHERE PA.id IN (
    SELECT MAX(id)
    FROM Player_Attributes
    GROUP BY player_api_id
)

AND PA.finishing IS NOT NULL

ORDER BY PA.finishing DESC

LIMIT 10;


-- Best Dribblers

SELECT 
    'Dribbling' AS skill,
    P.player_name,
    PA.dribbling AS score,
    PA.overall_rating

FROM Player_Attributes PA

JOIN Player P
ON PA.player_api_id = P.player_api_id

WHERE PA.id IN (
    SELECT MAX(id)
    FROM Player_Attributes
    GROUP BY player_api_id
)

AND PA.dribbling IS NOT NULL

ORDER BY PA.dribbling DESC

LIMIT 10;

-- Best Passers


SELECT 
    'Short Passing' AS skill,
    P.player_name,
    PA.short_passing AS score,
    PA.overall_rating

FROM Player_Attributes PA

JOIN Player P
ON PA.player_api_id = P.player_api_id

WHERE PA.id IN (
    SELECT MAX(id)
    FROM Player_Attributes
    GROUP BY player_api_id
)

AND PA.short_passing IS NOT NULL

ORDER BY PA.short_passing DESC

LIMIT 10;


-- Best Goalkeepers


SELECT 
    'GK Reflexes' AS skill,
    P.player_name,
    PA.gk_reflexes AS score,
    PA.gk_diving,
    PA.gk_handling,
    PA.overall_rating

FROM Player_Attributes PA

JOIN Player P
ON PA.player_api_id = P.player_api_id

WHERE PA.id IN (
    SELECT MAX(id)
    FROM Player_Attributes
    GROUP BY player_api_id
)

AND PA.gk_reflexes IS NOT NULL

ORDER BY PA.gk_reflexes DESC

LIMIT 10;


-- 2.7  Player consistency — std deviation of ratings over time
--      (Lower = more consistent across seasons)


SELECT
    p.player_name,
    COUNT(pa.overall_rating)                        AS rating_snapshots,
    MIN(pa.overall_rating)                          AS min_rating,
    MAX(pa.overall_rating)                          AS max_rating,
    ROUND(MAX(pa.overall_rating) - MIN(pa.overall_rating), 0) AS rating_range,
    ROUND(AVG(pa.overall_rating * 1.0), 1)          AS avg_rating
FROM Player_Attributes pa
JOIN Player p ON pa.player_api_id = p.player_api_id
WHERE pa.overall_rating IS NOT NULL
GROUP BY p.player_name
HAVING COUNT(pa.overall_rating) >= 5
ORDER BY rating_range ASC   -- most consistent at top
LIMIT 20;


-- 2.8  Age at peak rating — what age do players peak?
WITH player_peak AS (
    SELECT
        pa.player_api_id,
        MAX(pa.overall_rating) AS peak_rating,
        pa.date                AS peak_date
    FROM Player_Attributes pa
    GROUP BY pa.player_api_id
),
peak_with_age AS (
    SELECT
        p.player_name,
        pp.peak_rating,
        pp.peak_date,
        ROUND((julianday(pp.peak_date) - julianday(p.birthday)) / 365.25, 1) AS age_at_peak
    FROM player_peak pp
    JOIN Player p ON pp.player_api_id = p.player_api_id
    WHERE p.birthday IS NOT NULL
)
SELECT
    ROUND(AVG(age_at_peak), 1)   AS avg_peak_age,
    MIN(age_at_peak)             AS youngest_peak,
    MAX(age_at_peak)             AS oldest_peak,
    COUNT(*)                     AS players_analysed
FROM peak_with_age
WHERE age_at_peak BETWEEN 18 AND 40;


