param(
    [string]$InputPath = (Join-Path $PSScriptRoot '..\data\tastybites_orders.csv'),
    [string]$OutputDirectory = (Join-Path $PSScriptRoot 'output')
)
$ErrorActionPreference = 'Stop'
$culture = [Globalization.CultureInfo]::InvariantCulture
$rows = Import-Csv -LiteralPath $InputPath
if (-not $rows -or $rows.Count -eq 0) { throw 'Input CSV contains no rows.' }
$required = 'OrderID','OrderDate','ProductName','Category','Quantity','UnitPrice','CostPerUnit','Discount'
foreach ($col in $required) { if ($col -notin $rows[0].PSObject.Properties.Name) { throw "Missing required column: $col" } }
$items = foreach ($row in $rows) {
    $q = [double]::Parse($row.Quantity, $culture); $price = [double]::Parse($row.UnitPrice, $culture)
    $cost = [double]::Parse($row.CostPerUnit, $culture); $discount = [double]::Parse($row.Discount, $culture)
    $category = switch ($row.Category) { 'Meal' {'Meals'} 'Meals' {'Meals'} 'Snack' {'Snacks'} 'Snacks' {'Snacks'} 'Drinks' {'Beverages'} 'Beverages' {'Beverages'} default {$row.Category} }
    [pscustomobject]@{ OrderID=$row.OrderID; Date=[datetime]::ParseExact($row.OrderDate,'yyyy-MM-dd',$culture); Product=$row.ProductName; Category=$category; Quantity=$q; GrossSales=($q*$price); Revenue=($q*$price-$discount); Profit=($q*($price-$cost)-$discount); Discount=$discount }
}
New-Item -ItemType Directory -Path $OutputDirectory -Force | Out-Null
$product = $items | Group-Object Product | ForEach-Object {
    $g=$_.Group; $sales=($g|Measure-Object GrossSales -Sum).Sum; $revenue=($g|Measure-Object Revenue -Sum).Sum; $profit=($g|Measure-Object Profit -Sum).Sum
    [pscustomobject]@{ Product=$_.Name; Orders=$g.Count; Units=($g|Measure-Object Quantity -Sum).Sum; GrossSales=[math]::Round($sales,2); NetRevenue=[math]::Round($revenue,2); GrossProfit=[math]::Round($profit,2); GrossMarginPct=[math]::Round(100*$profit/$revenue,2); DiscountAmount=[math]::Round(($g|Measure-Object Discount -Sum).Sum,2) }
} | Sort-Object NetRevenue -Descending
$monthly = $items | Group-Object { $_.Date.ToString('yyyy-MM') } | ForEach-Object {
    $g=$_.Group; [pscustomobject]@{ Month=$_.Name; Orders=$g.Count; Units=($g|Measure-Object Quantity -Sum).Sum; NetRevenue=[math]::Round(($g|Measure-Object Revenue -Sum).Sum,2); GrossProfit=[math]::Round(($g|Measure-Object Profit -Sum).Sum,2) }
} | Sort-Object Month
$product | Export-Csv -LiteralPath (Join-Path $OutputDirectory 'product_summary.csv') -NoTypeInformation -Encoding utf8
$monthly | Export-Csv -LiteralPath (Join-Path $OutputDirectory 'monthly_summary.csv') -NoTypeInformation -Encoding utf8
$gross=($items|Measure-Object GrossSales -Sum).Sum; $revenue=($items|Measure-Object Revenue -Sum).Sum; $profit=($items|Measure-Object Profit -Sum).Sum; $discount=($items|Measure-Object Discount -Sum).Sum
$checks = [ordered]@{
    row_count=$items.Count; unique_order_ids=(@($items.OrderID|Sort-Object -Unique)).Count; duplicate_order_ids=($items.Count-(@($items.OrderID|Sort-Object -Unique)).Count)
    units_sold=($items|Measure-Object Quantity -Sum).Sum; date_min=($items|Measure-Object Date -Minimum).Minimum.ToString('yyyy-MM-dd'); date_max=($items|Measure-Object Date -Maximum).Maximum.ToString('yyyy-MM-dd')
    gross_sales=[math]::Round($gross,2); net_revenue=[math]::Round($revenue,2); gross_profit=[math]::Round($profit,2); gross_margin_pct=[math]::Round(100*$profit/$revenue,2); discount_amount=[math]::Round($discount,2)
    blank_category_rows=@($items|Where-Object {[string]::IsNullOrWhiteSpace($_.Category)}).Count
    source_pdf_reported_revenue=482310; csv_revenue_difference_vs_pdf=[math]::Round($revenue-482310,2)
    source_pdf_reported_profit=212230; csv_profit_difference_vs_pdf=[math]::Round($profit-212230,2)
    note='PDF values are approximate transcribed headline figures; compare only after validating the exact measure definitions in the PBIX.'
}
$checks | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath (Join-Path $OutputDirectory 'quality_checks.json') -Encoding utf8
Write-Host "Rows: $($items.Count) | Units: $(($items|Measure-Object Quantity -Sum).Sum) | Net revenue: $([math]::Round($revenue,2)) | Gross profit: $([math]::Round($profit,2)) | Margin: $([math]::Round(100*$profit/$revenue,2))%"
