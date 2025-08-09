SELECT
  reviewed_user_zone_id AS zone_id,
  COUNT(*) AS total_connections,
  SUM(is_good_connection) AS good_connections,
  SUM(is_bad_connection) AS bad_connections,
  SUM(is_no_show) AS no_show_connections,
  ROUND(SAFE_DIVIDE(SUM(is_good_connection), COUNT(*)), 3) AS pct_good_connections,
  ROUND(SAFE_DIVIDE(SUM(is_bad_connection), COUNT(*)), 3) AS pct_bad_connections,
  ROUND(SAFE_DIVIDE(SUM(is_no_show), COUNT(*)), 3) AS pct_no_show
FROM {{ ref('int_user_connections') }}
GROUP BY reviewed_user_zone_id

