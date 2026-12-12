select
    subscription_id,
    maxio_customer_id,
    customer_name,
    {{ email_domain('billing_email') }}   as email_domain,
    plan_name,
    cast(mrr_usd as decimal(12, 2))       as mrr_usd,
    lower(status)                         as status,
    cast(start_date as date)              as start_date,
    cast(cancel_date as date)             as cancel_date,
    cast(_loaded_at as timestamp)         as loaded_at
from {{ source('raw', 'maxio_subscriptions') }}
