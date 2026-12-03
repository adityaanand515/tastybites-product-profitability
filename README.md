# TastyBites | Product Profitability & Pricing Strategy

**Power BI portfolio case study by Aditya Anand** · January 2024–December 2025 · 1,000 order records · 8 products

An analysis of how product mix, unit costs, and discounts shape food-service profitability. The project combines a Power BI report, an order-level dataset, and a business presentation to identify products worth protecting, promotions worth reviewing, and pricing hypotheses worth testing.

**[Read the case study](pricing-strategy-report.pdf)** · **[Download the Power BI report](tastybites-dashboard.pbix)** · **[Explore the data](orders.csv)** · **[Data dictionary](data-dictionary.md)**

![Product revenue and profit comparison from the supplied case study](product-profitability-preview.png)

## Business questions

- Which products contribute the most revenue and gross profit?
- How do product margins differ from sales volume?
- How do observed margins and order quantities vary across discount levels?
- What is the estimated upside of a discount cap or a selective price increase?

## Performance at a glance

These figures are recalculated from the included CSV using the percentage-discount convention below and reconcile with the rounded figures in the supplied PDF.

| Metric | Result |
|---|---:|
| Order records / unique order IDs | 1,000 / 1,000 |
| Units sold | 2,979 |
| Gross sales before discounts | ₹530,730.00 |
| Discounts | ₹48,419.50 |
| Net revenue | ₹482,310.50 |
| Product costs | ₹270,085.00 |
| Gross profit | ₹212,225.50 |
| Gross profit margin | 44.00% |
| Average order value | ₹482.31 |

“Gross profit” here means net revenue less the supplied product costs. It excludes overhead, tax, delivery charges, and other operating expenses absent from the dataset; it is not net business profit. Currency follows the PDF, which presents amounts in Indian rupees.

## Main findings

1. **Combo Meal leads on scale:** ₹115,040 net revenue and ₹43,760 gross profit, with a 38.04% margin.
2. **Profit is concentrated:** Combo Meal, Pizza, and Pasta account for approximately 52.69% of gross profit.
3. **Beverages earn higher margins:** Lemonade earns approximately 58.44%, followed by Cold Coffee at 53.96%. French Fries earns 50.97%.
4. **Deeper discounts coincide with lower margins:** the aggregate margin falls from 49.13% at no discount to 32.46% at a 25% discount. Average quantities remain roughly three units per order. These are descriptive comparisons, not proof of a causal discount effect.

## Pricing and promotion scenarios

| Scenario | Estimated additional gross profit |
|---|---:|
| Cap discounts above 10% at 10% | ₹19,214.00 |
| Raise prices by 5% on Cold Coffee, French Fries, and Lemonade | ₹4,958.75 |

These are static scenarios, not forecasts or demonstrated commercial results. They assume unchanged quantities, product mix, unit costs, and customer behaviour. The standalone estimates total about ₹24K, but a simultaneous policy should be recalculated because price and discount changes can interact. Validate any change through a controlled pilot and monitor volume, conversion, repeat purchase, and gross profit.

## Explore the report

The Power BI file contains four named analytical pages:

- **Executive overview:** revenue, profit, AOV, margin, discounts, and time trends.
- **Product profitability:** product contribution, margins, and volume comparisons.
- **Discount impact:** discount bands, product margins, and discount allocation.
- **Recommendations:** discount-cap and selective-price scenarios.

The supplied file also contains an auxiliary tab named `Page 1` with a units-sold card. The preview above is exported from the PDF case study rather than a new capture of the live Power BI report.

### Open locally

1. Download this repository as a ZIP or clone it, then extract it to a local folder.
2. Read `pricing-strategy-report.pdf` for the business narrative; no Power BI installation is needed.
3. Open `tastybites-dashboard.pbix` in Microsoft Power BI Desktop to inspect the report.
4. If refreshing prompts for a missing local CSV, point its source to the included `orders.csv`. The CSV has been renamed from the original `tastybites_orders.csv`; the report may retain the original local source path or table name.
5. Check that the complete dataset returns ₹482,310.50 net revenue, ₹212,225.50 gross profit, and 2,979 units. Filters will change report totals.

The CSV totals were independently checked. A live Power BI Desktop refresh has not been performed as part of this repository preparation.

## Methodology

At each row, use:

```text
DiscountRate   = COALESCE(Discount, 0) / 100
GrossSales     = Quantity × UnitPrice
DiscountAmount = GrossSales × DiscountRate
NetRevenue     = GrossSales − DiscountAmount
ProductCost    = Quantity × CostPerUnit
GrossProfit    = NetRevenue − ProductCost
```

Aggregate margin is `SUM(GrossProfit) / SUM(NetRevenue)`, rather than an unweighted average of row margins. AOV is total net revenue divided by distinct order IDs. In this dataset every order ID occurs once.

**Discount interpretation matters:** values such as `10` and `25` represent 10% and 25% for this analysis. Treating them as currency amounts produces different totals and does not reconcile with the supplied PDF. Blank discounts are treated as zero; this is an explicit analytical assumption.

### Data preparation and checks

- Preserve the supplied CSV without rewriting its values.
- Parse `OrderDate` as a date and quantity, prices, costs, and discount as numeric fields.
- Map `Meal → Meals`, `Snack → Snacks`, and `Drinks → Beverages` for consistent category analysis. Retain `Combos` as its own category.
- The supplied dataset has 259 blank discounts, no missing values in the other ten fields, no duplicate rows, and 1,000 unique order IDs.
- Coverage is 1 January 2024 through 31 December 2025.

See [analysis notes](analysis-notes.md) for reconciliation controls and scenario definitions.

### Reproduce the CSV calculations

Run the included script in PowerShell from the repository folder:

```powershell
./analyze.ps1
```

It reads `orders.csv` and writes `product_summary.csv`, `monthly_summary.csv`, and `quality_checks.json` under `analysis/output/`. No additional packages are required. Use `-InputPath` or `-OutputDirectory` to override the defaults. The script applies percentage discounts, explicitly handles blank discounts, normalizes category labels, and checks product and monthly revenue against the total.

## Repository contents

| File | Purpose |
|---|---|
| `tastybites-dashboard.pbix` | Supplied Power BI report |
| `orders.csv` | Original order data, renamed for a concise repository path |
| `pricing-strategy-report.pdf` | Supplied 13-page business case study |
| `product-profitability-preview.png` | Product comparison preview from PDF page 7 |
| `data-dictionary.md` | Fields, units, and interpretation notes |
| `analysis-notes.md` | Calculation definitions, checks, and limitations |
| `analyze.ps1` | Reproducible CSV calculations and reconciliation controls |

## Scope and provenance

This repository presents the files supplied for the TastyBites portfolio project. The original data-generation method, external source, and redistribution licence were not provided. Do not infer that these are audited business results or a validated sample of real customer behaviour. No new licence is asserted for the supplied assets.

**Skills demonstrated:** Power BI reporting, product profitability analysis, KPI definition, data reconciliation, discount analysis, scenario analysis, and business communication.
