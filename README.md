# IKEA Gifting: Customer Analytics & RFM Segmentation

An end-to-end customer analytics project using **SQL, Python and Power BI** to identify high-value customers, flag churn risk and support targeted retention.

> **Disclaimer:** This is a portfolio project. "IKEA Gifting" is a fictional business scenario applied to a public dataset. It is not affiliated with or endorsed by IKEA, and the data is not IKEA's.

---

## Table of Contents

- [Business Problem](#business-problem)
- [Business Questions](#business-questions)
- [Dataset](#dataset)
- [Tools Used](#tools-used)
- [Project Workflow](#project-workflow)
- [RFM Segmentation Logic](#rfm-segmentation-logic)
- [Dashboard](#dashboard)
- [Recommended Actions](#recommended-actions)
- [Repository Structure](#repository-structure)
- [How to Run](#how-to-run)
- [Limitations](#limitations)
- [Author](#author)

---

## Business Problem

The business is a UK-based online retailer of gift ware and home decor, with many wholesale buyers. It has no structured view of which customers drive revenue or which are disengaging, so marketing and retention efforts are reactive. This project segments customers by value and behaviour so that effort and spend can be prioritised.

## Business Questions

1. Who are the most valuable customers, and how much revenue do they contribute?
2. Which customers have gone quiet and are at risk of churning?
3. How do customer value and retention change month over month and year over year?
4. How do customer value and churn risk differ across countries?
5. What action should be taken for each customer segment?

## Dataset

**Online Retail II**, UCI Machine Learning Repository, donated by Daqing Chen ([DOI: 10.24432/C5CG6D](https://doi.org/10.24432/C5CG6D)), licensed CC BY 4.0.

- 1,067,371 raw transaction rows
- December 2009 to December 2011
- Invoice, product, quantity, price, date, customer ID and country

## Tools Used

| Tool | Purpose |
|---|---|
| PostgreSQL | Data combining, type conversion, quality checks, deduplication |
| Python (pandas) | RFM scoring, segmentation, churn flag |
| Power BI | Interactive dashboard |

## Project Workflow

```
Raw data (2 yearly files)
   -> SQL: combine, convert types, check quality, deduplicate
   -> Python: filter, score RFM, assign segments, flag churn
   -> Power BI: visualise and explore
```

### 1. Data Cleaning (SQL)

- Combined the 2009-2010 and 2010-2011 tables with `UNION ALL`
- Converted text dates and prices to timestamp and numeric types
- Checked for missing customer IDs, missing descriptions and non-positive quantities
- Removed exact duplicate rows using `ROW_NUMBER()`

### 2. Segmentation (Python)

- Kept transactions with a customer ID and a positive quantity
- Calculated Recency, Frequency and Monetary value per customer (snapshot date: 10 December 2011)
- Scored each metric from 1 to 5 using quantiles
- Flagged customers with no purchase for more than 90 days as churned
- Exported the enriched transaction data for Power BI

## RFM Segmentation Logic

| Metric | Definition |
|---|---|
| Recency | Days since the last purchase |
| Frequency | Number of distinct invoices |
| Monetary | Total of quantity x price |

Rules are applied in order, and the first match wins:

| Segment | Rule |
|---|---|
| Champions | R >= 4, F >= 4 and M >= 4 |
| Loyal | R >= 3 and F >= 3 |
| At Risk | R <= 2 and F >= 3 |
| New | R >= 4 and F <= 2 |
| Needs Attention | R = 3 and F <= 2 |
| Lost | All remaining customers (R <= 2 and F <= 2) |

## Dashboard

The Power BI report contains:

- **Home Page:** landing and navigation
- **Business Overview:** customers, revenue, churn and trends over time
- **RFM Analysis:** segment and country comparisons
### Home Page (landing and navigation)
![Home Page](images/Home.png)

### Business Overview (customers, revenue, churn and trends over time)
![Business Overview](images/Overview.png)

### RFM Analysis (segment and country comparisons)
![RFM Analysis](images/RFM_Analysis.png)

It includes slicers for country, segment, churn status and date.

<!-- Add screenshots to an images folder, then remove these comment markers
![Home Page](images/home.png)
![Business Overview](images/overview.png)
![RFM Analysis](images/rfm.png)
-->

## Recommended Actions

| Segment | Suggested action |
|---|---|
| Champions | Reward with early access and loyalty benefits |
| Loyal | Upsell and cross-sell to raise order value |
| At Risk | Run personalised win-back campaigns |
| New | Send onboarding offers to encourage a second purchase |
| Needs Attention | Send reminders and time-limited offers |
| Lost | Try low-cost reactivation, then reduce spend |

## Repository Structure

```
├── IKEA_Gifting_BRD.docx                    # Business requirements
├── ikea_data_cleaning_and_exploration.sql   # Data cleaning
├── IKEA_RFM_Segmentation.ipynb              # RFM segmentation
├── IKEA_Dashboard.pbix                      # Power BI dashboard
└── README.md
```

## How to Run

**Prerequisites:** PostgreSQL, Python 3, Jupyter and Power BI Desktop.

1. Download the dataset from UCI and save each yearly sheet as a CSV, with dates formatted as `DD-MM-YYYY HH:MM`.
2. Run the `CREATE TABLE` statements in the SQL script, import the two CSVs, then run the rest of the script.
3. Export the cleaned table (in `psql`):
   ```sql
   \copy retail_cleaned TO 'RetailCleaned.csv' WITH (FORMAT csv, HEADER true)
   ```
4. Install the Python libraries:
   ```bash
   pip install pandas openpyxl jupyter
   ```
5. Place `RetailCleaned.csv` next to the notebook and run all cells. This creates `EcommerceDashboardData.xlsx`.
6. Open `IKEA_Dashboard.pbix`, point the data source to that Excel file and refresh.

## Limitations

- Churn uses a fixed 90-day threshold, not a predictive model.
- Wholesale and individual customers are not analysed separately.
- Rows with non-positive quantities are excluded, so Monetary value does not subtract returns or cancellations.
- Transactions without a customer ID are not segmented.
- Seasonality and promotions are not accounted for.

## Author

**Riya Bhatt**, Aspiring Data Analyst
