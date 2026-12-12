select
    s.subscription_id,
    m.customer_key,
    s.maxio_customer_id,
    s.plan_name,
    s.mrr_usd,
    s.status,
    (s.status = 'active')   as is_active,
    s.start_date,
    s.cancel_date
from {{ ref('stg_maxio_subscriptions') }} s
join {{ ref('int_customer_identity_map') }} m
    on m.source_system = 'maxio'
   and m.source_id = s.maxio_customer_id
where m.customer_key is not null
