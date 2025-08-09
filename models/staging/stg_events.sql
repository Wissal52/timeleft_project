{{ config(materialized='view') }}

select
    event_id,
    firebase_id,
    zone_id,
    city_id,
    country_id,
    region_id,
    has_free_drink,
    DATE(event_at) as event_date,
    DATE(local_event_at) as local_event_date,
    offer_type,
from {{ source('timeleft', 'events') }}
where event_id is not null