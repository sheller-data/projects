select
    sf_account_id,
    account_name,
    {{ normalize_name('account_name') }}  as account_name_normalized,
    lower(trim(email_domain))             as email_domain,
    billing_state,
    account_owner,
    cast(created_date as date)            as created_date,
    cast(_loaded_at as timestamp)         as loaded_at
from {{ source('raw', 'sf_accounts') }}
