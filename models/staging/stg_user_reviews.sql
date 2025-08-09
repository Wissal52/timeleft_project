{{ config(materialized='view') }}

WITH parsed AS (
  SELECT
    event_id,
    CASE
      WHEN JSON_EXTRACT_SCALAR(data, '$.data.user') LIKE 'user/%'
        THEN SUBSTR(JSON_EXTRACT_SCALAR(data, '$.data.user'), LENGTH('user/') + 1)
      ELSE JSON_EXTRACT_SCALAR(data, '$.data.user')
    END AS reviewer_id,
    JSON_QUERY_ARRAY(JSON_EXTRACT(data, '$.data.listCompatibility')) AS compat_array
  FROM `inner-replica-399308.timeleft.feedback_changelog`
  WHERE data IS NOT NULL
),
unnested AS (
  SELECT
    event_id,
    reviewer_id,
    compat_entry
  FROM parsed,
  UNNEST(compat_array) AS compat_entry
),
cleaned AS (
  SELECT
    event_id,
    reviewer_id,
    -- Remove leading/trailing quotes and unescape inner quotes
    REPLACE(
      REGEXP_REPLACE(compat_entry, r'^"|"$', ''),  -- Remove leading/trailing "
      '\\\"', '\"'
    ) AS compat_json_str
  FROM unnested
)
SELECT
  event_id,
  reviewer_id,
  JSON_EXTRACT_SCALAR(compat_json_str, '$.Feedback') AS feedback,
   SUBSTR(JSON_EXTRACT_SCALAR(compat_json_str, '$.userID'),LENGTH('user/') + 1) AS user_id
FROM cleaned