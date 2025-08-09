{{ config(materialized='table') }}

select
    f.restaurant_id,
    count(f.event_id) as num_reviews,
    round(avg(f.overall_rating), 2) as avg_overall_rating,
    sum(case when f.overall_rating <= 2.5 then 1 else 0 end) as num_bad_experiences,
    round(avg(case when f.overall_rating is not null and f.overall_rating <= 2.5 then 1 else 0 end) * 100, 2) as pct_bad_experiences
from {{ ref('int_restaurant_feedback') }} f
group by f.restaurant_id
