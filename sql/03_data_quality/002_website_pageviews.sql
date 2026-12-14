select TOP (100) * from raw.website_pageviews;

-- 01. Row counts
select count(*) from raw.website_pageviews;

-- 02. NULL and placeholder checks
select
	sum(case when website_pageview_id is null then 1 else 0 end) as null_website_pageview_id
	, sum(case when website_pageview_id is null then 1 else 0 end) / nullif(count(*), 0) * 100.0 as null_website_pageview_id_perc
	, sum(case when created_at is null then 1 else 0 end) as null_created_at
	, sum(case when created_at is null then 1 else 0 end) / nullif(count(*), 0) * 100.0 as null_created_at_perc
	, sum(case when website_session_id is null then 1 else 0 end) as null_website_session_id
	, sum(case when website_session_id is null then 1 else 0 end) / nullif(count(*), 0) * 100.0 as null_website_session_id_perc
	, sum(case when pageview_url is null then 1 else 0 end) as null_pageview_url
	, sum(case when pageview_url is null then 1 else 0 end) / nullif(count(*), 0) * 100.0 as null_pageview_url_perc
	, sum(case when lower(trim(pageview_url)) in ('', 'null', 'n/a') then 1 else 0 end) as placeholder_null_pageview_url
	, sum(case when lower(trim(pageview_url)) in ('', 'null', 'n/a') then 1.0 else 0.0 end) / nullif(count(*), 0) * 100.0 as placeholder_null_pageview_url_perc
from 
	raw.website_pageviews;

-- 03. Checks for expected identifier columns
-- duplicates:
select
	website_pageview_id
	, count(*) as cnt
from
	raw.website_pageviews
group by
	website_pageview_id
having
	count(*) > 1;

-- min/max:
select
	min(website_pageview_id) as min_id
	, max(website_pageview_id) as max_id
from
	raw.website_pageviews;

-- 04. Min/max dates
select
	min(created_at) as min_date
	, max(created_at) as max_date
from
	raw.website_pageviews;

-- 05. Checks for numeric columns
-- min/max:
select
	min(website_pageview_id) as min_website_pageview_id
	, max(website_pageview_id) as max_website_pageview_id
	, min(website_session_id) as min_website_session_id
	, max(website_session_id) as max_website_session_id
from
	raw.website_pageviews;

-- invalid values:
select
	sum(case when website_session_id <= 0 then 1 else 0 end) as invalid_website_session_id
	, sum(case when website_pageview_id <= 0 then 1 else 0 end) as invliad_website_pageview_id
from 
	raw.website_pageviews;

-- 06. Checks for text columns
-- maximum lenght:
select
	max(len(pageview_url)) as max_utm_source
from
	raw.website_pageviews;

-- frequency distribution of pageview_url
select
	pageview_url
	, count(*) as pageview_count
from
	raw.website_pageviews
group by
	pageview_url
order by
	pageview_count desc;

-- distinct values for text columns:
-- it is not assumed that equal standarized strings represent the same cetegory 
-- if any be returned it will be further investigated
with
standarized_strings as (
	select
		pageview_url
		, lower(regexp_replace(pageview_url, '[^a-zA-Z0-9]', '')) as pageview_url_standarized
	from
		raw.website_pageviews
)
, check_pageview_url_standarized as (
	select
		pageview_url_standarized
		, count(distinct pageview_url) as num_distinct_values
	from
		standarized_strings
	group by
		pageview_url_standarized
)
select * from check_pageview_url_standarized;

-- 07. temporal check
select
    wp.website_pageview_id,
    wp.website_session_id,
    wp.created_at as pageview_created_at,
    ws.created_at as session_created_at
from 
	raw.website_pageviews wp
	join raw.website_sessions ws on
		wp.website_session_id = ws.website_session_id
where 
	wp.created_at < ws.created_at;