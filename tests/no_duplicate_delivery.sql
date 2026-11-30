SELECT
    delivery_id,
    COUNT(*) AS cnt
FROM {{ ref('stg_deliveries') }}
GROUP BY delivery_id
HAVING COUNT(*) > 1