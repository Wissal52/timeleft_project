{{ config(materialized='view') }}

select
    date(day) as ad_date,
    country_id,
    channel_id,
    spend,
    impressions,
    clicks,
    conversions,
    conversions_value,
    
    -- Calculated metrics
    safe_divide(spend, conversions) as cost_per_conversion,
    safe_divide(clicks, impressions) as ctr_percent,
    safe_divide(conversions, clicks) as conversion_rate_percent,
    safe_divide(conversions_value, spend) as roas

from {{ source('timeleft', 'ads') }}
where safe_cast(spend as float64) > 0 
  and safe_cast(impressions as int64) > 0