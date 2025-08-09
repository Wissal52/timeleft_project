{{ config(materialized='view') }}

select
    restaurant_id,
    COALESCE(safe_cast(avg_meal_price as float64),0) as avg_meal_price,
    city_id,
    country_id,
    zone_id
from {{ source('timeleft', 'restaurants') }}
where restaurant_id is not null