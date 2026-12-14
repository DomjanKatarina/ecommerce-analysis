# Data Quality Assessment

**Project:** E-Commerce Analytics & Data Quality Platform  
**Dataset:** Maven Fuzzy Factory  
**Database:** SQL Server (`raw` schema)  

## Overview

I performed an initial data-quality assessment of all six imported tables before building the staging and analytics layers. I used SQL queries to examine missing values, duplicate identifiers, value ranges, relationships between tables, and transaction consistency.

**Result:** All checks I executed passed. I found some `'NULL'` text values in the attribution columns of `website_sessions` (`utm_source`, `utm_campaign`, `utm_content`, `http_referer`). These do not represent a data-quality issue: they mark sessions with no paid campaign or no referrer (for example direct traffic). They are kept unchanged in `raw` and converted to real SQL `NULL` values in the staging layer. I did not identify any other data-quality issues requiring correction.

## Checks performed

| Table | Main checks | Result |
|---|---|---|
| `website_sessions` | Missing values, duplicate IDs, value ranges, session flags, timestamps, attribution values | Passed (`'NULL'` text in attribution columns is expected; converted to real `NULL` in staging) |
| `website_pageviews` | Missing values, duplicate IDs, URL values, timestamps and session relationships | Passed |
| `products` | Row count and product references from order items | Passed |
| `orders` | Missing values, duplicate IDs, foreign keys, user consistency, item counts, prices and timestamps | Passed |
| `order_items` | Missing values, duplicate IDs, foreign keys, primary-item consistency, prices and timestamps | Passed |
| `order_item_refunds` | Missing values, duplicate IDs, foreign keys, refund amounts, order consistency and timestamps | Passed |

## Note on customers

The source system provided customer identifiers but no customer master table. A customer dimension was therefore derived from distinct user identifiers observed in the orders and website session data.

## Conclusion and next steps

Based on these checks, I consider the imported data suitable for the next development phase. I will retain the original records in the `raw` schema and define the staging tables without introducing unnecessary cleaning steps.

This assessment covers the current imported dataset, not future loads. The `products` table received a narrower set of checks, and I have not separately documented CSV-to-database row-count reconciliation. I plan to turn the most important integrity and consistency checks into reusable validations for future imports.

**SQL evidence:** `sql/03_data_quality/001_website_sessions.sql` through `006_order_item_refunds.sql`.
