select
    order_id::varchar as order_id,
    product_id::varchar as product_id,
    quantity::number as quantity,
    unit_price::number(10, 2) as unit_price,
    quantity * unit_price as line_amount
from {{ source('raw', 'order_items_parquet') }}