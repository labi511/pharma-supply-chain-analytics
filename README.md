# Pharma Supply Chain Delivery & Demand Analytics

**Live Resource:**
- [Google Sheets Workbook (with SQL `=QUERY()`)](https://docs.google.com/spreadsheets/d/1qXJOn9kQ_hG4ddp3i7DbfRANuAv0jd5e38mrwQjBJJM/edit?usp=sharing)


![Power BI Page 1 - Overview](images/dashboard_exec.overview.png)
![Power BI Page 2 - Mode & Vendor Reliability](images/dashboard_reliability overview.png)

## What this project is about
This project analyzes historical pharmaceutical and health-commodity shipments to:
1. Measure on-time delivery performance across transport modes, vendors, countries, and years using **SQL**, **Excel / Google Sheets**, and **Power BI**.
2. Forecast quarterly shipment volume and score late-delivery risk at dispatch using **Python (`scikit-learn`)** on **Kaggle**.

## Dataset & Important Notes
- **Dataset:** USAID Supply Chain Shipment Pricing Data (SCMS Delivery History) — **10,324 shipment lines** from May 2006 to Sep 2015, US government open data ([source copy](https://github.com/MSadriAghdam/Supply-Chain-Prediction_Neural-Network-ML)), trimmed to 11 columns in `data/scms_shipments.csv`.
- **Important Data Notes:**
  - Text dates (e.g., `2-Jun-06`) were converted to standard `YYYY-MM-DD` dates.
  - Non-numeric freight and weight entries (such as `"Freight Included in Commodity Cost"` and `"Weight Captured Separately"`) were treated as blank/`NULL`; recorded freight totals cover only the **6,198 lines** with numeric freight.
  - Missing or `N/A` transport modes (360 lines) were labeled `"Not recorded"`.
  - 2006 (May–Dec) and 2015 (Jan–Sep) are partial years.

## Platforms & Tools Used
- **SQL (Browser):** SQLite Online (`sql/analysis.sql`)
- **Spreadsheets:** Microsoft Excel & Google Sheets (`excel/supply_chain_analysis.xlsx`)
- **BI Dashboard:** Power BI Desktop (`powerbi/dashboard.pbix`)
- **Machine Learning:** Kaggle Notebooks / Python (`pandas`, `scikit-learn`, `matplotlib`)

## Key Findings
- **Headline Totals:** **10,324** shipment lines, **$1.63B** (`$1,627,584,457`) shipped value, **$68.8M** (`$68,817,849`) recorded freight, and **88.51%** on-time delivery (`1,186` late lines; `11.49%` late rate).
- **By Shipment Mode:** **Air** had the highest on-time rate at **90.40%** (`$5.26/kg`), compared to **Air Charter** (**88.46%**, `$2.73/kg`), **Truck** (**83.92%**, `$1.59/kg`), and **Ocean** (**82.48%**, `$1.85/kg`).
- **By Vendor (≥ 50 shipments):** `"SCMS from RDC"` (regional distribution centers) had the highest late rate at **17.15%** (`927` late out of `5,404`), followed by **Aurobindo Pharma Limited** (**14.07%**) and **CIPLA LIMITED** (**13.14%**).
- **By Country & Year:** Among the top 10 countries by value, **Mozambique** had the lowest on-time rate (**81.62%**). Overall on-time performance dipped to **76.17% in 2011** before recovering to **91.46% in 2012**.
- **Predictive Modeling (Python):**
  - *Quarterly Demand Forecast (Ridge Regression, `2014Q3–2015Q2` holdout):* **11.15% MAPE** (`47.3` shipments MAE).
  - *Late-Delivery Risk Classifier (Random Forest trained on `≤2013`, tested on `2014–2015`):* **0.784 ROC-AUC**, capturing a **29.38%** late rate in the top 20% risk-ranked shipments (**1.95x lift** over the `15.10%` test baseline).

![Quarterly Demand Forecast and Late-Delivery Risk Drivers](images/ml_forecast_and_risk.png)

## How to Run the Resources
- **SQL (`sql/analysis.sql`):** Open [sqliteonline.com](https://sqliteonline.com), import `data/scms_shipments.csv` as table `scms_shipments` (delimiter: `,`, escape: `"`, first line as column names), run the `CREATE VIEW shipments` statement first, then run queries `Q1`–`Q6`.
- **Excel (`excel/supply_chain_analysis.xlsx`):** Open in Excel Desktop. `Summary` calculates live KPIs from `Data` using `COUNTIFS`, `SUMIFS`, and `AVERAGEIFS`.
- **Google Sheets:** Open the live link above (or upload the `.xlsx` file) and check `SQL_and_Excel` cell `B5`, which runs `=QUERY(Data!A:M, "select C, count(A), avg(L) where C is not null group by C", 1)`.
- **Power BI (`powerbi/dashboard.pbix`):** Open in Power BI Desktop (`supply_chain_analysis.xlsx` must be saved first so formula columns `is_late` and `year` are cached).
- **Kaggle Notebook:** Upload `data/scms_shipments.csv` as an input dataset