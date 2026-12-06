

-- Task 6(a): Final SKU Demand Plan

WITH pre_festive AS (
    SELECT
        sku_id,
        AVG(units_sold) AS pre_avg
    FROM weekly_sales
    WHERE week_no BETWEEN 25 AND 36
      AND stockout_days = 0
    GROUP BY sku_id
),

festive AS (
    SELECT
        sku_id,
        AVG(units_sold) AS festive_avg
    FROM weekly_sales
    WHERE week_no BETWEEN 37 AND 40
      AND stockout_days = 0
    GROUP BY sku_id
),

sku_uplifts AS (
    SELECT
        f.sku_id,
        f.festive_avg / p.pre_avg AS sku_uplift
    FROM festive f
    JOIN pre_festive p
        ON f.sku_id = p.sku_id
),

category_uplifts AS (
    SELECT
        s.category,
        AVG(u.sku_uplift) AS category_uplift
    FROM sku_uplifts u
    JOIN skus s
        ON u.sku_id = s.sku_id
    GROUP BY s.category
),

current_baseline AS (
    SELECT
        sku_id,
        COUNT(*) AS clean_weeks,
        AVG(units_sold) AS baseline_units
    FROM weekly_sales
    WHERE week_no BETWEEN 77 AND 88
      AND stockout_days = 0
    GROUP BY sku_id
)

SELECT
    s.sku_id,
    s.sku_name,
    s.category,
    b.clean_weeks,
    ROUND(b.baseline_units, 2) AS baseline_units,
    ROUND(c.category_uplift, 4) AS category_uplift,
    ROUND(b.baseline_units * c.category_uplift, 0)
        AS planned_weekly_units,
    co.committed_weekly_units
FROM skus s
JOIN current_baseline b
    ON s.sku_id = b.sku_id
JOIN category_uplifts c
    ON s.category = c.category
JOIN committed_orders co
    ON s.sku_id = co.sku_id
ORDER BY s.sku_id;




-- Task 6(b): Focus Weeks Export

WITH festive_sales AS (
    SELECT
        s.sku_id,
        s.sku_name,
        s.category,
        SUM(ws.units_sold) AS total_festive_units
    FROM weekly_sales ws
    JOIN skus s
        ON ws.sku_id = s.sku_id
    WHERE ws.week_no BETWEEN 37 AND 40
    GROUP BY
        s.sku_id,
        s.sku_name,
        s.category
),

ranked_skus AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY category
            ORDER BY total_festive_units DESC, sku_id
        ) AS sku_rank
    FROM festive_sales
),

focus_list AS (
    SELECT sku_id
    FROM ranked_skus
    WHERE sku_rank <= 2
)

SELECT
    ws.week_no,
    s.sku_id,
    s.sku_name,
    s.category,
    ws.units_sold
FROM weekly_sales ws
JOIN skus s
    ON ws.sku_id = s.sku_id
JOIN focus_list f
    ON ws.sku_id = f.sku_id
WHERE ws.week_no BETWEEN 77 AND 88
  AND ws.stockout_days = 0
ORDER BY s.sku_id, ws.week_no;





-- Task 6(c): Category Uplift Using All Weeks

WITH pre_festive AS (
    SELECT
        sku_id,
        AVG(units_sold) AS pre_avg
    FROM weekly_sales
    WHERE week_no BETWEEN 25 AND 36
    GROUP BY sku_id
),

festive AS (
    SELECT
        sku_id,
        AVG(units_sold) AS festive_avg
    FROM weekly_sales
    WHERE week_no BETWEEN 37 AND 40
    GROUP BY sku_id
),

sku_uplifts AS (
    SELECT
        f.sku_id,
        f.festive_avg / p.pre_avg AS sku_uplift
    FROM festive f
    JOIN pre_festive p
        ON f.sku_id = p.sku_id
)

SELECT
    s.category,
    ROUND(AVG(u.sku_uplift), 4)
        AS category_uplift_all_weeks
FROM sku_uplifts u
JOIN skus s
    ON u.sku_id = s.sku_id
GROUP BY s.category;


-- Comparison:
-- The all-weeks category uplift is lower than the clean-week
-- category uplift across all four categories.
-- This happens because stock-out weeks record reduced sales,
-- which can understate actual customer demand.


