WITH deduped AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY delivery_id
            ORDER BY created_at
        ) AS rn
    FROM {{ source('raw_jara', 'deliveries') }}
)

SELECT
    delivery_id,
    customer_id,
    rider_id,
    pickup_city,

    -- FIX 1: Distance in metres -> km
    -- 107 rows in 17-23 Nov have 1,400 - 26,100 km. They are metres.
    CASE
        WHEN distance_km > 1000 THEN distance_km / 1000.0
        ELSE distance_km
    END AS distance_km_clean,

    distance_km AS distance_km_raw,

    -- FIX 2: Normalise status
    -- delivered / Delivered / completed = delivered
    -- failed / Failed = failed
    CASE
        WHEN LOWER(TRIM(status)) IN ('delivered', 'completed') THEN 'delivered'
        WHEN LOWER(TRIM(status)) = 'failed' THEN 'failed'
        WHEN LOWER(TRIM(status)) = 'cancelled' THEN 'cancelled'
        ELSE LOWER(TRIM(status))
    END AS status_clean,

    LOWER(TRIM(status)) AS status_raw,
    LOWER(TRIM(fleet)) AS fleet_clean,
    delivery_fee,
    created_at,
    DATE_TRUNC('month', created_at) AS month

FROM deduped
WHERE rn = 1