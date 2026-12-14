/*
    07. analytics_model.fact_order_items
    Grain:  one row per order item
    Source: staging.order_items
            + staging.orders (order time, session, primary product)
            + staging.website_sessions (campaign and device of the order)
            + staging.order_item_refunds (aggregated per item)
            + analytics_model dimensions for the keys
    Serves report pages 1 (Sales), 2 (Products) and 4 (Marketing campaigns).
    Money is cast to decimal(10,2) here, so the result is exact whatever type raw uses.
*/

if object_id(N'analytics_model.fact_order_items', N'U') is null
begin
    create table analytics_model.fact_order_items (
        order_item_id           int             not null
        , order_id              int             not null
        , website_session_id    int             not null
        , date_key              int             not null    -- order date
        , order_hour            tinyint         not null
        , product_key           int             not null
        , primary_product_key   int             not null
        , campaign_key          int             not null
        , device_key            int             not null
        , is_primary_item       bit             not null
        , price_usd             decimal(10, 2)  not null
        , cogs_usd              decimal(10, 2)  not null
        , gross_profit_usd      decimal(10, 2)  not null
        , refund_count          int             not null
        , refund_amount_usd     decimal(10, 2)  not null
        , is_refunded           bit             not null
        , refund_date_key       int             null        -- first refund date, null if not refunded
        , net_profit_usd        decimal(10, 2)  not null
        , constraint pk_fact_order_items primary key (order_item_id)
        , constraint fk_fact_order_items_session foreign key (website_session_id) references analytics_model.fact_sessions (website_session_id)
        , constraint fk_fact_order_items_date foreign key (date_key) references analytics_model.dim_date (date_key)
        , constraint fk_fact_order_items_refund_date foreign key (refund_date_key) references analytics_model.dim_date (date_key)
        , constraint fk_fact_order_items_product foreign key (product_key) references analytics_model.dim_product (product_key)
        , constraint fk_fact_order_items_primary_product foreign key (primary_product_key) references analytics_model.dim_product (product_key)
        , constraint fk_fact_order_items_campaign foreign key (campaign_key) references analytics_model.dim_campaign (campaign_key)
        , constraint fk_fact_order_items_device foreign key (device_key) references analytics_model.dim_device (device_key)
    );
end;
go

create or alter procedure analytics_model.usp_load_fact_order_items
as
begin
    set nocount on;

    with
    refunds as (
        select
            order_item_id
            , count(*) as refund_count
            , sum(cast(refund_amount_usd as decimal(10, 2))) as refund_amount_usd
            , min(created_at) as first_refund_at
        from
            staging.order_item_refunds
        group by
            order_item_id
    )
    , items as (
        select
            oi.order_item_id
            , oi.order_id
            , oi.product_id
            , oi.is_primary_item
            , cast(oi.price_usd as decimal(10, 2)) as price_usd
            , cast(oi.cogs_usd as decimal(10, 2)) as cogs_usd
        from
            staging.order_items oi
    )
    insert into analytics_model.fact_order_items (
        order_item_id
        , order_id
        , website_session_id
        , date_key
        , order_hour
        , product_key
        , primary_product_key
        , campaign_key
        , device_key
        , is_primary_item
        , price_usd
        , cogs_usd
        , gross_profit_usd
        , refund_count
        , refund_amount_usd
        , is_refunded
        , refund_date_key
        , net_profit_usd
    )
    select
        i.order_item_id
        , i.order_id
        , o.website_session_id
        , convert(int, convert(char(8), o.created_at, 112)) as date_key
        , datepart(hour, o.created_at) as order_hour
        , dp.product_key
        , dpp.product_key as primary_product_key
        , dc.campaign_key
        , dd.device_key
        , i.is_primary_item
        , i.price_usd
        , i.cogs_usd
        , i.price_usd - i.cogs_usd as gross_profit_usd
        , coalesce(r.refund_count, 0) as refund_count
        , coalesce(r.refund_amount_usd, 0) as refund_amount_usd
        , case when r.order_item_id is not null then 1 else 0 end as is_refunded
        , convert(int, convert(char(8), r.first_refund_at, 112)) as refund_date_key  -- stays null when no refund
        , i.price_usd - i.cogs_usd - coalesce(r.refund_amount_usd, 0) as net_profit_usd
    from
        items i
        inner join staging.orders o on
            o.order_id = i.order_id
        inner join staging.website_sessions ws on
            ws.website_session_id = o.website_session_id
        inner join analytics_model.dim_product dp on
            dp.product_id = i.product_id
        inner join analytics_model.dim_product dpp on
            dpp.product_id = o.primary_product_id
        inner join analytics_model.dim_campaign dc on
            dc.campaign_code = concat_ws('|'
                , coalesce(ws.utm_source, 'none')
                , coalesce(ws.utm_campaign, 'none')
                , coalesce(ws.http_referer, 'none')
            )
        inner join analytics_model.dim_device dd on
            dd.device_type = ws.device_type
        left join refunds r on
            r.order_item_id = i.order_item_id;
end;
go
