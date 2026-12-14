# Cross-Table Data-Quality Tests

These are the cross-table consistency checks referenced by the numbered, dashed lines below. Each number corresponds to a connector between two columns in different tables that should agree with each other, but is not enforced by a formal foreign key. For the structural (PK/FK) relationships between these tables, see [ERD.md](ERD.md).

Each test is implemented as a SQL query in `sql/03_data_quality/`; see [data_quality_findings.md](data_quality_findings.md) for the overall results (all checks currently pass).

## Diagram

![Schema showing the cross-table data-quality test connections, numbered and dashed](data_quality_tests.png)

| # | Tables / columns involved | Test | SQL source |
|---|---|---|---|
| 1 | `website_pageviews.created_at` vs `website_sessions.created_at` | A pageview cannot be created before the session it belongs to. | `001_website_sessions.sql` §08, `002_website_pageviews.sql` §07 |
| 2 | `orders.created_at` vs `website_sessions.created_at` | An order cannot be created before the website session that generated it. | `004_orders.sql` §05 |
| 3 | `orders.user_id` vs `website_sessions.user_id` | The user on an order must match the user of the session referenced by `orders.website_session_id`. | `004_orders.sql` §03 |
| 4 | `orders.items_purchased` vs `COUNT(order_items.order_item_id)` | The item count recorded on the order must equal the number of `order_items` rows for that `order_id`. | `004_orders.sql` §03 |
| 5 | `order_items.created_at` vs `orders.created_at` | An order item cannot be created before its parent order. | `005_order_items.sql` §06 |
| 6 | `order_items.product_id` (where `is_primary_item = 1`) vs `orders.primary_product_id` | The product of the primary order item must match the order's recorded primary product. | `005_order_items.sql` §04 |
| 7 | `order_item_refunds.order_id` vs `order_items.order_id` | A refund's `order_id` must match the `order_id` of the order item it refunds (joined via `order_item_id`). | `006_order_item_refunds.sql` §04 |
| 8 | `order_item_refunds.refund_amount_usd` vs `order_items.price_usd` | A single refund amount cannot exceed the price originally paid for that order item. | `006_order_item_refunds.sql` §05 |
| 9 | `SUM(order_item_refunds.refund_amount_usd)` (grouped by `order_item_id`) vs `order_items.price_usd` | The total of all (potentially partial) refunds for an order item cannot exceed the item's original price. | `006_order_item_refunds.sql` §05 |
| 10 | `order_item_refunds.created_at` vs `order_items.created_at` | A refund cannot be created before the original order item it refunds. | `006_order_item_refunds.sql` §06 |
| 11 | `order_item_refunds.created_at` vs `orders.created_at` | A refund cannot be created before the original order. | `006_order_item_refunds.sql` §06 |
| 12 | `orders.price_usd` vs `SUM(order_items.price_usd)` | The order's recorded revenue (`price_usd`) must equal the sum of its order items' prices. | `005_order_items.sql` §07 |
| 13 | `orders.cogs_usd` vs `SUM(order_items.cogs_usd)` | The order's recorded cost of goods sold (`cogs_usd`) must equal the sum of its order items' COGS. | `005_order_items.sql` §07 |

## Notes

- Tests 1, 2, 5, 10 and 11 are temporal ordering checks (child event cannot precede its parent event).
- Tests 3 and 6 are redundant-attribute consistency checks (a value is stored in two places and must agree).
- Tests 4, 12 and 13 are aggregate consistency checks (a stored count/total must match a derived aggregate).
- Tests 8 and 9 are monetary bound checks (a derived amount cannot exceed its reference amount), at the individual-refund and total-refund level respectively.
- Structural (FK → PK) relationships — e.g. `order_items.order_id → orders.order_id` — are enforced as orphan checks in the same SQL files but are shown as solid lines in the ERD rather than as numbered tests here, since they are referential-integrity checks rather than cross-table value comparisons.
