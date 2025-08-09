{{ config(materialized='table') }}

SELECT * 

FROM (
SELECT
DISTINCT
  ur.event_id,
  ur.reviewer_id,         -- The user who gave the feedback
  ur.user_id AS reviewed_user_id,  -- The user who received the feedback
  ur.feedback AS feedback_type,    -- Good, Bad, Not there, etc.
  eu.user_firebase_id,    -- To link reviewer or reviewed to firebase if needed
  e.city_id as reviewed_user_city_id,
  e.country_id as reviewed_user_country_id,
  e.region_id as reviewed_user_region_id,
  e.zone_id as reviewed_user_zone_id,
  -- Useful calculated fields
  CASE WHEN ur.feedback = 'Good' THEN 1 ELSE 0 END AS is_good_connection,
  CASE WHEN ur.feedback = 'Not Good' THEN 1 ELSE 0 END AS is_bad_connection,
   CASE WHEN ur.feedback = 'Not there' THEN 1 ELSE 0 END AS is_no_show,
  ROW_NUMBER() OVER (
      PARTITION BY e.event_id, ur.reviewer_id, ur.user_id, ur.feedback
      ORDER BY e.event_date DESC
    ) as rn
FROM {{ ref('stg_user_reviews') }} ur
LEFT JOIN {{ ref('stg_event_users') }} eu
  ON ur.user_id = eu.user_firebase_id
LEFT JOIN {{ ref('stg_events') }} e
  ON eu.event_id = e.event_id
WHERE e.city_id IS NOT NULL
)

WHERE  rn = 1