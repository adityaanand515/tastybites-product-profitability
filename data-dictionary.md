# Data dictionary

Source: `orders.csv`, copied without value changes from `tastybites_orders.csv`.

The file contains 1,000 rows and 11 columns. Each row is an order record for a single product; all order IDs are unique in this file. There are no individual customer identifiers.

| Field | Type | Meaning / treatment |
|---|---|---|
| `OrderID` | Text | Order identifier; retain as text |
| `OrderDate` | Date | Order date in `YYYY-MM-DD` format |
| `ProductID` | Text | Product identifier, P001–P008 |
| `ProductName` | Text | Product label; eight distinct products |
| `Category` | Text | Source category; normalize Meal/Meals, Snack/Snacks, and Drinks/Beverages for analysis |
| `Quantity` | Integer | Units in the order record |
| `UnitPrice` | Decimal | Selling price per unit before discounts; INR following the PDF |
| `CostPerUnit` | Decimal | Supplied product cost per unit; INR following the PDF |
| `Discount` | Decimal / blank | Percentage points: 10 means 10%; blank is assumed zero |
| `CustomerType` | Text | New or Returning; a segment label, not an individual customer ID |
| `PaymentMode` | Text | Recorded payment method |

## Category mapping

| Source value | Analytical value |
|---|---|
| Meal, Meals | Meals |
| Snack, Snacks | Snacks |
| Drinks, Beverages | Beverages |
| Combos | Combos |

`Discount` has 259 blank values. Other fields are populated in all 1,000 rows. No inference about the cause of missing discounts is made. Currency is inferred from the accompanying report, not a dedicated CSV currency field.
