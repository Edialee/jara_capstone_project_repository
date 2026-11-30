SELECT
    rider_id,
    rider_name,
    LOWER(TRIM(vehicle_type)) AS vehicle_type,
    LOWER(TRIM(fleet)) AS fleet,
    LOWER(TRIM(base_city)) AS base_city
FROM {{ source('raw_jara', 'riders') }}