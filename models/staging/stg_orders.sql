with source_data as (
    select *
    from {{ source('raw', 'orders_csv') }}
),

cleaned as (
    select
        trim(order_id) as order_id,
        trim(customer_id) as customer_id,
        try_to_timestamp_ntz(ordered_at) as ordered_at,
        try_to_timestamp_ntz(updated_at) as updated_at,
        ingested_at,
        source_file,
        source_row_number::number as source_row_number,
        lower(trim(status)) as status,
        upper(trim(currency)) as currency,
        try_to_decimal(order_total, 10, 2) as order_total
    from source_data
)

-- Replayed immutable snapshots can contain multiple versions of an order.
-- The source contract requires updated_at to advance when the order changes.
select *
from cleaned
qualify row_number() over (
    partition by order_id
    order by
        updated_at desc nulls last,
        ingested_at desc nulls last,
        source_file desc nulls last,
        source_row_number desc nulls last
) = 1
