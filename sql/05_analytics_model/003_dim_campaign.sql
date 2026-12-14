/*
    03. analytics_model.dim_campaign
    Grain:  one row per utm_source + utm_campaign + http_referer combination
    Source: staging.website_sessions
    Note:   utm_content (the individual ad) is not part of the grain.
            The facts look up campaign_key with the same campaign_code expression:
            concat_ws('|', coalesce(utm_source, 'none'), coalesce(utm_campaign, 'none'), coalesce(http_referer, 'none'))
*/

if object_id(N'analytics_model.dim_campaign', N'U') is null
begin
    create table analytics_model.dim_campaign (
        campaign_key        int             identity(1, 1)  not null
        , campaign_code     varchar(200)    not null
        , utm_source        varchar(50)     not null
        , utm_campaign      varchar(50)     not null
        , http_referer      varchar(100)    not null
        , referrer_name     varchar(50)     not null    -- gsearch, bsearch, socialbook, none
        , campaign_name     varchar(100)    not null    -- 'gsearch nonbrand', 'organic gsearch', 'direct type-in'
        , channel_group     varchar(30)     not null
        , traffic_type      varchar(10)     not null    -- Paid, Organic, Direct
        , is_paid           bit             not null
        , constraint pk_dim_campaign primary key (campaign_key)
        , constraint uq_dim_campaign_campaign_code unique (campaign_code)
    );
end;
go

create or alter procedure analytics_model.usp_load_dim_campaign
as
begin
    set nocount on;

    with
    labelled as (
        select distinct
            c.utm_source
            , c.utm_campaign
            , c.http_referer
            , case
                when c.http_referer is null then 'none'
                else replace(replace(replace(c.http_referer, 'https://', ''), 'www.', ''), '.com', '')
            end as referrer_name
        from
            staging.website_sessions c
    )
    insert into analytics_model.dim_campaign (
        campaign_code
        , utm_source
        , utm_campaign
        , http_referer
        , referrer_name
        , campaign_name
        , channel_group
        , traffic_type
        , is_paid
    )
    select
        concat_ws('|'
            , coalesce(utm_source, 'none')
            , coalesce(utm_campaign, 'none')
            , coalesce(http_referer, 'none')
        ) as campaign_code
        , coalesce(utm_source, 'none') as utm_source
        , coalesce(utm_campaign, 'none') as utm_campaign
        , coalesce(http_referer, 'none') as http_referer
        , referrer_name
        , case
            when utm_source is not null then concat(utm_source, ' ', coalesce(utm_campaign, 'none'))
            when http_referer is not null then concat('organic ', referrer_name)
            else 'direct type-in'
        end as campaign_name
        , case
            when utm_campaign = 'nonbrand' then 'Paid Nonbrand'
            when utm_campaign = 'brand' then 'Paid Brand'
            when utm_source = 'socialbook' then 'Paid Social'
            when utm_source is null and http_referer is not null then 'Organic Search'
            when utm_source is null and http_referer is null then 'Direct Type-in'
            else 'Other'
        end as channel_group
        , case
            when utm_source is not null then 'Paid'
            when http_referer is not null then 'Organic'
            else 'Direct'
        end as traffic_type
        , case when utm_source is not null then 1 else 0 end as is_paid
    from
        labelled;
end;
go
