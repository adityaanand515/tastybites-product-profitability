# TastyBites | Product Profitability & Pricing Analysis

![Analysis period](https://img.shields.io/badge/period-Jan%202024%E2%80%93Dec%202025-orange) ![Orders](https://img.shields.io/badge/orders-1%2C000-blue) ![Units](https://img.shields.io/badge/units-2%2C979-green) ![Power%20BI](https://img.shields.io/badge/Power%20BI-dashboard-yellow)

A reproducible product-level profitability review of TastyBites order data, with practical pricing and promotion recommendations. The repository includes the supplied Power BI report and strategy deck alongside a transparent CSV-based recalculation.

> **Data reconciliation note:** The supplied PDF dashboard reports ₹482.31K revenue, ₹212.23K profit, and ₹48.42K discounts. Applying the documented formulas to the supplied CSV yields ₹521.61K revenue, ₹251.52K profit, and ₹9.13K discount amount. These figures do not reconcile. This README and the generated tables use the CSV calculation; the PDF and PBIX are retained as source deliverables and are not represented as validated against this recalculation.

## Executive summary

| Metric | CSV recalculation |
|---|---:|
| Order rows | 1,000 |
| Units sold | 2,979 |
| Gross sales before discounts | ₹530,730 |
| Net revenue | ₹521,605 |
| Gross profit | ₹251,520 |
| Gross margin | 48.2% |
| Recorded order discounts | ₹9,125 (1.7% of gross sales) |
| Date range | Jan 2024–Dec 2025 |

### What the data says

- **Combo Meal is the largest contributor by scale:** ₹125,550 revenue and ₹54,270 gross profit, the highest among the eight products. Its 43.2% margin is below the portfolio average.
- **Beverages earn the strongest margin:** Cold Coffee (57.2%) and Lemonade (61.0%) lead product margin. Test modest pricing or targeted bundles while watching conversion and repeat purchase.
- **Combo Meal, Pizza, and Pasta concentration matters:** together they contribute ₹134,345 (53.4%) of calculated gross profit. Protect availability and monitor costs on these high-impact products.
- **The source category labels need cleanup:** `Meal`/`Meals` and `Snack`/`Snacks` are inconsistent, and `Combo Meal` is assigned to `Combos` in the PDF but has no category mapping in the CSV. Product-level summaries are therefore more dependable than source category rollups.
- **Do not claim causal discount lift from this file:** the CSV has order discount amounts but no counterfactual or experiment design. Discount and price tests should be evaluated with a controlled pilot.

## Product performance

| Product | Orders | Units | Net revenue | Gross profit | Margin |
|---|---:|---:|---:|---:|---:|
| Combo Meal | 128 | 396 | ₹125,550 | ₹54,270 | 43.2% |
| Pizza | 123 | 367 | ₹90,790 | ₹43,080 | 47.5% |
| Pasta | 130 | 382 | ₹82,835 | ₹36,995 | 44.7% |
| Burger | 122 | 360 | ₹63,445 | ₹31,045 | 48.9% |
| Sandwich | 130 | 388 | ₹53,100 | ₹25,940 | 48.9% |
| Cold Coffee | 126 | 355 | ₹41,455 | ₹23,705 | 57.2% |
| French Fries | 132 | 401 | ₹39,045 | ₹21,000 | 53.8% |
| Lemonade | 109 | 330 | ₹25,385 | ₹15,485 | 61.0% |

## Recommendations

1. **Pilot a discount guardrail.** Start with a 10% cap for discretionary discounts, with documented exceptions. Compare contribution profit and order volume against a holdout group before scaling.
2. **Test selective price increases.** Trial a small increase on Cold Coffee, Lemonade, and French Fries in a limited market or period. Track units, net revenue, gross profit, and repeat rate; do not assume demand remains constant.
3. **Protect the high-contribution core.** Monitor ingredient cost and availability for Combo Meal, Pizza, and Pasta. A small margin improvement on these large contributors may matter more than a large percentage gain on a low-volume item.
4. **Repair category governance.** Standardize category values and assign every product, especially Combo Meal, to a single documented category before publishing category-level conclusions.
5. **Improve measurement.** Add promotion ID, discount rate, channel, store, and experiment/eligibility fields. Current data supports descriptive analysis, not causal claims about discount effectiveness or customer retention.

## Methodology

- **Gross sales:** `Quantity × UnitPrice`
- **Net revenue:** `Gross sales − Discount`
- **Gross profit:** `Quantity × (UnitPrice − CostPerUnit) − Discount`
- **Gross margin:** `Gross profit ÷ Net revenue`
- **Discount amount:** sum of the CSV `Discount` field. The CSV does not define whether this is a currency amount or a percentage; this analysis treats it as a per-order currency amount, consistent with the column’s numeric values. Confirm the business definition before external reporting.
- Currency is shown as Indian rupees (₹), following the supplied strategy report. The CSV itself has no currency field.
- Category normalization maps Meal → Meals, Snack → Snacks, and Drinks → Beverages for analytical consistency; Combo Meal remains unmapped because its CSV category is blank/other.

## Reproduce

Run in PowerShell 7 or Windows PowerShell:

```powershell
./analysis/analyze.ps1
```

The script writes `product_summary.csv`, `monthly_summary.csv`, and `quality_checks.json` into `analysis/output/`.

## Repository contents

- `data/tastybites_orders.csv` — supplied order-level source data
- `reports/pricing-strategy-report.pdf` — supplied 13-page presentation/report
- `reports/tastybites-dashboard.pbix` — supplied Power BI report
- `analysis/analyze.ps1` — reproducible calculations, normalization, and data quality checks
- `analysis/output/` — generated product/month summaries and quality profile

## Data limitations

The CSV does not define currency, discount semantics, tax/refund treatment, or whether rows are transactions vs. consolidated order lines. `OrderID` is unique in the supplied file, but the unit count is greater than the row count. No customer identifier, store/channel, or experimental treatment field is present. Treat recommendations as test hypotheses, not guaranteed profit forecasts.

## Source files

Prepared from the TastyBites CSV, PDF, and PBIX supplied in the project folder. The PDF is dated 20 October 2026. Calculated figures in this repository are independently recomputed from the CSV using the formulas above.
