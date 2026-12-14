/*
    05. analytics_model.dim_page
    Grain:  one row per distinct pageview_url
    Source: staging.website_pageviews
    Used twice by fact_sessions: landing page (active relationship in Power BI)
    and exit page (inactive, used with USERELATIONSHIP).
*/

if object_id(N'analytics_model.dim_page', N'U') is null
begin
    create table analytics_model.dim_page (
        page_key        int             identity(1, 1)  not null
        , pageview_url  varchar(100)    not null
        , page_type     varchar(20)     not null
        , funnel_step   tinyint         not null    -- 1 Landing ... 7 Order complete, 0 Other
        , page_group    varchar(100)    not null    -- url without slash and version suffix: home, lander, billing ...
        , page_version  tinyint         not null    -- trailing number of the url, 1 when there is none
        , is_test_page  bit             not null    -- 1 for /lander-* and /billing-2
        , constraint pk_dim_page primary key (page_key)
        , constraint uq_dim_page_pageview_url unique (pageview_url)
    );
end;
go

create or alter procedure analytics_model.usp_load_dim_page
as
begin
    set nocount on;

    insert into analytics_model.dim_page (
        pageview_url
        , page_type
        , funnel_step
        , page_group
        , page_version
        , is_test_page
    )
    select distinct
        pageview_url
        , case
            when pageview_url = '/home' or pageview_url like '/lander-%' then 'Landing'
            when pageview_url = '/products' then 'Products'
            when pageview_url like '/the-%' then 'Product page'
            when pageview_url = '/cart' then 'Cart'
            when pageview_url = '/shipping' then 'Shipping'
            when pageview_url like '/billing%' then 'Billing'
            when pageview_url = '/thank-you-for-your-order' then 'Order complete'
            else 'Other'
        end as page_type
        , case
            when pageview_url = '/home' or pageview_url like '/lander-%' then 1
            when pageview_url = '/products' then 2
            when pageview_url like '/the-%' then 3
            when pageview_url = '/cart' then 4
            when pageview_url = '/shipping' then 5
            when pageview_url like '/billing%' then 6
            when pageview_url = '/thank-you-for-your-order' then 7
            else 0
        end as funnel_step
        -- '/lander-2' -> 'lander', '/billing' -> 'billing'
        , case
            when right(pageview_url, 1) like '[0-9]' then substring(pageview_url, 2, len(pageview_url) - 3)
            else stuff(pageview_url, 1, 1, '')
        end as page_group
        -- '/lander-2' -> 2, '/billing' -> 1 (assumes single-digit versions, true for this data)
        , case
            when right(pageview_url, 1) like '[0-9]' then cast(right(pageview_url, 1) as tinyint)
            else 1
        end as page_version
        , case
            when pageview_url like '/lander-%' or pageview_url = '/billing-2' then 1
            else 0
        end as is_test_page
    from
        staging.website_pageviews
    where
        pageview_url is not null;
end;
go

