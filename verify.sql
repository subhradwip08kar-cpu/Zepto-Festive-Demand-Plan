
-- Database verification

-- 1. Count SKUs
SELECT COUNT(*) AS total_skus
FROM skus;
-- Result= 21

-- 2. Count calendar weeks
SELECT COUNT(*) AS total_weeks
FROM calendar_weeks;
-- Result= 92

-- 3. Count weekly sales records
SELECT COUNT(*) AS total_sales_records
FROM weekly_sales;
--Result= 1760

-- 4. Count committed orders
SELECT COUNT(*) AS total_committed_orders
FROM committed_orders;
--Result= 20

-- 5. Count weeks by season
SELECT season, COUNT(*) AS total_weeks
FROM calendar_weeks
GROUP BY season;
--Result:
--- Festive - 8
--- Regular - 84

