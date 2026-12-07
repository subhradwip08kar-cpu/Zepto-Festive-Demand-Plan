# AI-Assisted Workflow Log

## 1. Exact Prompt Used

**Task:** Draft the Context, Insight and Recommendation sections of a decision memo for the Zepto Festive Demand Plan.

**Context:** The analysis compares planned weekly units with supplier-committed weekly units across 20 SKUs. Total planned units are 33,656 and committed units are 33,170. Historical stock-out incidence is 22.5% in Festive weeks and 6.01% in Regular weeks. Five of eight focus SKUs require top-ups, with an estimated combined top-up of approximately 2,117 units. The hold-back check shows category-level gaps of -3.37%, -2.77%, -1.15% and +2.12%. No focus SKU has a Review shape flag.

**Constraints:**
- Use only the supplied verified figures.
- Do not recalculate or invent numbers.
- Do not invent reasons for observed differences.
- Name the benchmark for every comparison.
- Use neutral, concise business language.
- Keep the four main memo sections within 250 words.

**Format:** Write the Context, Insight and Recommendation sections using clear headings and concise paragraphs or action bullets. Recommendations must begin with verbs and include an owner role and due date.

## 2. First-Draft Review and Prompt Improvements

Record at least two problems that were actually found when reviewing the first AI draft.

| Problem found in first draft | Prompt change made |
|---|---|
| [Write the actual issue you found, if any—for example, an unsupported explanation for stock-outs.] | [Write the instruction added to prevent that issue.] |
| [Write the second actual issue—for example, a comparison that did not name its benchmark.] | [Write the instruction added to prevent that issue.] |

## 3. Validation Note

**Title:** Zepto Festive Demand Plan — AI-Assisted Decision Memo

**Sources:** Part A SQL outputs, `sku_plan.csv`, `focus_weeks.csv`, Part B Python cross-check results, hold-back check and completed spreadsheet workbook.

**AI usage:** AI was used to help draft and organise the decision memo and prepare concise business recommendations. Verified project figures were supplied as context.

**Manual checks performed:** [Record the checks you actually completed, such as comparing planned and committed totals, checking the eight focus SKUs, reviewing top-up results and confirming the reconciliation formulas.]

**Analysis limits:** The dataset is simulated. Historical sales can be affected by stock-outs, the hold-back comparison covers only four weeks, and the normal-distribution assumption may not fully represent demand. The data does not establish the causes of observed differences.
