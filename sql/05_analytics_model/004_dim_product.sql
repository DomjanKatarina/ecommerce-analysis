/*
    04. analytics_model.dim_product
    Grain:  one row per product
    Source: staging.products
*/

if object_id(N'analytics_model.dim_product', N'U') is null
begin
    create table analytics_model.dim_product (
        product_key         int             identity(1, 1)  not null
        , product_id        int             not null
        , product_name      varchar(100)    not null
        , launch_date       date            not null
        , launch_date_key   int             not null
        , constraint pk_dim_product primary key (product_key)
        , constraint uq_dim_product_product_id unique (product_id)
        , constraint fk_dim_product_launch_date foreign key (launch_date_key) references analytics_model.dim_date (date_key)
    );
end;
go

create or alter procedure analytics_model.usp_load_dim_product
as
begin
    set nocount on;

    insert into analytics_model.dim_product (
        product_id
        , product_name
        , launch_date
        , launch_date_key
    )
    select
        product_id
        , product_name
        , cast(created_at as date) as launch_date
        , convert(int, convert(char(8), created_at, 112)) as launch_date_key
    from
        staging.products;
end;
go
