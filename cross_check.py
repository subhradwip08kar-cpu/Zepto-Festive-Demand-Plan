
import sqlite3

def fetch_rows(sql):
    conn = sqlite3.connect("zepto_festive.db")
    conn.row_factory = sqlite3.Row
    rows = [dict(r) for r in conn.execute(sql).fetchall()]
    conn.close()
    return rows

# ---- write your code below this line ----

# TASK 2: Load the rows
rows = fetch_rows("""
SELECT w.week_no, w.sku_id, s.category,
       w.units_sold, w.stockout_days, c.season
FROM weekly_sales w
JOIN skus s ON w.sku_id = s.sku_id
JOIN calendar_weeks c ON w.week_no = c.week_no
""")

# TASK 3: Define the functions
def clean_values(rows, sku_id, first_week, last_week):
    values = []

    for row in rows:
        if (row["sku_id"] == sku_id
            and first_week <= row["week_no"] <= last_week
            and row["stockout_days"] == 0):
            values.append(row["units_sold"])

    return values


def mean_of(values):
    return sum(values) / len(values)


# TASK 4: Cross-check every SKU baseline
sku_ids = []
sku_categories = {}

for row in rows:
    if row["sku_id"] not in sku_ids:
        sku_ids.append(row["sku_id"])

    sku_categories[row["sku_id"]] = row["category"]


failures = 0
baseline_results = {}

sql_baselines = fetch_rows("""
SELECT sku_id, ROUND(AVG(units_sold), 2) AS b
FROM weekly_sales
WHERE week_no BETWEEN 77 AND 88
  AND stockout_days = 0
GROUP BY sku_id
""")

sql_baseline_dict = {}

for row in sql_baselines:
    sql_baseline_dict[row["sku_id"]] = row["b"]


for sku_id in sorted(sku_ids):
    values = clean_values(rows, sku_id, 77, 88)

    python_baseline = round(mean_of(values), 2)
    sql_baseline = sql_baseline_dict[sku_id]

    baseline_results[sku_id] = {
        "clean_weeks": len(values),
        "baseline": python_baseline,
        "sql": sql_baseline
    }

    if python_baseline != sql_baseline:
        failures += 1


# TASK 5: Cross-check stock-out incidence
season_counts = {}

for row in rows:
    season = row["season"]

    if season not in season_counts:
        season_counts[season] = {
            "total": 0,
            "affected": 0
        }

    season_counts[season]["total"] += 1

    if row["stockout_days"] > 0:
        season_counts[season]["affected"] += 1


season_results = {}

expected_incidence = {
    "Festive": 22.50,
    "Regular": 6.01
}

for season in season_counts:
    total = season_counts[season]["total"]
    affected = season_counts[season]["affected"]

    incidence_pct = round((affected / total) * 100, 2)

    season_results[season] = incidence_pct

    if incidence_pct != expected_incidence[season]:
        failures += 1


# TASK 6: Cross-check category uplift
category_uplifts = {}

for sku_id in sku_ids:
    pre_values = clean_values(rows, sku_id, 25, 36)
    festive_values = clean_values(rows, sku_id, 37, 40)

    if len(pre_values) > 0 and len(festive_values) > 0:
        pre_mean = mean_of(pre_values)
        festive_mean = mean_of(festive_values)

        sku_uplift = festive_mean / pre_mean
        category = sku_categories[sku_id]

        if category not in category_uplifts:
            category_uplifts[category] = []

        category_uplifts[category].append(sku_uplift)


python_category_uplifts = {}

for category in category_uplifts:
    python_category_uplifts[category] = mean_of(
        category_uplifts[category]
    )


sql_uplifts = fetch_rows("""
WITH bp AS (
    SELECT sku_id, AVG(units_sold) AS a
    FROM weekly_sales
    WHERE week_no BETWEEN 25 AND 36
      AND stockout_days = 0
    GROUP BY sku_id
),
fp AS (
    SELECT sku_id, AVG(units_sold) AS a
    FROM weekly_sales
    WHERE week_no BETWEEN 37 AND 40
      AND stockout_days = 0
    GROUP BY sku_id
)
SELECT s.category, AVG(fp.a / bp.a) AS u
FROM skus s
JOIN bp ON s.sku_id = bp.sku_id
JOIN fp ON s.sku_id = fp.sku_id
GROUP BY s.category
""")

sql_uplift_dict = {}

for row in sql_uplifts:
    sql_uplift_dict[row["category"]] = row["u"]


category_results = {}

for category in python_category_uplifts:
    python_value = python_category_uplifts[category]
    sql_value = sql_uplift_dict[category]

    category_results[category] = {
        "python": python_value,
        "sql": sql_value
    }

    if abs(python_value - sql_value) >= 0.0001:
        failures += 1


# TASK 7: Generate the report
lines = []

# SKU baseline results
for sku_id in sorted(baseline_results):
    result = baseline_results[sku_id]

    if result["baseline"] == result["sql"]:
        status = "OK"
    else:
        status = "MISMATCH"

    lines.append(
        f"SKU {sku_id} | clean weeks {result['clean_weeks']} "
        f"| baseline {result['baseline']} "
        f"| SQL {result['sql']} | {status}"
    )


# Stock-out incidence results
for season in sorted(season_results):
    lines.append(
        f"{season} | stock-out incidence {season_results[season]}%"
    )


# Category uplift results
for category in sorted(category_results):
    result = category_results[category]

    if abs(result["python"] - result["sql"]) < 0.0001:
        status = "OK"
    else:
        status = "MISMATCH"

    lines.append(
        f"{category} | uplift {result['python']:.4f} "
        f"| SQL {result['sql']:.4f} | {status}"
    )


# Final result
if failures == 0:
    lines.append("ALL CHECKS PASSED")
else:
    lines.append(f"CHECKS FAILED: {failures}")


print("\n".join(lines))
