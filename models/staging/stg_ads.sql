{{ config(materialized='view') }}

select
    date(day) as ad_date,
    country_id,
    channel_id,
    safe_cast(spend as float64) as spend,
    safe_cast(impressions as int64) as impressions,
    safe_cast(clicks as int64) as clicks,
    COALESCE(safe_cast(conversions as int64),0) as conversions,
    COALESCE(safe_cast(conversions_value as float64),0) as conversions_value
from {{ source('timeleft', 'ads') }}
WHERE channel_id is not null