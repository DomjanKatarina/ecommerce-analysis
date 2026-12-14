# Entity-Relationship Diagram

**Project:** E-Commerce Analytics & Data Quality Platform


**Dataset:** Maven Fuzzy Factory


**Tables:** `data/raw/*.csv` (6 tables, `raw` schema)

## Legend

- **Bold** column name = identifier column (primary or foreign key)
- `PK` = primary key, `FK` = foreign key
- Solid line = structural relationship (FK → PK), crow's foot = many

For the cross-table data-quality tests (what should also be true between tables beyond these formal keys), see [data_quality_tests.md](data_quality_tests.md).

## Diagram

![Entity-relationship diagram of the raw Maven Fuzzy Factory tables, showing crow's-foot structural relationships only](ERD.png)

## Structural relationships

| From (FK) | To (PK) | Cardinality |
|---|---|---|
| `website_pageviews.website_session_id` | `website_sessions.website_session_id` | N : 1 |
| `orders.website_session_id` | `website_sessions.website_session_id` | 1 : 1 |
| `orders.primary_product_id` | `products.product_id` | N : 1 |
| `order_items.order_id` | `orders.order_id` | N : 1 |
| `order_items.product_id` | `products.product_id` | N : 1 |
| `order_item_refunds.order_item_id` | `order_items.order_item_id` | N : 1 |
| `order_item_refunds.order_id` | `orders.order_id` | N : 1 |

`orders.user_id` and `website_sessions.user_id` are not modeled as a formal FK → PK pair (there is no `users` table), but they are expected to be consistent — see test 3.
