-------------------

-- 3(a) WHERE
SELECT *
FROM skus
WHERE category = 'Pooja & Decor';


-- 3(b) DISTINCT
SELECT DISTINCT category
FROM skus;


-- 3(c) ORDER BY + LIMIT
SELECT sku_name, unit_price_inr
FROM skus
ORDER BY unit_price_inr DESC
LIMIT 3;


-- 3(d) IN
SELECT * FROM skus
WHERE category IN ('Sweets & Mithai', 'Pooja & Decor');


-- 3(e) BETWEEN
SELECT sku_name, unit_price_inr
FROM skus
WHERE unit_price_inr BETWEEN 100 AND 300;


-- 3(f) LIKE
SELECT sku_id, sku_name
FROM skus
WHERE sku_name LIKE '%Box%';


-- 3(g) IS NULL
SELECT * FROM skus
WHERE lead_time_days IS NULL;


-- 3(h) Alias + ROUND
SELECT
    sku_name,
    unit_price_inr,
    ROUND(unit_price_inr * 0.18, 2) AS tax_amount
FROM skus;


------------
