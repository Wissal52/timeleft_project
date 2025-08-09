{{ config(materialized='view') }}

select
    event_id,
    user_firebase_id,
    booking_date,
    event_date,
    canceled_date,
    booking_lead_days,
    case 
        when booking_lead_days <= 1 then '0-1 days'
        when booking_lead_days <= 3 then '2-3 days'
        when booking_lead_days <= 5 then '4-5 days'
        when booking_lead_days <= 7 then '6-7 days'
        when booking_lead_days <= 9 then '8-9 days'
        when booking_lead_days <= 14 then '10-14 days'
        when booking_lead_days <= 30 then '15-30 days'
        else '30+ days'
    end as booking_window,
    case when canceled_date is not null then 1 else 0 end as is_canceled
from {{ ref('stg_event_users') }}