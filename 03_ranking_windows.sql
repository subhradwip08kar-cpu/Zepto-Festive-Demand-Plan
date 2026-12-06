

-- 5(a) Focus List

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
)

SELECT
    sku_id,
    sku_name,
    category,
    total_festive_units,
    sku_rank
FROM ranked_skus
WHERE sku_rank <= 2
ORDER BY category, sku_rank;



-- 5(b) Running Total

WITH weekly_units AS (
    SELECT
        ws.week_no,
        SUM(ws.units_sold) AS units
    FROM weekly_sales ws
    JOIN skus s
        ON ws.sku_id = s.sku_id
    WHERE s.category = 'Sweets & Mithai'
      AND ws.week_no BETWEEN 33 AND 40
    GROUP BY ws.week_no
)

SELECT
    week_no,
    units,
    SUM(units) OVER (
        ORDER BY week_no
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND CURRENT ROW
    ) AS running_units
FROM weekly_units
ORDER BY week_no;

