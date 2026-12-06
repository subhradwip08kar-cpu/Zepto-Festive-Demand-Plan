
-- Task 8: Indexing

-- Before creating the index
EXPLAIN QUERY PLAN
SELECT *
FROM weekly_sales
WHERE sku_id = 13;

-- Create an index
CREATE INDEX idx_ws_sku
ON weekly_sales(sku_id);

-- After creating the index
EXPLAIN QUERY PLAN
SELECT *
FROM weekly_sales
WHERE sku_id = 13;
