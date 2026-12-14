select TOP (100) * from raw.website_sessions;

-- 01. Row counts
select count(*) from raw.website_sessions;

-- 02. NULL and placeholder checks
select
	sum(case when website_session_id is null then 1 else 0 end) as null_website_session_id
	, sum(case when created_at is null then 1 else 0 end) as null_created_at
	, sum(case when user_id is null then 1 else 0 end) as null_user_id
	, sum(case when is_repeat_session is null then 1 else 0 end) as null_is_repeat_session
	, sum(case when utm_source is null then 1 else 0 end) as null_utm_source
	, sum(case when utm_campaign is null then 1 else 0 end) as null_utm_campaign
	, sum(case when utm_content is null then 1 else 0 end) as null_utm_content
	, sum(case when device_type is null then 1 else 0 end) as null_device_type
	, sum(case when http_referer is null then 1 else 0 end) as null_http_referer
	, sum(case when lower(trim(utm_source)) in ('', 'null', 'n/a') then 1 else 0 end) as placeholder_null_utm_source
	, sum(case when lower(trim(utm_source)) in ('', 'null', 'n/a') then 1.0 else 0.0 end) / nullif(count(*), 0) * 100 as placeholder_null_utm_source_perc
	, sum(case when lower(trim(utm_campaign)) in ('', 'null', 'n/a') then 1 else 0 end) as placeholder_null_utm_campaign
	, sum(case when lower(trim(utm_campaign)) in ('', 'null', 'n/a') then 1.0 else 0.0 end) / nullif(count(*), 0) * 100 as placeholder_null_utm_campaign_perc
	, sum(case when lower(trim(utm_content)) in ('', 'null', 'n/a') then 1 else 0 end) as placeholder_null_utm_content
	, sum(case when lower(trim(utm_content)) in ('', 'null', 'n/a') then 1.0 else 0.0 end) / nullif(count(*), 0) * 100 as placeholder_null_utm_content_perc
	, sum(case when lower(trim(device_type)) in ('', 'null', 'n/a') then 1 else 0 end) as placeholder_null_device_type
	, sum(case when lower(trim(device_type)) in ('', 'null', 'n/a') then 1.0 else 0.0 end) / nullif(count(*), 0) * 100 as placeholder_null_device_type_perc
	, sum(case when lower(trim(http_referer)) in ('', 'null', 'n/a') then 1 else 0 end) as placeholder_null_http_referer
	, sum(case when lower(trim(http_referer)) in ('', 'null', 'n/a') then 1.0 else 0.0 end) / nullif(count(*), 0) * 100 as placeholder_null_http_referer_perc
from 
	raw.website_sessions;

-- check null utm_source
select
	*
from 
	raw.website_sessions
where
	lower(trim(utm_source)) in ('', 'null', 'n/a')
	and lower(trim(utm_campaign)) not in ('', 'null', 'n/a')
	and lower(trim(utm_content)) not in ('', 'null', 'n/a');

-- check null utm_http_referer
select
	*
from 
	raw.website_sessions
where
	lower(trim(http_referer)) in ('', 'null', 'n/a')
	and lower(trim(utm_source)) not in ('', 'null', 'n/a')
	and lower(trim(utm_campaign)) not in ('', 'null', 'n/a')
	and lower(trim(utm_content)) not in ('', 'null', 'n/a');
	

-- 03. Checks for expected identifier columns
-- duplicates:
select
	website_session_id
	, count(*) as cnt
from
	raw.website_sessions
group by
	website_session_id
having
	count(*) > 1;

-- min/max:
select
	min(website_session_id) as min_id
	, max(website_session_id) as max_id
from
	raw.website_sessions;
	

-- 04. Check for flag column
-- should only have 0 or 1
select distinct is_repeat_session from raw.website_sessions;

-- 05. Min/max dates
select
	min(created_at) as min_date
	, max(created_at) as max_date
from
	raw.website_sessions;

-- 06. Checks for numeric columns
-- min/max:
select
	min(user_id) as min_user_id
	, max(user_id) as max_user_id
	, min(website_session_id) as min_website_session_id
	, max(website_session_id) as max_website_session_id
from
	raw.website_sessions;

