use Banggood_data;
GO

-- Average price per category (Ordered High to Low)

SELECT
Category,
-- Correct T-SQL syntax to count all rows in the group:
COUNT(*) AS Product_Count,
-- Calculate and format the average price to two decimal places:
CAST(AVG(Price_USD) AS DECIMAL(10, 2)) AS Avg_Price_USD
FROM
dbo.products
GROUP BY
Category
ORDER BY
Avg_Price_USD DESC;


-- Average rating per category

SELECT
Category,
-- Count of ALL products in the category
COUNT(*) AS Product_Count,
-- Calculate and format the average rating for ALL products (including 0.0)
CAST(AVG(Rating) AS DECIMAL(3, 2)) AS Avg_Rating
FROM
dbo.products -- Confirmed working table name
GROUP BY
Category
ORDER BY
Avg_Rating DESC;


-- Product count per category

SELECT
Category,
-- COUNT() reliably counts all rows in each group
COUNT(Title) AS Product_Count
FROM
dbo.products -- Confirmed working table name
GROUP BY
Category
ORDER BY
Product_Count DESC;


-- Top 5 reviewed items per category

WITH RankedProducts AS (
SELECT
Category,
Title,
Reviews,
Rating,
Price_USD,
-- Assigns a unique, sequential rank within each Category, ordered by Reviews (highest first)
ROW_NUMBER() OVER (
PARTITION BY Category
ORDER BY Reviews DESC
) AS Category_Rank
FROM
dbo.products -- Confirmed working table name
WHERE
Reviews > 0 -- Optional: Only consider products that actually have reviews
)
SELECT
Category,
Title,
Reviews,
Rating,
CAST(Price_USD AS DECIMAL(10, 2)) AS Price_USD -- Formatting price for clarity
FROM
RankedProducts
WHERE
Category_Rank <= 5 -- Filters the results to include only the Top 5 items per category
ORDER BY
Category, Reviews DESC;


-- Stock availability percentage

WITH TotalProducts AS (
-- 1. Find the total number of products in the table
SELECT COUNT(*) AS TotalCount FROM dbo.products
)
SELECT
T1.Price_Category,
COUNT(Title) AS Product_Count,
-- 2. Calculate the percentage: (Count / Total) * 100
-- Casting is necessary to ensure floating-point division
CAST( (CAST(COUNT(*) AS DECIMAL(10, 2)) * 100 / T2.TotalCount) AS DECIMAL(5, 2)) AS Percentage_of_Total
FROM
dbo.products T1
CROSS JOIN
TotalProducts T2 -- Joins every Price_Category count to the single TotalCount value
GROUP BY
T1.Price_Category, T2.TotalCount -- Group by both columns is required for the aggregation
ORDER BY
Percentage_of_Total DESC;