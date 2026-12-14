select TOP (100) * from raw.orders;

-- 01. Row counts
select count(*) from raw.orders;


-- 02. NULL and placeholder checks
select
	sum(case when order_id is null then 1 else 0 end) as null_order_id
	, sum(case when order_id is null then 1 else 0 end) / nullif(count(*), 0) * 100.0 as null_order_id_perc
	, sum(case when created_at is null then 1 else 0 end) as null_created_at
	, sum(case when created_at is null then 1 else 0 end) / nullif(count(*), 0) * 100.0 as null_created_at_perc
	, sum(case when website_session_id is null then 1 else 0 end) as null_website_session_id
	, sum(case when website_session_id is null then 1 else 0 end) / nullif(count(*), 0) * 100.0 as null_website_session_id_perc
	, sum(case when user_id is null then 1 else 0 end) as null_user_id
	, sum(case when user_id is null then 1 else 0 end) / nullif(count(*), 0) * 100.0 as null_user_id_perc
	, sum(case when primary_product_id is null then 1 else 0 end) as null_primary_product_id
	, sum(case when primary_product_id is null then 1 else 0 end) / nullif(count(*), 0) * 100.0 as null_primary_product_id_perc
	, sum(case when items_purchased is null then 1 else 0 end) as null_items_purchased
	, sum(case when items_purchased is null then 1 else 0 end) / nullif(count(*), 0) * 100.0 as null_items_purchased_perc
	, sum(case when price_usd is null then 1 else 0 end) as null_price_usd
	, sum(case when price_usd is null then 1 else 0 end) / nullif(count(*), 0) * 100.0 as null_price_usd_perc 
	, sum(case when cogs_usd is null then 1 else 0 end) as null_cogs_usd
	, sum(case when cogs_usd is null then 1 else 0 end) / nullif(count(*), 0) * 100.0 as null_cogs_usd_perc
from 
	raw.orders;


-- 03. Check intiger columns:
-- min/max:
select
	min(order_id) as min_order_id
	, max(order_id) as max_order_id
	, min(website_session_id) as min_website_session_id
	, max(website_session_id) as max_website_session_id
	, min(user_id) as min_user_id
	, max(user_id) as max_user_id
	, min(primary_product_id) as min_primary_product_id
	, max(primary_product_id) as max_primary_product_id
	, min(items_purchased) as min_items_purchased
	, max(items_purchased) as max_items_purchased
from 
	raw.orders;

-- no need to check negative values, null were already checked

-- order_id uniqueness:
select
	order_id
	, count(*) as num_of_occurences
from
	raw.orders
group by 
	order_id
having 
	count(*) > 1;

-- orphan values of foreign keys:
select 
	website_session_id
from
	raw.orders o
where not exists (
	select 1
	from raw.website_sessions ws
	where o.website_session_id = ws.website_session_id
);

select 
	primary_product_id
from
	raw.orders o
where not exists (
	select 1
	from raw.products p
	where o.primary_product_id = p.product_id
);

-- is user_id the same in orders and website_sessions:
select
	count(*) as user_id_mismatch
from
	raw.orders o
	inner join raw.website_sessions ws on
		o.website_session_id = ws.website_session_id
where
	o.user_id != ws.user_id;

-- do number of purchased items match:
select
    o.order_id
    , max(o.items_purchased) as items_purchased
    , count(oi.order_item_id) as actual_items
from 
	raw.orders o
	left join raw.order_items oi on
		o.order_id = oi.order_id
group by 
	o.order_id
having 
	count(oi.order_item_id) <> max(o.items_purchased);


-- 04. Check float products
-- min/max:
select
	min(price_usd) as min_price_usd
	, max(price_usd) as max_price_usd
	, min(cogs_usd) as min_cogs_usd
	, max(cogs_usd) as max_cogs_usd
from
	raw.orders;

-- are cogs higher than sale:
select
	*
from
	raw.orders
where
	cogs_usd > price_usd;


-- 05. Check date columns
-- min/max:
select
	min(created_at) as min_created_at
	, max(created_at) as max_created_at
from
	raw.orders;

-- check if order wasn't created before the websession:
select
	order_id
	, o.created_at as order_created_at
	, ws.created_at as websession_created_at
from
	raw.orders o
	left join raw.website_sessions ws on
		o.website_session_id = ws.website_session_id
where
	o.created_at < ws.created_at;