-- invalid values:
select
	sum(case when user_id <= 0 then 1 else 0 end) as invalid_user_id
	, sum(case when website_session_id <= 0 then 1 else 0 end) as invalid_website_session_id
	, sum(case when is_repeat_session not in (0, 1) then 1 else 0 end) as invliad_is_repeat_session
from 
	raw.website_sessions;

-- 07. Checks for text columns
-- maximum lenght:
select
	max(len(utm_source)) as max_utm_source
	, max(len(utm_campaign)) as max_utm_campaign
	, max(len(utm_content)) as max_utm_content
	, max(len(device_type)) as max_device_type
	, max(len(http_referer)) as max_http_referer
from
	raw.website_sessions;

-- distinct values for text columns:
-- it is not assumed that equal standarized strings represent the same cetegory 
-- if any be returned it will be further investigated
with
standarized_strings as (
	select
		utm_source
		, utm_campaign
		, utm_content
		, device_type
		, http_referer
		, lower(regexp_replace(utm_source, '[^a-zA-Z0-9]', '')) as utm_source_standarized
		, lower(regexp_replace(utm_campaign, '[^a-zA-Z0-9]', '')) as utm_campaign_standarized
		, lower(regexp_replace(utm_content, '[^a-zA-Z0-9]', '')) as utm_content_standarized
		, lower(regexp_replace(device_type, '[^a-zA-Z0-9]', '')) as device_type_standarized
		, lower(regexp_replace(http_referer, '[^a-zA-Z0-9]', '')) as http_referer_standarized
	from
		raw.website_sessions
)
, check_utm_source_standarized as (
	select
		utm_source_standarized
		, count(distinct utm_source) as num_distinct_values
	from
		standarized_strings
	group by
		utm_source_standarized
)
--select * from check_utm_source_standarized;
, check_utm_campaign_standarized as (
	select
		utm_campaign_standarized
		, count(distinct utm_campaign) as num_distinct_values
	from
		standarized_strings
	group by
		utm_campaign_standarized
)
--select * from check_utm_campaign_standarized;
, check_utm_content_standarized as (
	select
		utm_content_standarized
		, count(distinct utm_content) as num_distinct_values
	from
		standarized_strings
	group by
		utm_content_standarized
)
--select * from check_utm_content_standarized;
, check_device_type_standarized as (
	select
		device_type_standarized
		, count(distinct device_type) as num_distinct_values
	from
		standarized_strings
	group by
		device_type_standarized
)
--select * from check_device_type_standarized;
, check_http_referer_standarized as (
	select
		http_referer_standarized
		, count(distinct http_referer) as num_distinct_values
	from
		standarized_strings
	group by
		http_referer_standarized
)
select * from check_http_referer_standarized;

-- device types:
select
	device_type
	, count(*) as num_of_sessions
from
	raw.website_sessions
group by 
	device_type;

-- 08. Referal integrity checks between related tables
select
	count(*) as orphan_pageviews
from
	raw.website_pageviews wp
where not exists (
	select 1 from raw.website_sessions ws where ws.website_session_id = wp.website_session_id
);

-- website view should not be created before the session
select
    wp.website_pageview_id,
    wp.website_session_id,
    ws.created_at as session_created_at,
    wp.created_at as pageview_created_at
from 
	raw.website_pageviews wp
	join raw.website_sessions ws on
		wp.website_session_id = ws.website_session_id
where 
	wp.created_at < ws.created_at;

-- 09. Multiple session of same user id
with 
multiple_sessions as (
	select
		user_id
		, count(distinct website_session_id) as num_of_session
	from
		raw.website_sessions
	group by
		user_id
)
-- select * from multiple_sessions;
select 
	user_id
	, num_of_session 
from 
	multiple_sessions 
where 
	num_of_session = (select max(num_of_session) from multiple_sessions);

-- 10. Validity of is_repeat_session
with
ordered_sessions as (
	select
		user_id
		, website_session_id
		, created_at
		, is_repeat_session
		, row_number() over (partition by user_id order by created_at, website_session_id) as session_number
	from
		raw.website_sessions
	where
		user_id is not null
		and website_session_id is not null
		and created_at is not null
)
select * from ordered_sessions where session_number > 1 and is_repeat_session = 0;