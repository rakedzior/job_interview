with item_totals as (

    select
        order_id,
        sum(line_amount) as items_total,
        sum(quantity) as item_quantity
    from {{ ref('stg_order_items') }}
    group by order_id

)

select
    o.order_id,
    o.customer_id,
    c.customer_name,
    c.country,
    c.loyalty_tier,
    o.ordered_at,
    o.status,
    o.currency,
    o.order_total,
    coalesce(i.items_total, 0) as items_total,
    coalesce(i.item_quantity, 0) as item_quantity,
    o.order_total - coalesce(i.items_total, 0) as order_item_difference
from {{ ref('stg_orders') }} as o
left join {{ ref('stg_customers') }} as c
    on o.customer_id = c.customer_id
left join item_totals as i
    on o.order_id = i.order_id