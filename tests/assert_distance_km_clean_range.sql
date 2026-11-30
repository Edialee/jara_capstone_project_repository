select *
from {{ ref('stg_deliveries') }}
where distance_km_clean < 0
   or distance_km_clean > 100