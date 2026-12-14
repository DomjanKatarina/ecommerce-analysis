# E-Commerce Analytics: Toy Store

End-to-end analytics project on an online toy store's website and sales data, built in SQL Server with a Power BI report on top.

## Business questions

- How are revenue, gross profit and margin developing over time?
- Which products drive revenue and profit, and which get refunded most?
- How do visitors move through the website, and where do they drop off before buying?
- Which marketing campaigns, referrers and devices bring traffic that converts?

## Tech stack

- **SQL Server 2025** (SSMS) for storage, cleaning and modelling
- **Power BI** for the report
- **Git / GitHub** for version control

## Architecture

| Layer | Schema | Purpose |
|---|---|---|
| Raw | `raw` | CSV files loaded as-is |
| Staging | `staging` | 1:1 views per raw table: typed, `'NULL'` text converted to real `NULL` |
| Model | `analytics_model` | Star schema (facts + dimensions) that Power BI reads |

## Repository structure

```
├── data/raw/              # source CSVs (not committed, see Data)
├── documentation/         # necessary documents to understand data and findings
├── powerbi/               # PowerBI report
├── sql/
│   ├── 01_database_setup/      # setup of database scripts
│   ├── 02_raw_tables/          # create table scripts
│   ├── 03_data_quality/        # data quality check scripts
│   ├── 04_staging/             # staging views scripts
│   ├── 05_analytics_model/     # scripts to create star schema data model
│   ├── 06_business_analysis/   # scripts performing business analysis
├── docs/                  # findings and design notes
└── README.md
```

## Data

This project uses the **Toy Store E-Commerce Database** from the
[Maven Analytics Data Playground](https://mavenanalytics.io/data-playground/toy-store-e-commerce-database).

The raw files are not included in this repository. To reproduce the project:

1. Download the dataset from the link above.
2. Unzip the CSV files into `data/raw/`:

   ```
   data/raw/
   ├── website_sessions.csv
   ├── website_pageviews.csv
   ├── products.csv
   ├── orders.csv
   ├── order_items.csv
   └── order_item_refunds.csv
   ```

3. Load them into the `raw` schema of the `ecommerce_analytics` database
   in SQL Server, then run the scripts in order (raw → staging → analytics_model).

## Data quality

All six raw tables were checked for missing values, duplicates, value ranges and relationships. No issues requiring correction were found. See [data_quality_findings.md](documentation/data_quality_findings.md).

## Author

Katarina Domjan · [LinkedIn](https://www.linkedin.com/in/katarina-domjan/) · [GitHub Portfolio](https://github.com/DomjanKatarina)
