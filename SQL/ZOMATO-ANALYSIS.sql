-- Active: 1745319110120@@127.0.0.1@63936@zomato_data

CREATE DATABASE ZOMATO_DATA

CREATE TABLE zomato_restaurants (
    `Name` VARCHAR(600),
    `City` VARCHAR(600),
    `Location` VARCHAR(600),
    `Address` VARCHAR(1000),
    `Cost For Two` DOUBLE,
    `Cuisines` VARCHAR(600),
    `Menu Item` TEXT,
    `Meal Type` VARCHAR(600),
    `Online Order` VARCHAR(100),
    `Book Table` VARCHAR(100),
    `Rating` DOUBLE,
    `Total Number of Votes` INT,
    `Rest Type` VARCHAR(600),
    `Famous Dishes` TEXT,
    `Reviews` MEDIUMTEXT,
    `Phone` VARCHAR(600),
    `Website` VARCHAR(600)
);

LOAD DATA LOCAL INFILE 'D:/JISOO_FLOWER_903-PROGRAMMING_REALM/DATA-ANALYSIS/MAJOR-PROJECTS/ZOMATO-RESTAURANT-ANALYSIS/DATASET/Zomato_Cleaned_Report.csv'
INTO TABLE zomato_restaurants
FIELDS TERMINATED BY ',' 
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(
    `Name`, `City`, `Location`, `Address`, @cost, `Cuisines`, 
    `Menu Item`, `Meal Type`, `Online Order`, `Book Table`, 
    @rating, `Total Number of Votes`, `Rest Type`, `Famous Dishes`, 
    `Reviews`, `Phone`, `Website`
)
SET 
    `Rating` = NULLIF(@rating, ''),
    `Cost For Two` = NULLIF(@cost, '');

    SELECT * FROM zomato_restaurants;



    --- OVERVIEW

    SELECT 
    COUNT(*) AS total_records,
    COUNT(DISTINCT `Name`) AS total_restaurants,
    COUNT(DISTINCT `City`) AS total_cities,
    COUNT(DISTINCT `Cuisines`) AS total_cuisines,
    ROUND(AVG(`Rating`), 2) AS avg_overall_rating
FROM zomato_restaurants;

    --- TOP RESTAURANT BY PRESENCE AND AVERAGE RATING

    SELECT 
        `Name`,
        COUNT(*) AS `Total Outlets`,
        ROUND(AVG(`Rating`),3) as `Average Rating`,
        ROUND(AVG(`Cost for Two`),3) as `Average Cost`
    FROM ZOMATO_RESTAURANTS
    GROUP BY `Name`
    HAVING `Total outlets`>6
    ORDER BY `Total Outlets` DESC
    LIMIT 10;

--- ONLINE ORDER IMPACTING ON RATING AND VOTES

SELECT 
    `Online Order`,
    COUNT(*) AS `Restaurant Count`,
    ROUND(AVG(`Rating`),2) as `Average Rating`,
    ROUND(SUM(`Total Number of Votes`),3) as `Total Votes`
FROM zomato_restaurants
GROUP BY `Online Order`;

--- LOCATION HOTSPOTS AND PRICING DYNAMICS

SELECT 
        `Location`,
        COUNT(*) AS `Total Outlets`,
        ROUND(AVG(`Rating`),2) as `Average Rating`,
        ROUND(AVG(`Cost for Two`),3) as `Average Cost`
    FROM ZOMATO_RESTAURANTS
    GROUP BY `Location`
    ORDER BY `Average Rating` DESC
    LIMIT 10;


--- MOST COMMON CUISINES 

SELECT 
    `Cuisines`,
    COUNT(*) AS `Market Share`
FROM zomato_restaurants
WHERE `Cuisines` is NOT NULL
GROUP BY `Cuisines`
ORDER BY `Market Share` DESC
LIMIT 10;

--- MARKET OPPORTUNITY 

SELECT 
    `Location` AS `Location`,
    COUNT(*) AS `Total Restaurants`,
    ROUND(AVG(`Rating`), 3) AS `Average Rating`,
    ROUND(AVG(`Total Number of Votes`), 0) AS `Average Votes Per Restaurant`
FROM zomato_restaurants
WHERE `Rating` IS NOT NULL
GROUP BY `Location`
HAVING `Total Restaurants` BETWEEN 10 AND 100 
   AND `Average Rating` >= 4.0
ORDER BY `Average Votes Per Restaurant` DESC
LIMIT 10;

--- Premium Pricing Analysis: Top Luxury Dining Hubs 

SELECT 
    `Location` AS `Location`,
    ROUND(AVG(`Cost For Two`), 3) AS `Average Cost For Two`,
    ROUND(AVG(`Rating`), 3) AS `Average Rating`,
    SUM(CASE WHEN `Book Table` = 'Yes' THEN 1 ELSE 0 END) AS `Restaurants With Table Booking`,
    COUNT(*) AS `Total Restaurants`
