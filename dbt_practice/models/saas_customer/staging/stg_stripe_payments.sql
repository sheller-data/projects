select
    payment_id,
    stripe_customer_id,
    {{ email_domain('customer_email') }}  as email_domain,
    cast(amount_usd as decimal(12, 2))    as amount_usd,
    lower(status)                         as status,
    cast(paid_at as timestamp)            as paid_at,
    cast(_loaded_at as timestamp)         as loaded_at
from {{ source('raw', 'stripe_payments') }}
