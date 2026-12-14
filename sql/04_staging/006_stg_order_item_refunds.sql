create or alter view staging.order_item_refunds as

select
    order_item_refund_id
    , created_at
    , order_item_id
    , order_id
    , refund_amount_usd
from
    raw.order_item_refunds;