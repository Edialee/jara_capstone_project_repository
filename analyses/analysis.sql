-- Monthly fees amount due prior to clean-up
SELECT
    DATE_TRUNC('month', created_at)::DATE AS month,
    COUNT(*) AS raw_partner_delivered_jobs,
    ROUND(SUM(distance_km), 2) AS raw_total_km,
    ROUND(SUM(distance_km) * 220, 2) AS raw_amount_due_ngn
FROM {{ source('raw_jara', 'deliveries') }}
WHERE fleet = 'partner'
  AND status = 'delivered'
GROUP BY 1
ORDER BY 1

-- daily partners deliveries in november 
SELECT *
FROM {{ source('raw_jara', 'deliveries') }}
WHERE DATE_TRUNC('month', created_at) = '2025-11-01'
AND fleet = 'partner'
ORDER BY created_at


--- distribution 
SELECT
  CASE 
    WHEN distance_km < 100 THEN 'normal' 
    WHEN distance_km > 100 THEN 'outlier' 
  END AS bucket,
  COUNT(*) AS n,
  ROUND(MEDIAN(distance_km), 2) AS median_km,
  ROUND(PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY distance_km), 2) AS p75_km,
  ROUND(MIN(distance_km), 2) AS min_km,
  ROUND(MAX(distance_km), 2) AS max_km,
  ROUND(SUM(distance_km), 2) AS sum_km
FROM {{ source('raw_jara', 'deliveries') }}
WHERE distance_km != 100
GROUP BY 1

























-- cleaned up monthly delivery fees
SELECT
    month,
    COUNT(*) AS partner_delivered_jobs,
    ROUND(SUM(distance_km_clean), 2) AS total_km,
    ROUND(SUM(distance_km_clean) * 220, 2) AS amount_due_ngn,
    CASE
        WHEN month = '2025-10-01' AND ROUND(SUM(distance_km_clean) * 220, 2) = 773146
            THEN 'YES - REPRODUCES BANK EXACTLY'
        WHEN month = '2025-10-01'
            THEN 'NO - DOES NOT MATCH'
        ELSE 'N/A'
    END AS bank_reconciliation_check
FROM {{ ref('stg_deliveries') }}
WHERE fleet_clean = 'partner'
  AND status_clean = 'delivered'
GROUP BY month
ORDER BY month