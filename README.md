# Consumer Product Injury Risk Analysis (CPSC NEISS)

Who ends up in a U.S. emergency room because of everyday products, which injuries lead to hospital admission, and
what the ER notes say that the codes don't. Built on the CPSC NEISS sample using weighted national estimates,
SQL, machine learning, deep learning on clinical narratives, LLM extraction and a Power BI dashboard.

Entry for the Imarticus Data Science Project Competition (Dec 2026).

## Why this data

NEISS is a probability sample of about 100 hospital emergency departments. Every ED visit involving a consumer
product (stairs, beds, bikes, knives, sports equipment...) is coded and gets a **statistical weight**, so the
sample can be scaled up to national estimates. Each case also has a short free-text note written by hospital staff.

Questions:
1. Which products and activities send the most people to the ER, and how does that change with age?
2. Which patients are most likely to be admitted rather than sent home? Does a model do equally well for all groups?
3. Do the narratives hold signal beyond the codes, and can an LLM turn them into structured fields reliably?

## Data

| | |
|---|---|
| Source | CPSC NEISS - https://www.cpsc.gov/Research--Statistics/NEISS-Injury-Data |
| Grain | one ED visit (sample case) with a national weight |
| Main fields | treatment date, age, sex, body part, diagnosis, disposition, location, product codes, alcohol/drug involvement, narrative, weight |

Raw files are not in the repo - see [`data/README.md`](data/README.md). A 500-row cleaned sample is in `data/sample/`.

## Project structure

```
├── notebooks/
│   ├── 01_data_cleaning_and_eda.ipynb            decoding NEISS codes, weighted EDA, Power BI tables
│   ├── 02_sql_analysis.ipynb                     weighted SQL analysis, window functions
│   ├── 03_hospitalization_risk_model.ipynb       ML with sample weights + per-group performance check
│   ├── 04_narrative_severity_deep_learning.ipynb TF-IDF vs BiGRU on ER notes, stacked with structured model
│   └── 05_llm_narrative_extraction.ipynb         Gemini, 3 prompt versions scored against official codes
├── sql/analysis_queries.sql
├── powerbi/
├── data/
└── reports/figures/
```

## Approach

**Cleaning and decoding** - combined yearly files, decoded age (values over 200 are months for children under 2),
sex, disposition, location, body part and diagnosis from the NEISS coding manual, grouped body parts into regions,
flagged fall-related cases from the narrative. All descriptive numbers use `SUM(weight)`.

**SQL** - weighted rankings and rates, top 3 products per age group with `ROW_NUMBER()`, year-over-year change per
product with `LAG()`, falls in adults 65+.

**Hospitalization risk model** - target is admitted / transferred / held for observation / died vs treated and
released. Logistic Regression, Random Forest and Gradient Boosting trained with `sample_weight`, compared on
ROC-AUC and PR-AUC, explained with permutation importance. Recall and precision are then checked per age group and
sex to see if the model misses severe cases more often for some patients.

**Narrative model** - ER notes cleaned (age/sex prefix removed, abbreviations like CHI, FX, LOC expanded), then
TF-IDF + Logistic Regression vs a bidirectional GRU in Keras. Finally the text score is averaged with the
structured model to see if the text adds information.

**LLM extraction** - Gemini extracts body part, diagnosis, mechanism and activity from the note. Body part and
diagnosis have official codes, so they are used to score three prompt versions (free text -> JSON schema with
allowed values and an abbreviation glossary -> few-shot with a "don't guess" rule).

## Results

<!-- paste after running: summary table from notebook 01, reports/ml_results.csv, reports/dl_results.csv,
     reports/prompt_results.csv and the per-group table from notebook 03 -->

### Key numbers

### Hospitalization risk model

### Text models

### Prompt versions

## Dashboard

![Dashboard](powerbi/screenshots/overview.png)

Pages: Overview, Products, Age & Body, Severity Risk. Model and DAX in [`powerbi/README.md`](powerbi/README.md).

## How to run

```python
!git clone https://github.com/spchandankandikattu/neiss-product-injury-risk.git
%cd neiss-product-injury-risk
!pip install -q -r requirements.txt
```
Put NEISS files in `data/raw/` and run notebooks 01 -> 05. Notebook 05 needs a Gemini key in Colab Secrets
(`GEMINI_API_KEY`).

## Limitations

- NEISS only covers injuries treated in an ED and linked to a product - not every injury.
- Estimates for small groups (rare products, small age bands) have wide confidence intervals; I only report
  groups with enough sample cases.
- "Severe" uses disposition as a stand-in for severity. Admission also depends on hospital practice.
- The fall flag comes from keywords in the narrative, so some falls are missed.

## Tools

Python (pandas, scikit-learn, TensorFlow/Keras, matplotlib, seaborn), SQL (SQLite), Google Gemini API, Power BI

## Author

**S P Chandan Kandikattu** - [LinkedIn](https://www.linkedin.com/in/<your-profile>)
