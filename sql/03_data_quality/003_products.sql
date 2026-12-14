select TOP (100) * from raw.products;

-- 01. Row counts
select count(*) from raw.products;

-- 03. Orphan products
select
	distinct product_id
from
	raw.order_items oi
where not exists (
	select 1
	from raw.products p
	where p.product_id = oi.product_id
);