FROM zomato_restaurants
WHERE `Cost For Two` IS NOT NULL
GROUP BY `Location`
HAVING `Total Restaurants` >= 50
ORDER BY `Average Cost For Two` DESC
LIMIT 10;

--- Customer Engagement : Most Reviewed Restaurant Outlet

SELECT 
    `Name` AS `Restaurant Name`,
    `Location` AS `Location`,
    `Rest Type` AS `Establishment Type`,
    `Rating` AS `Customer Rating`,
    `Total Number of Votes` AS `Total Votes`,
    `Cost For Two` AS `Cost For Two`
FROM zomato_restaurants
ORDER BY `Total Number of Votes` DESC
LIMIT 15;


--- Digital Capability Breakdown by Restaurant Type 

SELECT 
    `Rest Type` AS `Establishment Type`,
    COUNT(*) AS `Total Outlets`,
    ROUND(AVG(`Cost For Two`), 3) AS `Average Cost For Two`,
    ROUND(AVG(`Rating`), 3) AS `Average Rating`,
    ROUND(SUM(CASE WHEN `Online Order` = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS `Online Order Percentage`,
    ROUND(SUM(CASE WHEN `Book Table` = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS `Table Booking Percentage`
FROM zomato_restaurants
GROUP BY `Rest Type`
HAVING `Total Outlets` >= 100
ORDER BY `Total Outlets` DESC
LIMIT 10;

--- Top 3 Rated Restaurants in Every Location 

WITH RankedRestaurants AS (
    SELECT 
        `Name` AS `Restaurant Name`,
        `Location` AS `Location`,
        `Rating` AS `Rating`,
        `Total Number of Votes` AS `Total Votes`,
        `Cost For Two` AS `Cost For Two`,
        DENSE_RANK() OVER (
            PARTITION BY `Location` 
            ORDER BY `Rating` DESC, `Total Number of Votes` DESC
        ) AS `Rank In Location`
    FROM zomato_restaurants
    WHERE `Rating` IS NOT NULL
)
SELECT 
    `Location`,
    `Rank In Location`,
    `Restaurant Name`,
    `Rating`,
    `Total Votes`,
    `Cost For Two`
FROM RankedRestaurants
WHERE `Rank In Location` <= 3
ORDER BY `Location` ASC, `Rank In Location` ASC;

--- Deviations From Location Averages

SELECT 
    `Name` AS `Restaurant Name`,
    `Location` AS `Location`,
    `Cost For Two` AS `Restaurant Cost`,
    ROUND(AVG(`Cost For Two`) OVER (PARTITION BY `Location`), 3) AS `Location Average Cost`,
    ROUND(`Cost For Two` - AVG(`Cost For Two`) OVER (PARTITION BY `Location`), 3) AS `Price Difference From Location Avg`,
    `Rating` AS `Rating`
FROM zomato_restaurants
WHERE `Cost For Two` IS NOT NULL
ORDER BY `Price Difference From Location Avg` DESC
LIMIT 16;

--- Price Segmentation: Tier Assignment Within Each City

WITH CategorizedPricing AS (
    SELECT 
        `Name` AS `Restaurant Name`,
        `City` AS `City`,
        `Cost For Two` AS `Cost For Two`,
        `Rating` AS `Rating`,
        NTILE(4) OVER (
            PARTITION BY `City` 
            ORDER BY `Cost For Two` ASC
        ) AS `Price Quartile`
    FROM zomato_restaurants
    WHERE `Cost For Two` IS NOT NULL
)
SELECT 
    `City` AS `City`,
    CASE `Price Quartile`
        WHEN 1 THEN '1. Budget Tier'
        WHEN 2 THEN '2. Economy Tier'
        WHEN 3 THEN '3. Mid-Range Tier'
        WHEN 4 THEN '4. Premium Tier'
    END AS `Pricing Segment`,
    COUNT(*) AS `Total Outlets`,
    ROUND(AVG(`Cost For Two`), 3) AS `Segment Average Cost`,
    ROUND(AVG(`Rating`), 3) AS `Segment Average Rating`
FROM CategorizedPricing
GROUP BY `City`, `Price Quartile`
ORDER BY `City` ASC, `Price Quartile` ASC;

--- Engagement Impact: Vote Volume vs. Location Averages

WITH EngagementMetrics AS (
    SELECT 
        `Name` AS `Restaurant Name`,
        `Location` AS `Location`,
        `Total Number of Votes` AS `Votes`,
        `Rating` AS `Rating`,
        ROUND(AVG(`Total Number of Votes`) OVER (PARTITION BY `Location`), 0) AS `Location Average Votes`,
        ROUND(AVG(`Rating`) OVER (PARTITION BY `Location`), 3) AS `Location Average Rating`
    FROM zomato_restaurants
    WHERE `Rating` IS NOT NULL AND `Total Number of Votes` > 0
)
SELECT 
    `Restaurant Name`,
    `Location`,
    `Votes`,
    `Location Average Votes`,
    `Rating`,
    `Location Average Rating`,
    ROUND(`Votes` - `Location Average Votes`, 0) AS `Vote Surplus Over Location`
FROM EngagementMetrics
WHERE `Votes` > (`Location Average Votes` * 3)
ORDER BY `Vote Surplus Over Location` DESC
LIMIT 16;

--- Market Penetration: Chain Expansion Across Neighborhoods

SELECT 
    `Name` AS `Chain Name`,
    COUNT(DISTINCT `Location`) AS `Unique Locations Covered`,
    COUNT(*) AS `Total Outlets`,
    ROUND(AVG(`Rating`), 3) AS `Average Rating`,
    ROUND(AVG(`Cost For Two`), 3) AS `Average Cost For Two`
FROM zomato_restaurants
GROUP BY `Name`
HAVING `Total Outlets` >= 5
ORDER BY `Unique Locations Covered` DESC, `Total Outlets` DESC
LIMIT 15;

--- Rating & Engagement Matrix: High vs. Low Volume Performance

WITH GlobalAverages AS (
    SELECT 
        AVG(`Rating`) AS `Global Avg Rating`,
        AVG(`Total Number of Votes`) AS `Global Avg Votes`
    FROM zomato_restaurants
    WHERE `Rating` IS NOT NULL
)
SELECT 
    CASE 
        WHEN r.`Rating` >= g.`Global Avg Rating` AND r.`Total Number of Votes` >= g.`Global Avg Votes` 
            THEN '1. Market Leaders (High Rating, High Votes)'
        WHEN r.`Rating` >= g.`Global Avg Rating` AND r.`Total Number of Votes` < g.`Global Avg Votes` 
            THEN '2. Hidden Gems (High Rating, Low Votes)'
        WHEN r.`Rating` < g.`Global Avg Rating` AND r.`Total Number of Votes` >= g.`Global Avg Votes` 
            THEN '3. Mixed Sentiment (Low Rating, High Votes)'
        ELSE '4. Underperformers (Low Rating, Low Votes)'
    END AS `Performance Quadrant`,
    COUNT(*) AS `Total Restaurants`,
    ROUND(AVG(r.`Cost For Two`), 2) AS `Average Cost For Two`
FROM zomato_restaurants r
CROSS JOIN GlobalAverages g
WHERE r.`Rating` IS NOT NULL
GROUP BY `Performance Quadrant`
ORDER BY `Performance Quadrant` ASC;

--- Popularity of Specific Cuisine Keywords

SELECT 
    `Cuisine Category`,
    COUNT(*) AS `Total Outlets Offering`,
    ROUND(AVG(`Rating`), 2) AS `Average Category Rating`,
    ROUND(AVG(`Cost For Two`), 2) AS `Average Cost For Two`
FROM (
    SELECT `Rating`, `Cost For Two`, 'Biryani' AS `Cuisine Category` FROM zomato_restaurants WHERE `Cuisines` LIKE '%Biryani%'
    UNION ALL
    SELECT `Rating`, `Cost For Two`, 'Cafe / Coffee' AS `Cuisine Category` FROM zomato_restaurants WHERE `Cuisines` LIKE '%Cafe%'
    UNION ALL
    SELECT `Rating`, `Cost For Two`, 'Pizza / Italian' AS `Cuisine Category` FROM zomato_restaurants WHERE `Cuisines` LIKE '%Pizza%' OR `Cuisines` LIKE '%Italian%'
    UNION ALL
    SELECT `Rating`, `Cost For Two`, 'Chinese / Asian' AS `Cuisine Category` FROM zomato_restaurants WHERE `Cuisines` LIKE '%Chinese%' OR `Cuisines` LIKE '%Asian%'
    UNION ALL
    SELECT `Rating`, `Cost For Two`, 'South Indian' AS `Cuisine Category` FROM zomato_restaurants WHERE `Cuisines` LIKE '%South Indian%'
    UNION ALL
    SELECT `Rating`, `Cost For Two`, 'Desserts / Bakery' AS `Cuisine Category` FROM zomato_restaurants WHERE `Cuisines` LIKE '%Desserts%' OR `Cuisines` LIKE '%Bakery%'
) AS `CuisineBreakdown`
GROUP BY `Cuisine Category`
ORDER BY `Total Outlets Offering` DESC;


-- Extreme Pricing vs. Rating Disconnect

SELECT 
    `Name` AS `Restaurant Name`,
    `Location` AS `Location`,
    `Rest Type` AS `Establishment Type`,
    `Cost For Two` AS `Cost For Two`,
    `Rating` AS `Rating`,
    `Total Number of Votes` AS `Total Votes`
FROM zomato_restaurants
WHERE `Cost For Two` > 2500 AND `Rating` < 3.5  -- High cost, poor rating
   OR `Cost For Two` < 300 AND `Rating` >= 4.3   -- Low cost, outstanding rating
ORDER BY `Cost For Two` DESC
LIMIT 15;

-- Multi-Dimensional Service Matrix (Pivot Analysis)

SELECT 
    `Online Order` AS `Online Order Status`,
    `Book Table` AS `Table Booking Status`,
    COUNT(*) AS `Total Restaurants`,
    ROUND(AVG(`Rating`), 2) AS `Average Rating`,
    ROUND(AVG(`Cost For Two`), 2) AS `Average Cost For Two`,
    ROUND(AVG(`Total Number of Votes`), 0) AS `Average Votes`
FROM zomato_restaurants
WHERE `Rating` IS NOT NULL
GROUP BY `Online Order`, `Book Table`
ORDER BY `Average Rating` DESC;

-- Multi-Cuisine Synergy vs. Single-Specialty Outlets

    WITH MenuComplexity AS (
    SELECT 
        `Name`,
        `Location`,
        `Rating`,
        `Total Number of Votes`,
        `Cost For Two`,
        -- Count commas in Cuisines string + 1 to determine cuisine count
        (LENGTH(`Cuisines`) - LENGTH(REPLACE(`Cuisines`, ',', '')) + 1) AS `Cuisine Count`
    FROM zomato_restaurants
    WHERE `Cuisines` IS NOT NULL AND `Rating` IS NOT NULL
)
SELECT 
    CASE 
        WHEN `Cuisine Count` = 1 THEN '1. Single Cuisine Specialist'
        WHEN `Cuisine Count` BETWEEN 2 AND 3 THEN '2. Standard Multi-Cuisine (2-3)'
        WHEN `Cuisine Count` BETWEEN 4 AND 5 THEN '3. Broad Menu (4-5)'
        ELSE '4. Extensive Fusion (6+)'
    END AS `Menu Diversity Tier`,
    COUNT(*) AS `Total Outlets`,
    ROUND(AVG(`Rating`), 2) AS `Average Rating`,
    ROUND(AVG(`Total Number of Votes`), 0) AS `Average Votes`,
    ROUND(AVG(`Cost For Two`), 2) AS `Average Cost`
FROM MenuComplexity
GROUP BY `Menu Diversity Tier`
ORDER BY `Menu Diversity Tier` ASC;

-- Vote Concentration (Top 20% vs. Bottom 80%)

WITH RankedVotes AS (
    SELECT 
        `Name`,
        `Location`,
        `Total Number of Votes` AS `Votes`,
        SUM(`Total Number of Votes`) OVER (ORDER BY `Total Number of Votes` DESC) AS `Running Total Votes`,
        SUM(`Total Number of Votes`) OVER () AS `Grand Total Votes`
    FROM zomato_restaurants
    WHERE `Total Number of Votes` IS NOT NULL AND `Total Number of Votes` > 0
)
SELECT 
    `Name` AS `Restaurant Name`,
    `Location` AS `Location`,
    `Votes` AS `Restaurant Votes`,
    ROUND((`Running Total Votes` * 100.0 / `Grand Total Votes`), 2) AS `Cumulative Vote Share Percentage`
FROM RankedVotes
ORDER BY `Votes` DESC
LIMIT 20;

-- Consolidated SQL Views for BI Dashboarding

-- View 1: Location Summary Metrics
CREATE VIEW vw_location_analytics AS
SELECT 
    `Location`,
    COUNT(*) AS `Total Restaurants`,
    ROUND(AVG(`Rating`), 2) AS `Average Rating`,
    ROUND(AVG(`Cost For Two`), 2) AS `Average Cost For Two`,
    SUM(`Total Number of Votes`) AS `Total Location Votes`
FROM zomato_restaurants
GROUP BY `Location`;

-- View 2: High Value Chain Benchmarks
CREATE VIEW vw_chain_performance AS
SELECT 
    `Name` AS `Chain Name`,
    COUNT(*) AS `Total Outlets`,
    ROUND(AVG(`Rating`), 2) AS `Average Rating`,
    ROUND(AVG(`Cost For Two`), 2) AS `Average Cost`
FROM zomato_restaurants
GROUP BY `Name`
HAVING `Total Outlets` >= 3;

