-- Create database and schema for Bicycle Accidents UK dataset
CREATE DATABASE bicycle_accidents_uk;

CREATE SCHEMA bicycle_accidents_uk_1979_2018;

-- Create and load tables for accidents data and bikers data
CREATE TABLE IF NOT EXISTS bicycle_accidents_uk_1979_2018.accidents(
    accident_index VARCHAR PRIMARY KEY,
    number_of_vehicles INT,
    number_of_casualties INT,
    date DATE NOT NULL,
    time TIME,
    speed_limit FLOAT,
    road_conditions VARCHAR,
    weather_conditions VARCHAR,
    day VARCHAR,
    road_type VARCHAR,
    light_conditions VARCHAR
);

COPY bicycle_accidents_uk_1979_2018.accidents
FROM 'E:/Site/Data Analysis/Datasets/Bicycle Accidents UK/accidents.csv'
DELIMITER ','
CSV HEADER;

CREATE TABLE IF NOT EXISTS bicycle_accidents_uk_1979_2018.bikers(
    accident_index VARCHAR PRIMARY KEY,
    gender VARCHAR,
    severity VARCHAR,
    age_group VARCHAR
);

COPY bicycle_accidents_uk_1979_2018.bikers
FROM 'E:/Site/Data Analysis/Datasets/Bicycle Accidents UK/bikers.csv'
DELIMITER ','
CSV HEADER;

-- How many unique accident events are in each table?
SELECT COUNT(DISTINCT accident_index) FROM bikers;
SELECT COUNT(DISTINCT accident_index) FROM accidents;

-- What is the distribution of injury severity among bikers?
SELECT severity, COUNT(severity) AS number_of_bikers
FROM bikers
GROUP BY severity
ORDER BY number_of_bikers DESC;

-- What are the injury outcomes by gender?
SELECT gender, severity, COUNT(accident_index) AS number_of_accidents
FROM bikers
GROUP BY gender, severity
ORDER BY number_of_accidents DESC;

-- What is the frequency injuries by age groups?
SELECT age_group, COUNT(accident_index) AS number_of_accidents
FROM bikers
GROUP BY age_group
ORDER BY number_of_accidents DESC;

-- What is the injury severity by age?
SELECT age_group, severity, COUNT(accident_index) AS number_of_accidents
FROM bikers
GROUP BY age_group, severity
ORDER BY number_of_accidents DESC;

-- At what speed limits do accidents most frequently occur?
SELECT speed_limit, COUNT(accident_index) as number_of_accidents
FROM accidents
GROUP BY speed_limit
ORDER BY number_of_accidents DESC;

-- Do accidents cluster under certain weather conditions?
SELECT weather_conditions, COUNT(accident_index) AS number_of_accidents
FROM accidents
GROUP BY weather_conditions
ORDER BY number_of_accidents DESC;

-- Are accidents more common in darkness?
SELECT light_conditions, COUNT(accident_index) AS number_of_accidents
FROM accidents
GROUP BY light_conditions
ORDER BY number_of_accidents DESC;

-- Do accidents vary by day of the week?
SELECT day, COUNT(accident_index) AS number_of_accidents
FROM accidents 
GROUP BY day
ORDER BY number_of_accidents DESC;

-- Which road types are associated with more casualties per accident?
SELECT road_type, AVG(number_of_casualties) AS avg_casualties_per_accident
FROM accidents 
GROUP BY road_type
ORDER BY avg_casualties_per_accident DESC;

-- What is the relationship between speed limit and injury severity?
SELECT accidents.speed_limit, bikers.severity, COUNT(*) AS biker_count
FROM accidents
JOIN bikers 
ON accidents.accident_index = bikers.accident_index
GROUP BY accidents.speed_limit, bikers.severity
ORDER BY severity, biker_count DESC;

-- Which bikers do not have corresponding accident records?
SELECT accident_index FROM bikers
EXCEPT
SELECT accident_index FROM accidents;

