with subs as (
    select
        customer_key,
        sum(case when is_active then mrr_usd else 0 end)   as current_mrr_usd,
        sum(case when is_active then 1 else 0 end)         as active_subscription_count,
        count(*)                                           as lifetime_subscription_count,
        min(start_date)                                    as first_subscription_date
    from {{ ref('fct_subscriptions') }}
    group by customer_key
),

primary_plan as (
    select customer_key, plan_name as primary_plan
    from (
        select
            customer_key,
            plan_name,
            row_number() over (partition by customer_key order by mrr_usd desc, subscription_id) as rn
        from {{ ref('fct_subscriptions') }}
        where is_active
    ) x
    where rn = 1
),

pay as (
    select
        customer_key,
        sum(case when status = 'succeeded' then amount_usd else 0 end)  as total_paid_usd,
        sum(case when status = 'failed' then 1 else 0 end)              as failed_payment_count,
        sum(case when status = 'refunded' then amount_usd else 0 end)   as total_refunded_usd,
        max(case when status = 'succeeded' then paid_at end)            as last_successful_payment_at
    from {{ ref('fct_payments') }}
    group by customer_key
),

tickets as (
    select
        m.customer_key,
        count(*)                                         as total_ticket_count,
        sum(case when t.status = 'open' then 1 else 0 end) as open_ticket_count
    from {{ ref('stg_support_tickets') }} t
    join {{ ref('int_customer_identity_map') }} m
        on m.source_system = 'support' and m.source_id = t.ticket_id
    where m.customer_key is not null
    group by m.customer_key
),

calls as (
    select
        m.customer_key,
        count(*)            as sales_call_count,
        max(g.call_date)    as last_sales_call_date
    from {{ ref('stg_gong_calls') }} g
    join {{ ref('int_customer_identity_map') }} m
        on m.source_system = 'gong' and m.source_id = g.call_id
    where m.customer_key is not null
    group by m.customer_key
)

select
    d.customer_key,
    d.customer_name,
    d.billing_state,
    d.account_owner,
    case
        when coalesce(s.current_mrr_usd, 0) > 0 then 'active'
        when s.customer_key is not null          then 'churned'
        else 'no_subscription'
    end                                            as customer_status,
    pp.primary_plan,
    coalesce(s.current_mrr_usd, 0)                 as current_mrr_usd,
    coalesce(s.active_subscription_count, 0)       as active_subscription_count,
    s.first_subscription_date,
    coalesce(p.total_paid_usd, 0)                  as total_paid_usd,
    coalesce(p.total_refunded_usd, 0)              as total_refunded_usd,
    coalesce(p.failed_payment_count, 0)            as failed_payment_count,
    p.last_successful_payment_at,
    coalesce(t.total_ticket_count, 0)              as total_ticket_count,
    coalesce(t.open_ticket_count, 0)               as open_ticket_count,
    coalesce(c.sales_call_count, 0)                as sales_call_count,
    c.last_sales_call_date
from {{ ref('dim_customer') }} d
left join subs s          on s.customer_key = d.customer_key
left join primary_plan pp on pp.customer_key = d.customer_key
left join pay p           on p.customer_key = d.customer_key
left join tickets t       on t.customer_key = d.customer_key
left join calls c         on c.customer_key = d.customer_key
