# Data

## Download
1. NEISS data: https://www.cpsc.gov/Research--Statistics/NEISS-Injury-Data (yearly files) or the NEISS Query Builder.
2. Save one or more years into `data/raw/` (`.tsv`, `.csv` or `.xlsx`).
3. Optional: download the NEISS format/lookup Excel file and put it in `data/raw/lookup/` so product codes get names.

## Folders
| Folder | Content | In git? |
|---|---|---|
| raw/ | original NEISS files | no |
| processed/ | cleaned data, Power BI tables, LLM caches | no |
| sample/ | 500 cleaned rows | yes |

## Main cleaned columns
| Column | Description |
|---|---|
| cpsc_case_number | case ID |
| treatment_date, year, month, weekday | visit date |
| age_years, age_group | decoded age |
| sex_label, body_part_label, body_region, diagnosis_label, disposition_label, location_label | decoded codes |
| severe | 1 = admitted / transferred / held / died |
| product_1, product_name | first product involved |
| is_fall | fall keyword found in narrative |
| alcohol_involvement, drug_involvement, fire_involvement | 0/1 |
| narrative | ER note |
| stratum, psu, weight | sample design; weight = national estimate multiplier |
