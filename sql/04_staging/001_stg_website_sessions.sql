create or alter view staging.website_sessions as

select
    website_session_id
    , created_at
    , user_id
    , is_repeat_session
    , nullif(nullif(nullif(lower(trim(utm_source)), ''), 'null'), 'n/a') as utm_source
    , nullif(nullif(nullif(lower(trim(utm_campaign)), ''), 'null'), 'n/a') as utm_campaign
    , nullif(nullif(nullif(lower(trim(utm_content)), ''), 'null'), 'n/a') as utm_content
    , nullif(nullif(nullif(lower(trim(device_type)), ''), 'null'), 'n/a') as device_type
    , nullif(nullif(nullif(lower(trim(http_referer)), ''), 'null'), 'n/a') as http_referer
from
    raw.website_sessions;