/*
    06. analytics_model.fact_sessions
    Grain:  one row per website session
    Source: staging.website_sessions
            + staging.website_pageviews (pageview count, landing/exit page, funnel flags)
            + staging.orders (conversion)
            + analytics_model dimensions for the keys
    Serves report pages 3 (Customer behaviour) and 4 (Marketing campaigns).
*/

if object_id(N'analytics_model.fact_sessions', N'U') is null
begin
    create table analytics_model.fact_sessions (
        website_session_id      int     not null
        , date_key              int     not null
        , session_hour          tinyint not null
        , campaign_key          int     not null
        , device_key            int     not null
        , landing_page_key      int     null
        , exit_page_key         int     null
        , user_id               int     not null
        , is_repeat_session     bit     not null
        , user_session_number   int     not null    -- 1 = user's first session
        , pageview_count        int     not null
        , is_bounce             bit     not null
        , reached_products      bit     not null
        , reached_product_page  bit     not null
        , reached_cart          bit     not null
        , reached_shipping      bit     not null
        , reached_billing       bit     not null
        , reached_order         bit     not null
        , order_id              int     null        -- null when the session did not convert
        , is_converted          bit     not null
        , is_first_order        bit     not null    -- the user's first converting session
        , constraint pk_fact_sessions primary key (website_session_id)
        , constraint fk_fact_sessions_date foreign key (date_key) references analytics_model.dim_date (date_key)
        , constraint fk_fact_sessions_campaign foreign key (campaign_key) references analytics_model.dim_campaign (campaign_key)
        , constraint fk_fact_sessions_device foreign key (device_key) references analytics_model.dim_device (device_key)
        , constraint fk_fact_sessions_landing_page foreign key (landing_page_key) references analytics_model.dim_page (page_key)
        , constraint fk_fact_sessions_exit_page foreign key (exit_page_key) references analytics_model.dim_page (page_key)
    );
end;
go

create or alter procedure analytics_model.usp_load_fact_sessions
as
begin
    set nocount on;

    with
    pageviews_numbered as (
        select
            pv.website_session_id
            , pv.pageview_url
            , row_number() over (
                partition by pv.website_session_id
                order by pv.created_at, pv.website_pageview_id
            ) as seq_first
            , row_number() over (
                partition by pv.website_session_id
                order by pv.created_at desc, pv.website_pageview_id desc
            ) as seq_last
        from
            staging.website_pageviews pv
    )
    , session_pages as (
        select
            pn.website_session_id
            , count(*) as pageview_count
            , max(case when pn.seq_first = 1 then dp.page_key end) as landing_page_key
            , max(case when pn.seq_last = 1 then dp.page_key end) as exit_page_key
            , max(case when dp.funnel_step = 2 then 1 else 0 end) as reached_products
            , max(case when dp.funnel_step = 3 then 1 else 0 end) as reached_product_page
            , max(case when dp.funnel_step = 4 then 1 else 0 end) as reached_cart
            , max(case when dp.funnel_step = 5 then 1 else 0 end) as reached_shipping
            , max(case when dp.funnel_step = 6 then 1 else 0 end) as reached_billing
            , max(case when dp.funnel_step = 7 then 1 else 0 end) as reached_order
        from
            pageviews_numbered pn
            inner join analytics_model.dim_page dp on
                dp.pageview_url = pn.pageview_url
        group by
            pn.website_session_id
    )
    , sessions_numbered as (
        select
            ws.*
            , row_number() over (
                partition by ws.user_id
                order by ws.created_at, ws.website_session_id
            ) as user_session_number
        from
            staging.website_sessions ws
    )
    , orders_numbered as (
        select
            o.order_id
            , o.website_session_id
            , row_number() over (
                partition by o.user_id
                order by o.created_at, o.order_id
            ) as user_order_number
        from
            staging.orders o
    )
    insert into analytics_model.fact_sessions (
        website_session_id
        , date_key
        , session_hour
        , campaign_key
        , device_key
        , landing_page_key
        , exit_page_key
        , user_id
        , is_repeat_session
        , user_session_number
        , pageview_count
        , is_bounce
        , reached_products
        , reached_product_page
        , reached_cart
        , reached_shipping
        , reached_billing
        , reached_order
        , order_id
        , is_converted
        , is_first_order
    )
    select
        s.website_session_id
        , convert(int, convert(char(8), s.created_at, 112)) as date_key
        , datepart(hour, s.created_at) as session_hour
        , dc.campaign_key
        , dd.device_key
        , sp.landing_page_key
        , sp.exit_page_key
        , s.user_id
        , s.is_repeat_session
        , s.user_session_number
        , coalesce(sp.pageview_count, 0) as pageview_count
        , case when sp.pageview_count = 1 then 1 else 0 end as is_bounce
        , coalesce(sp.reached_products, 0) as reached_products
        , coalesce(sp.reached_product_page, 0) as reached_product_page
        , coalesce(sp.reached_cart, 0) as reached_cart
        , coalesce(sp.reached_shipping, 0) as reached_shipping
        , coalesce(sp.reached_billing, 0) as reached_billing
        , coalesce(sp.reached_order, 0) as reached_order
        , o.order_id
        , case when o.order_id is not null then 1 else 0 end as is_converted
        , case when o.user_order_number = 1 then 1 else 0 end as is_first_order
    from
        sessions_numbered s
        inner join analytics_model.dim_campaign dc on
            dc.campaign_code = concat_ws('|'
                , coalesce(s.utm_source, 'none')
                , coalesce(s.utm_campaign, 'none')
                , coalesce(s.http_referer, 'none')
            )
        inner join analytics_model.dim_device dd on
            dd.device_type = s.device_type
        left join session_pages sp on
            sp.website_session_id = s.website_session_id
        left join orders_numbered o on
            o.website_session_id = s.website_session_id;
end;
go
