SELECT 
    ticket_volume,
    week_start,
    lower(category) AS category
FROM {{ source('raw_jara', 'weekly_tickets_volume_category') }}