with daily_metrics as (

    select
        to_date(o.ordered_at) as order_date,
        c.country,
        o.currency,
        count(*) as total_orders,
        coalesce(count_if(o.status != 'cancelled'), 0) as non_cancelled_orders,
        coalesce(count_if(o.status = 'cancelled'), 0) as cancelled_orders,
        sum(iff(o.status != 'cancelled', o.order_total, 0)) as gross_sales,
        sum(iff(o.status = 'cancelled', o.order_total, 0)) as cancelled_value
    from {{ ref('fct_orders_current') }} as o
    left join {{ ref('stg_customers') }} as c
        on o.customer_id = c.customer_id
    group by 1, 2, 3

)

select
    order_date,
    country,
    currency,
    total_orders,
    non_cancelled_orders,
    cancelled_orders,
    gross_sales,
    cancelled_value,
    {{ safe_divide('cancelled_orders', 'total_orders') }} as cancellation_rate
from daily_metrics
