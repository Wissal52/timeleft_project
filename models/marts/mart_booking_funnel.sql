{{ config(materialized='table') }}

select
    booking_window,
    count(*) as total_bookings,
    sum(is_canceled) as canceled_bookings,
    round(sum(is_canceled) / count(*), 4) as cancellation_rate_pct
from {{ ref('int_booking_lead_times') }}
group by booking_window
order by 
    case booking_window
        when '0-1 days' then 1
        when '2-3 days' then 2
        when '4-5 days' then 3
        when '6-7 days' then 4
        when '8-9 days' then 5
        when '10-14 days'then 6
        when '15-30 days' then 7
        else 8
    end