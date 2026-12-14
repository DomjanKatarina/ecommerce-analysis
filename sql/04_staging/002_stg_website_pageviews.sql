create or alter view staging.website_pageviews as

select
    website_pageview_id
    , created_at
    , website_session_id
    , nullif(nullif(nullif(lower(trim(pageview_url)), ''), 'null'), 'n/a') as pageview_url
from
    raw.website_pageviews;