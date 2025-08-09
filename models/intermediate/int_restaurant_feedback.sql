{{ config(materialized='view') }}

select
    event_id,
    restaurant_id,
    restaurant_rating,
    food_rating,
    service_rating,
    recommend_rating,
    last_drink_rating,
    user_id,
    feedback_date,
    -- Average for overall experience (ignore NULLs)
    round((
        coalesce(restaurant_rating, 0) +
        coalesce(food_rating, 0) +
        coalesce(service_rating, 0)
    ) / nullif(
        (case when restaurant_rating is not null then 1 else 0 end +
         case when food_rating is not null then 1 else 0 end +
         case when service_rating is not null then 1 else 0 end), 0), 2
    ) as overall_rating
from {{ ref('stg_restaurant_reviews') }}
where restaurant_id is not null