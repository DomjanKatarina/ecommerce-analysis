/*
    00. Create the analytics_model schema
    Run order: 00 -> 07 create tables and load procedures,
               08 creates the master procedure,
               then: exec analytics_model.usp_load_analytics_model;
    Requires the staging.* views and SQL Server 2022+ (generate_series).
*/

if schema_id(N'analytics_model') is null
    exec (N'create schema analytics_model');
go

/*
-- Reset: drop every analytics_model table (facts first because of foreign keys).
-- Only needed when the table design changes.
drop table if exists analytics_model.fact_order_items;
drop table if exists analytics_model.fact_sessions;
drop table if exists analytics_model.dim_page;
drop table if exists analytics_model.dim_product;
drop table if exists analytics_model.dim_campaign;
drop table if exists analytics_model.dim_device;
drop table if exists analytics_model.dim_date;
*/
