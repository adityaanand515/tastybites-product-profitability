param(
    [string]$InputPath = (Join-Path $PSScriptRoot 'orders.csv'),
    [string]$OutputDirectory = (Join-Path $PSScriptRoot 'analysis/output')
)

$ErrorActionPreference = 'Stop'
$culture = [Globalization.CultureInfo]::InvariantCulture
$rows = @(Import-Csv -LiteralPath $InputPath)
if ($rows.Count -eq 0) { throw 'Input CSV contains no rows.' }
$required = 'OrderID','OrderDate','ProductName','Category','Quantity','UnitPrice','CostPerUnit','Discount'
foreach ($column in $required) {
    if ($column -notin $rows[0].PSObject.Properties.Name) { throw "Missing required column: $column" }
}

$items = @(foreach ($row in $rows) {
    $quantity = [decimal]::Parse($row.Quantity, $culture)
    $price = [decimal]::Parse($row.UnitPrice, $culture)
    $cost = [decimal]::Parse($row.CostPerUnit, $culture)
    # The source Discount field contains percentage points; blank means zero here.
    $blankDiscount = [string]::IsNullOrWhiteSpace($row.Discount)
    $discountPct = if ($blankDiscount) { [decimal]0 } else { [decimal]::Parse($row.Discount, $culture) }
    if ($quantity -le 0 -or $quantity -ne [decimal]::Truncate($quantity)) { throw "Invalid quantity: $($row.OrderID)" }
    if ($price -lt 0 -or $cost -lt 0 -or $discountPct -lt 0 -or $discountPct -gt 100) { throw "Invalid price, cost, or discount: $($row.OrderID)" }
    $category = switch ($row.Category) {
        'Meal' { 'Meals' }; 'Meals' { 'Meals' }
        'Snack' { 'Snacks' }; 'Snacks' { 'Snacks' }
        'Drinks' { 'Beverages' }; 'Beverages' { 'Beverages' }
        default { $row.Category }
    }
    $gross = $quantity * $price
    $discount = $gross * $discountPct / 100
    $revenue = $gross - $discount
    [pscustomobject]@{
        OrderID = $row.OrderID
        Date = [datetime]::ParseExact($row.OrderDate, 'yyyy-MM-dd', $culture)
        Product = $row.ProductName
        Category = $category
        Quantity = $quantity
        GrossSales = $gross
        Revenue = $revenue
        Profit = $revenue - ($quantity * $cost)
        Discount = $discount
        BlankDiscount = $blankDiscount
        DiscountCapGain = $gross * [math]::Max($discountPct - 10, 0) / 100
        PriceRiseGain = if ($row.ProductName -in 'Cold Coffee','French Fries','Lemonade') { $revenue * [decimal]0.05 } else { [decimal]0 }
    }
})

# Decimal aggregation preserves currency precision before final rounding.
function Sum-Field($records, [string]$field) {
    $sum = [decimal]0
    foreach ($record in $records) { $sum += [decimal]$record.$field }
    return $sum
}
function Margin-Percent([decimal]$profit, [decimal]$revenue) {
    if ($revenue -eq 0) { return $null }
    return [math]::Round(100 * $profit / $revenue, 2)
}

$product = $items | Group-Object Product | ForEach-Object {
    $group = $_.Group
    $revenue = Sum-Field $group Revenue
    $profit = Sum-Field $group Profit
    [pscustomobject]@{
        Product = $_.Name; Orders = $group.Count; Units = Sum-Field $group Quantity
        GrossSales = Sum-Field $group GrossSales; NetRevenue = $revenue
        GrossProfit = $profit; GrossMarginPct = Margin-Percent $profit $revenue
        DiscountAmount = Sum-Field $group Discount
    }
} | Sort-Object NetRevenue -Descending
$monthly = $items | Group-Object { $_.Date.ToString('yyyy-MM') } | ForEach-Object {
    $group = $_.Group
    [pscustomobject]@{
        Month = $_.Name; Orders = $group.Count; Units = Sum-Field $group Quantity
        NetRevenue = Sum-Field $group Revenue; GrossProfit = Sum-Field $group Profit
    }
} | Sort-Object Month

$gross = Sum-Field $items GrossSales
$revenue = Sum-Field $items Revenue
$profit = Sum-Field $items Profit
$discount = Sum-Field $items Discount
$uniqueIds = @($items.OrderID | Sort-Object -Unique).Count
$sortedDates = @($items.Date | Sort-Object)
$checks = [ordered]@{
    row_count = $items.Count
    unique_order_ids = $uniqueIds
    duplicate_order_ids = $items.Count - $uniqueIds
    units_sold = Sum-Field $items Quantity
    date_min = $sortedDates[0].ToString('yyyy-MM-dd')
    date_max = $sortedDates[-1].ToString('yyyy-MM-dd')
    gross_sales = $gross
    net_revenue = $revenue
    gross_profit = $profit
    gross_margin_pct = Margin-Percent $profit $revenue
    discount_amount = $discount
    blank_discount_rows = @($items | Where-Object BlankDiscount).Count
    blank_category_rows = @($items | Where-Object { [string]::IsNullOrWhiteSpace($_.Category) }).Count
    discount_cap_gain = Sum-Field $items DiscountCapGain
    selective_price_rise_gain = Sum-Field $items PriceRiseGain
    revenue_identity_difference = $gross - $discount - $revenue
    product_revenue_difference = (Sum-Field $product NetRevenue) - $revenue
    monthly_revenue_difference = (Sum-Field $monthly NetRevenue) - $revenue
    note = 'Discount is percentage points; blanks are assumed zero. Scenarios assume unchanged quantities and costs. Live Power BI refresh is not validated by this script.'
}

New-Item -ItemType Directory -Path $OutputDirectory -Force | Out-Null
$product | Export-Csv -LiteralPath (Join-Path $OutputDirectory 'product_summary.csv') -NoTypeInformation -Encoding utf8
$monthly | Export-Csv -LiteralPath (Join-Path $OutputDirectory 'monthly_summary.csv') -NoTypeInformation -Encoding utf8
$checks | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath (Join-Path $OutputDirectory 'quality_checks.json') -Encoding utf8
Write-Host "Rows: $($items.Count) | Net revenue: $revenue | Gross profit: $profit | Margin: $(Margin-Percent $profit $revenue)%"
