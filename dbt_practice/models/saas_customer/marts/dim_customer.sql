select
    customer_key,
    primary_sf_account_id,
    customer_name,
    email_domain,
    billing_state,
    account_owner,
    created_date,
    duplicate_accounts_collapsed
from {{ ref('int_customer_survivors') }}
