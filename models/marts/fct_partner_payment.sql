SELECT
    month,
    COUNT(*) AS partner_delivered_jobs,
    SUM(distance_km_clean) AS total_km,
    SUM(distance_km_clean) * 220 AS amount_due_ngn
FROM {{ ref('stg_deliveries') }}
WHERE fleet_clean = 'partner'
  AND status_clean = 'delivered'
GROUP BY month
ORDER BY month;
