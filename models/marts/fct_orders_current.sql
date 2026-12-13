-- Current order state at one row per order_id.
-- Snowflake's load timestamp is the arrival watermark, so a late event with an
-- old ordered_at is still picked up when its file is newly loaded.
-- The source must use a new immutable file path for each changed snapshot.
-- The checked-in demo uses full snapshots, so each new file version re-merges
-- every order. Delta/CDC files are needed for selective processing at scale.
-- A missing row is not a delete; hard deletes need tombstones or a coordinated
-- full rebuild.
-- For a missed older load, widen the source window with backfill_start_ingested_at.
-- Example:
-- dbt build --select fct_orders_current+ --vars "{backfill_start_ingested_at: '2026-12-01 00:00:00 +00:00'}"
{{
    config(
        materialized='incremental',
        incremental_strategy='merge',
        unique_key='order_id',
        on_schema_change='fail'
    )
}}

with orders_to_merge as (

    select
        order_id,
        customer_id,
        ordered_at,
        updated_at,
        ingested_at,
        source_file,
        source_row_number,
        status,
        currency,
        order_total
    from {{ ref('stg_orders') }}

    {% if is_incremental() %}
        where ingested_at >=
            {% if var('backfill_start_ingested_at', none) %}
                to_timestamp_tz('{{ var("backfill_start_ingested_at") }}')
            {% else %}
                dateadd(
                    hour,
                    -{{ var('late_arrival_lookback_hours', 72) | int }},
                    (
                        select coalesce(
                            max(ingested_at),
                            '1900-01-01 00:00:00 +00:00'::timestamp_tz
                        )
                        from {{ this }}
                    )
                )
            {% endif %}
    {% endif %}

)

select
    order_id,
    customer_id,
    ordered_at,
    updated_at,
    ingested_at,
    source_file,
    source_row_number,
    status,
    currency,
    order_total
from orders_to_merge
