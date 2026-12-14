select top (100) * from raw.order_items;

-- 01. Row counts
select count(*) from raw.order_items;


-- 02. NULL checks
select
    sum(case when order_item_id is null then 1 else 0 end) as null_order_item_id
    , sum(case when order_item_id is null then 1 else 0 end) / nullif(count(*), 0) * 100.0 as null_order_item_id_perc
    , sum(case when created_at is null then 1 else 0 end) as null_created_at
    , sum(case when created_at is null then 1 else 0 end) / nullif(count(*), 0) * 100.0 as null_created_at_perc
    , sum(case when order_id is null then 1 else 0 end) as null_order_id
    , sum(case when order_id is null then 1 else 0 end) / nullif(count(*), 0) * 100.0 as null_order_id_perc
    , sum(case when product_id is null then 1 else 0 end) as null_product_id
    , sum(case when product_id is null then 1 else 0 end) / nullif(count(*), 0) * 100.0 as null_product_id_perc
    , sum(case when is_primary_item is null then 1 else 0 end) as null_is_primary_item
    , sum(case when is_primary_item is null then 1 else 0 end) / nullif(count(*), 0) * 100.0 as null_is_primary_item_perc
    , sum(case when price_usd is null then 1 else 0 end) as null_price_usd
    , sum(case when price_usd is null then 1 else 0 end) / nullif(count(*), 0) * 100.0 as null_price_usd_perc
    , sum(case when cogs_usd is null then 1 else 0 end) as null_cogs_usd
    , sum(case when cogs_usd is null then 1 else 0 end) / nullif(count(*), 0) * 100.0 as null_cogs_usd_perc
from
    raw.order_items;


-- 03. Check integer columns
-- Min/max:
select
    min(order_item_id) as min_order_item_id
    , max(order_item_id) as max_order_item_id
    , min(order_id) as min_order_id
    , max(order_id) as max_order_id
    , min(product_id) as min_product_id
    , max(product_id) as max_product_id
    , min(is_primary_item) as min_is_primary_item
    , max(is_primary_item) as max_is_primary_item
from
    raw.order_items;

-- order item ID uniqueness:
select
    order_item_id
    , count(*) as num_of_occurences
from
    raw.order_items
group by
    order_item_id
having
    count(*) > 1;

-- check primary item flag values (expected 0 or 1):
select
    is_primary_item
    , count(*) as num_of_items
from
    raw.order_items
group by
    is_primary_item;

-- Orphan order IDs:
select
    oi.order_item_id
    , oi.order_id
from
    raw.order_items oi
where not exists (
    select 1
    from raw.orders o
    where o.order_id = oi.order_id
);

-- orphan product IDs:
select
    oi.order_item_id
    , oi.product_id
from
    raw.order_items oi
where not exists (
    select 1
    from raw.products p
    where p.product_id = oi.product_id
);


-- 04. Primary product consistency
-- each order should have exactly one primary item:
select
    o.order_id
    , count(oi.order_item_id) as actual_items
    , sum(case when oi.is_primary_item = 1 then 1 else 0 end) as num_primary_items
from
    raw.orders o
    left join raw.order_items oi on
        o.order_id = oi.order_id
group by
    o.order_id
having
    sum(case when oi.is_primary_item = 1 then 1 else 0 end) <> 1;

-- check if the primary item's product matches the order's primary product:
select
    o.order_id
    , o.primary_product_id
    , oi.product_id as actual_primary_product_id
from
    raw.orders o
    inner join raw.order_items oi on
        o.order_id = oi.order_id
where
    oi.is_primary_item = 1
    and (
        oi.product_id <> o.primary_product_id
        or oi.product_id is null
        or o.primary_product_id is null
    );


-- 05. Monetary value validation
-- min/max:
select
    min(price_usd) as min_price_usd
    , max(price_usd) as max_price_usd
    , min(cogs_usd) as min_cogs_usd
    , max(cogs_usd) as max_cogs_usd
from
    raw.order_items;

-- are costs higher than the selling price?
select
    *
from
    raw.order_items
where
    cogs_usd > price_usd;


-- 06. Date columns
-- min/max:
select
    min(created_at) as min_created_at
    , max(created_at) as max_created_at
from
    raw.order_items;

-- check if an order item was created before its parent order:
select
    oi.order_item_id
    , oi.order_id
    , oi.created_at as order_item_created_at
    , o.created_at as order_created_at
from
    raw.order_items oi
    inner join raw.orders o on
        oi.order_id = o.order_id
where
    oi.created_at < o.created_at;


-- 07. Order total reconciliation
-- do the order's price_usd/cogs_usd match the sum of its order_items?
select
    o.order_id
    , o.price_usd as order_revenue
    , sum(oi.price_usd) as items_revenue
    , o.cogs_usd as order_cogs
    , sum(oi.cogs_usd) as items_cogs
from
    raw.orders o
    inner join raw.order_items oi on
        o.order_id = oi.order_id
group by
    o.order_id
    , o.price_usd
    , o.cogs_usd
having
    abs(o.price_usd - sum(oi.price_usd)) > 0.01
    or abs(o.cogs_usd - sum(oi.cogs_usd)) > 0.01;