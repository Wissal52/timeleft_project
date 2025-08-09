{{ config(materialized='table') }}

select
    country_id,
    channel_id,
    ROUND(sum(spend),4) as total_spend,
    sum(conversions) as total_conversions,
    round(sum(spend) / nullif(sum(conversions), 0), 4) as cost_per_conversion,
    round(avg(ctr_percent), 4) as avg_ctr,
    round(avg(conversion_rate_percent), 4) as avg_conversion_rate
from {{ ref('int_ads_performance') }}
group by country_id, channel_id
order by country_id, cost_per_conversion
