create or alter view staging.order_items as

select
    order_item_id
    , created_at
    , order_id
    , product_id
    , is_primary_item
    , price_usd
    , cogs_usd
from
    raw.order_items;