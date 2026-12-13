select
    payload:"customer_id"::varchar as customer_id,
    payload:"name"::varchar as customer_name,
    upper(payload:"country"::varchar) as country,
    lower(payload:"tier"::varchar) as loyalty_tier
from {{ source('raw', 'customers_json') }}