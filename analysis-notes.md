# Calculation and reconciliation notes

## Source and controls

The included CSV covers 2024-01-01 through 2025-12-31, with 1,000 rows, 1,000 distinct order IDs, eight products, and 2,979 units. There are no duplicate rows. All fields are populated except 259 blank discounts.

Use `Discount / 100` as the row discount rate and replace blank discounts with zero for this analysis. This convention reproduces the supplied PDF totals; treating Discount as a currency amount does not. The original CSV is retained unchanged.

| Control | Recalculated amount |
|---|---:|
| SUM(Quantity × UnitPrice) | ₹530,730.00 |
| SUM(Quantity × UnitPrice × discount rate) | ₹48,419.50 |
| Net revenue | ₹482,310.50 |
| SUM(Quantity × CostPerUnit) | ₹270,085.00 |
| Gross profit | ₹212,225.50 |
| Gross profit / net revenue | 44.001841% |

The rounded revenue, profit, and discount amounts reconcile to PDF page 4. These checks do not validate all internal PBIX formulas or establish that a Power BI refresh succeeds on another machine.

## Scenario definitions

**Discount cap:** sum `GrossSales × MAX(DiscountRate − 0.10, 0)`. Result: ₹19,214 additional gross profit if costs and quantities remain unchanged.

**Selective price rise:** sum `NetRevenue × 0.05` for Cold Coffee, French Fries, and Lemonade. Result: ₹4,958.75 if the discount percentage, quantity, and cost per unit remain unchanged.

The scenarios are independent estimates. Their arithmetic sum is ₹24,172.75; a simultaneous policy needs a combined calculation that captures interactions. They exclude demand response, competitor reactions, and implementation costs.

## Interpretation limits

- Observational comparisons across discount bands cannot establish discount-driven volume, retention, or profit lift.
- `CustomerType` is not a customer ID, so repeat-customer behaviour cannot be tracked longitudinally from this file alone.
- Costs represent only the supplied product cost field. The dataset does not establish net operating profit.
- Data provenance and the meaning of missing discounts were not documented in the source folder.
- The PBIX contains an auxiliary `Page 1` tab as well as four named report pages. The original PBIX and PDF have not been modified.
