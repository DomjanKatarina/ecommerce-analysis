/*
    01. analytics_model.dim_date
    Grain:  one row per calendar day
    Source: generated with generate_series; covers whole calendar years from the
            first session to the last session or refund, so refunds after the
            last session still have a date and Power BI time intelligence works.
*/

if object_id(N'analytics_model.dim_date', N'U') is null
begin
    create table analytics_model.dim_date (
        date_key            int         not null    -- yyyymmdd, e.g. 20130115
        , full_date         date        not null
        , [year]            smallint    not null
        , [quarter]         tinyint     not null
        , month_number      tinyint     not null
        , month_name        varchar(10) not null
        , year_month        char(7)     not null    -- '2013-01', sorts correctly as text
        , week_start_date   date        not null    -- Monday of the week
        , day_of_week       tinyint     not null    -- 1 = Monday ... 7 = Sunday
        , day_name          varchar(10) not null
        , is_weekend        bit         not null
        , constraint pk_dim_date primary key (date_key)
        , constraint uq_dim_date_full_date unique (full_date)
    );
end;
go

create or alter procedure analytics_model.usp_load_dim_date
as
begin
    set nocount on;

    declare @start_date date;
    declare @end_date date;

    select
        @start_date = datefromparts(year(min(created_at)), 1, 1)
    from
        staging.website_sessions;

    select
        @end_date = datefromparts(year(max(last_date)), 12, 31)
    from (
        select max(created_at) as last_date from staging.website_sessions
        union all
        select max(created_at) as last_date from staging.order_item_refunds
    ) as d;

    with
    dates as (
        select
            dateadd(day, gs.value, @start_date) as full_date
        from
            generate_series(0, datediff(day, @start_date, @end_date)) as gs
    )
    insert into analytics_model.dim_date (
        date_key
        , full_date
        , [year]
        , [quarter]
        , month_number
        , month_name
        , year_month
        , week_start_date
        , day_of_week
        , day_name
        , is_weekend
    )
    select
        convert(int, convert(char(8), full_date, 112)) as date_key
        , full_date
        , year(full_date) as [year]
        , datepart(quarter, full_date) as [quarter]
        , month(full_date) as month_number
        , datename(month, full_date) as month_name
        , convert(char(7), full_date, 126) as year_month
        -- 1900-01-01 was a Monday, so this ignores the server's DATEFIRST setting:
        , dateadd(day, -(datediff(day, '19000101', full_date) % 7), full_date) as week_start_date
        , (datediff(day, '19000101', full_date) % 7) + 1 as day_of_week
        , datename(weekday, full_date) as day_name
        , case when (datediff(day, '19000101', full_date) % 7) + 1 in (6, 7) then 1 else 0 end as is_weekend
    from
        dates;
end;
go
