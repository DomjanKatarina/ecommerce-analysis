/*
    08. analytics_model.usp_load_mart
    Empties and refills every mart table from staging in one transaction.
    Delete (not truncate): SQL Server will not truncate a table that a foreign key references.
    Order: facts are emptied first and loaded last, dimensions the other way round.

    Run:     exec analytics_model.usp_load_mart;
*/

create or alter procedure analytics_model.usp_load_mart
as
begin
    set nocount on;
    set xact_abort on;     -- any error rolls the whole load back

    begin transaction;

        -- 1. Empty facts, then dimensions
        delete from analytics_model.fact_order_items;
        delete from analytics_model.fact_sessions;
        delete from analytics_model.dim_page;
        delete from analytics_model.dim_product;
        delete from analytics_model.dim_campaign;
        delete from analytics_model.dim_device;
        delete from analytics_model.dim_date;

        -- 2. Restart identity keys at 1.
        --    Only reseed tables that have held rows before: on a brand-new table,
        --    reseed 0 would make the first key 0 instead of 1.
        if (select last_value from sys.identity_columns where object_id = object_id(N'analytics_model.dim_device')) is not null
            dbcc checkident (N'analytics_model.dim_device', reseed, 0) with no_infomsgs;
        if (select last_value from sys.identity_columns where object_id = object_id(N'analytics_model.dim_campaign')) is not null
            dbcc checkident (N'analytics_model.dim_campaign', reseed, 0) with no_infomsgs;
        if (select last_value from sys.identity_columns where object_id = object_id(N'analytics_model.dim_product')) is not null
            dbcc checkident (N'analytics_model.dim_product', reseed, 0) with no_infomsgs;
        if (select last_value from sys.identity_columns where object_id = object_id(N'analytics_model.dim_page')) is not null
            dbcc checkident (N'analytics_model.dim_page', reseed, 0) with no_infomsgs;

        -- 3. Load dimensions (dim_date first: dim_product references it)
        exec analytics_model.usp_load_dim_date;
        exec analytics_model.usp_load_dim_device;
        exec analytics_model.usp_load_dim_campaign;
        exec analytics_model.usp_load_dim_product;
        exec analytics_model.usp_load_dim_page;

        -- 4. Load facts (fact_sessions first: fact_order_items references it)
        exec analytics_model.usp_load_fact_sessions;
        exec analytics_model.usp_load_fact_order_items;

    commit transaction;
end;
go

-- run in seperate query: exec analytics_model.usp_load_mart;

/*
-- Row count check after a load:
select 'dim_date' as table_name, count(*) as row_count from analytics_model.dim_date
union all select 'dim_device', count(*) from analytics_model.dim_device
union all select 'dim_campaign', count(*) from analytics_model.dim_campaign
union all select 'dim_product', count(*) from analytics_model.dim_product
union all select 'dim_page', count(*) from analytics_model.dim_page
union all select 'fact_sessions', count(*) from analytics_model.fact_sessions
union all select 'fact_order_items', count(*) from analytics_model.fact_order_items;
-- Expected: fact_sessions = rows in raw.website_sessions, fact_order_items = rows in raw.order_items.
*/

exec analytics_model.usp_load_mart

