WITH october AS (
    SELECT SUM(distance_km_clean) * 220 AS oct_amount
    FROM {{ ref('stg_deliveries') }}
    WHERE fleet_clean = 'partner'
      AND status_clean = 'delivered'
      AND month = '2025-10-01'
)

SELECT oct_amount
FROM october
WHERE ABS(oct_amount - 773146) > 0.01