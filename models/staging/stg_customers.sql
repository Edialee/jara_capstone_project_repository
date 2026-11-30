SELECT
    customer_id,
    full_name,
    LOWER(TRIM(city)) AS city,
    LOWER(TRIM(tier)) AS tier,
    signup_date
FROM {{ source('raw_jara', 'customers') }}