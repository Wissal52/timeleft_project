{{ config(materialized='view') }}

select
distinct
    event_firebase_id,
    user_firebase_id,
    event_id,
    
    -- Dates
    date(booked_at) as booking_date,
    date(event_at) as event_date,
    date(canceled_at) as canceled_date,

    -- Derived fields
    case 
        when booked_at is not null and event_at is not null 
        then date_diff(date(event_at), date(booked_at), day)
        else null 
    end as booking_lead_days,

from {{ source('timeleft', 'event_user') }}
where booked_at is not null and event_id is not null