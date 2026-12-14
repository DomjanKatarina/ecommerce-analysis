select top (100) * from raw.order_item_refunds;

-- 01. Row counts
select count(*) from raw.order_item_refunds;


-- 02. NULL checks
select
    sum(case when order_item_refund_id is null then 1 else 0 end) as null_order_item_refund_id
    , sum(case when order_item_refund_id is null then 1 else 0 end) / nullif(count(*), 0) * 100.0 as null_order_item_refund_id_perc
    , sum(case when created_at is null then 1 else 0 end) as null_created_at
    , sum(case when created_at is null then 1 else 0 end) / nullif(count(*), 0) * 100.0 as null_created_at_perc
    , sum(case when order_item_id is null then 1 else 0 end) as null_order_item_id
    , sum(case when order_item_id is null then 1 else 0 end) / nullif(count(*), 0) * 100.0 as null_order_item_id_perc
    , sum(case when order_id is null then 1 else 0 end) as null_order_id
    , sum(case when order_id is null then 1 else 0 end) / nullif(count(*), 0) * 100.0 as null_order_id_perc
    , sum(case when refund_amount_usd is null then 1 else 0 end) as null_refund_amount_usd
    , sum(case when refund_amount_usd is null then 1 else 0 end) / nullif(count(*), 0) * 100.0 as null_refund_amount_usd_perc
from
    raw.order_item_refunds;


-- 03. Check integer columns
-- min/max:
select
    min(order_item_refund_id) as min_order_item_refund_id
    , max(order_item_refund_id) as max_order_item_refund_id
    , min(order_item_id) as min_order_item_id
    , max(order_item_id) as max_order_item_id
    , min(order_id) as min_order_id
    , max(order_id) as max_order_id
from
    raw.order_item_refunds;

-- refund ID uniqueness:
select
    order_item_refund_id
    , count(*) as num_of_occurences
from
    raw.order_item_refunds
group by
    order_item_refund_id
having
    count(*) > 1;

-- orphan order item IDs:
select
    r.order_item_refund_id
    , r.order_item_id
from
    raw.order_item_refunds r
where not exists (
    select 1
    from raw.order_items oi
    where oi.order_item_id = r.order_item_id
);

-- orphan order IDs:
select
    r.order_item_refund_id
    , r.order_id
from
    raw.order_item_refunds r
where not exists (
    select 1
    from raw.orders o
    where o.order_id = r.order_id
);


-- 04. Order and order item consistency
-- Does the refund's order_id match the order_id of the original item?
select
    r.order_item_refund_id
    , r.order_item_id
    , r.order_id as refund_order_id
    , oi.order_id as original_order_id
from
    raw.order_item_refunds r
    inner join raw.order_items oi on
        r.order_item_id = oi.order_item_id
where
    r.order_id <> oi.order_id;


-- 05. Monetary value validation
-- min/max:
select
    min(refund_amount_usd) as min_refund_amount_usd
    , max(refund_amount_usd) as max_refund_amount_usd
from
    raw.order_item_refunds;

-- check whether an individual refund exceeds the original item price:
select
    r.order_item_refund_id
    , r.order_item_id
    , r.refund_amount_usd
    , oi.price_usd as original_item_price
from
    raw.order_item_refunds r
    inner join raw.order_items oi on
        r.order_item_id = oi.order_item_id
where
    r.refund_amount_usd > oi.price_usd;

-- check whether total refunds exceed the original item price:
-- multiple partial refunds may exist for the same item.
select
    r.order_item_id
    , count(*) as num_refunds
    , sum(r.refund_amount_usd) as total_refunded
    , max(oi.price_usd) as original_item_price
from
    raw.order_item_refunds r
    inner join raw.order_items oi on
        r.order_item_id = oi.order_item_id
group by
    r.order_item_id
having
    sum(r.refund_amount_usd) > max(oi.price_usd);


-- 06. Date columns
-- min/max:
select
    min(created_at) as min_created_at
    , max(created_at) as max_created_at
from
    raw.order_item_refunds;

-- check if a refund was created before the original order item:
select
    r.order_item_refund_id
    , r.order_item_id
    , r.created_at as refund_created_at
    , oi.created_at as order_item_created_at
from
    raw.order_item_refunds r
    inner join raw.order_items oi on
        r.order_item_id = oi.order_item_id
where
    r.created_at < oi.created_at;

-- check if a refund was created before the original order:
select
    r.order_item_refund_id
    , r.order_id
    , r.created_at as refund_created_at
    , o.created_at as order_created_at
from
    raw.order_item_refunds r
    inner join raw.orders o on
        r.order_id = o.order_id
where
    r.created_at < o.created_at;