/*
    02. analytics_model.dim_device
    Grain:  one row per device type
    Source: staging.website_sessions
*/

if object_id(N'analytics_model.dim_device', N'U') is null
begin
    create table analytics_model.dim_device (
        device_key      int         identity(1, 1)  not null
        , device_type   varchar(20) not null            -- desktop, mobile
        , constraint pk_dim_device primary key (device_key)
        , constraint uq_dim_device_device_type unique (device_type)
    );
end;
go

create or alter procedure analytics_model.usp_load_dim_device
as
begin
    set nocount on;

    insert into analytics_model.dim_device (
        device_type
    )
    select distinct
        device_type
    from
        staging.website_sessions
    where
        device_type is not null;
end;
go
