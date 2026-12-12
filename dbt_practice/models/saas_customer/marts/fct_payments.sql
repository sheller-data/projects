select
    p.payment_id,
    m.customer_key,
    p.stripe_customer_id,
    p.amount_usd,
    p.status,
    p.paid_at
from {{ ref('stg_stripe_payments') }} p
join {{ ref('int_customer_identity_map') }} m
    on m.source_system = 'stripe'
   and m.source_id = p.stripe_customer_id
where m.customer_key is not null
