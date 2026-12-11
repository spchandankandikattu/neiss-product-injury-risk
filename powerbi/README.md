# Power BI Dashboard

File: `NEISS_Product_Injury_Dashboard.pbix`

## Tables (from `data/processed/powerbi/`)
| Table | Key | Relationship |
|---|---|---|
| fact_ed_visits | cpsc_case_number | - |
| dim_product | product_1 | 1 to many -> fact_ed_visits[product_1] |
| narratives | cpsc_case_number | 1 to 1 -> fact_ed_visits |
| risk_by_age_product | - | standalone (from notebook 03) |
| Date | Date | 1 to many -> fact_ed_visits[treatment_date] |

```DAX
Date = ADDCOLUMNS ( CALENDAR ( MIN ( fact_ed_visits[treatment_date] ), MAX ( fact_ed_visits[treatment_date] ) ),
    "Year", YEAR ( [Date] ), "Month No", MONTH ( [Date] ), "Month", FORMAT ( [Date], "MMM" ) )
```

## Measures
Always use the weight for national numbers.
```DAX
Sample Cases = COUNTROWS ( fact_ed_visits )

Est. ED Visits = SUM ( fact_ed_visits[weight] )

Est. Severe Visits = SUMX ( fact_ed_visits, fact_ed_visits[weight] * fact_ed_visits[severe] )

Severe % = DIVIDE ( [Est. Severe Visits], [Est. ED Visits] )

Est. Fall Visits = SUMX ( fact_ed_visits, fact_ed_visits[weight] * fact_ed_visits[is_fall] )

Fall % = DIVIDE ( [Est. Fall Visits], [Est. ED Visits] )

Alcohol % = DIVIDE ( SUMX ( fact_ed_visits, fact_ed_visits[weight] * fact_ed_visits[alcohol_involvement] ), [Est. ED Visits] )

Visits PY = CALCULATE ( [Est. ED Visits], SAMEPERIODLASTYEAR ( 'Date'[Date] ) )

Visits YoY % = DIVIDE ( [Est. ED Visits] - [Visits PY], [Visits PY] )

Product Rank = RANKX ( ALL ( dim_product[product_name] ), [Est. ED Visits], , DESC, DENSE )

Low Sample Flag = IF ( [Sample Cases] < 20, "Low sample - interpret with care" )
```

## Pages
1. **Overview** - cards (Est. ED Visits, Severe %, Fall %, Sample Cases), monthly trend, visits by age group, slicers for year / sex / age.
2. **Products** - top 15 products (bar), Severe % by product, YoY table, drill-through to narratives.
3. **Age & Body** - matrix age_group x body_region with heatmap formatting, diagnosis by age, location donut.
4. **Severity Risk** - risk_by_age_product table (actual vs predicted), scatter of Est. ED Visits vs Severe % per product.
