select
    sf_account_id,
    maxio_customer_id,
    stripe_customer_id,
    cast(last_reviewed as date) as last_reviewed
from {{ source('raw', 'id_crosswalk') }}