-- SELECT bikers.accident_index, accidents.number_of_vehicles
-- FROM bikers 
-- LEFT JOIN accidents 
--     ON accidents.accident_index = bikers.accident_Index
-- GROUP BY bikers.accident_index, accidents.number_of_vehicles
-- HAVING accidents.number_of_vehicles IS NULL

-- Which accidents occurred under hazardous conditions (rain, snow, darkness)?
SELECT accident_index FROM accidents
WHERE road_conditions IN ('Rain', 'Snow')
UNION
SELECT accident_index FROM accidents
WHERE light_conditions IN ('Darkness lights lit','Darkness')

-- Which accidents involved bikers with fatal injuries and rain?
SELECT accident_index FROM accidents
WHERE weather_conditions = 'Rain'
UNION
SELECT accident_index FROM bikers
WHERE severity = 'Fatal';

-- Which accidents involved bikers aged 46 to 55 or 56 to 55 during darkness?
SELECT accident_index FROM bikers
WHERE age_group IN ('46 to 55','56 to 55')
INTERSECT
SELECT accident_index FROM accidents
WHERE light_conditions IN ('Darkness lights lit','Darkness')

-- Which accidents involved bikers with serious or fatal injuries but did not occur in fine or unknown weather?
SELECT accident_index FROM bikers
WHERE severity IN ('Fatal','Serious')
EXCEPT
SELECT accident_index FROM accidents
WHERE weather_conditions IN ('Unknown','Fine')

-- What is the distribution of accident severity by road type?
SELECT
    bikers.severity,
    accidents.road_type,
	COUNT(accidents.accident_index) AS number_accidents
FROM bikers 
JOIN accidents 
    ON accidents.accident_index = bikers.accident_Index
GROUP BY accidents.road_type, bikers.severity
HAVING bikers.severity IN ('Fatal', 'Serious')

-- Change gender values to single letters
SELECT accident_index, age_group,
	CASE gender
		WHEN 'Male' THEN 'M'
        WHEN 'Female' THEN 'F'
		ELSE 'O'
	END AS gender
FROM bikers

-- Change age groups to standardized labels
SELECT CASE age_group
        WHEN '6 to 10' THEN 'Young Child'
        WHEN '11 to 15' THEN 'Adolescent'
        WHEN '16 to 20' THEN 'Young Adult'
        WHEN '21 to 25' THEN 'Adult'
        WHEN '26 to 35' THEN 'Mature Adult'
        WHEN '36 to 45' THEN 'Middle Aged'
        WHEN '46 to 55' THEN 'Pre-Senior'
        WHEN '56 to 65' THEN 'Senior'
        WHEN '66 to 75' THEN 'Retired'
        WHEN '76 to 85' THEN 'Elderly'
        ELSE 'Elderly'
    END AS age_group_standardized, 
    COUNT(accident_index) AS number_of_accidents
FROM bikers
GROUP BY age_group_standardized
ORDER BY COUNT(accident_index) DESC;

-- Select accidents with more than 2 vehicles and more than the average number of casualty
SELECT accident_index, number_of_casualties
FROM accidents
WHERE number_of_casualties > (
	SELECT AVG(number_of_casualties) FROM accidents
)
AND number_of_vehicles > 2;

-- Is this accident above or below the average for its road type?
SELECT a.accident_index, a.road_type, a.number_of_casualties, a.road_type_avg,
CASE
	WHEN a.number_of_casualties > a.road_type_avg THEN 'Y'
	ELSE 'N'
END AS response
FROM (
	SELECT accident_index, road_type, number_of_casualties, 
	AVG(number_of_casualties) 
	OVER (PARTITION BY road_type) AS road_type_avg
	FROM accidents 
) a;

-- Number accidents within each road type by date.
SELECT road_type, date, time,
ROW_NUMBER() OVER (PARTITION BY road_type ORDER BY date,time) 
AS sequence_by_date
FROM accidents

-- Rank accidents within each road type by number of casualties.
SELECT road_type, accident_index, number_of_casualties,
RANK() OVER (PARTITION BY road_type ORDER BY number_of_casualties DESC) 
AS rank_by_casualties  
FROM accidents;



-- CTE

-- Pivot/Unpivot tables
