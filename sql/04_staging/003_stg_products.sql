create or alter view staging.products as

select
    product_id
    , created_at
    , product_name
from
    raw.products;