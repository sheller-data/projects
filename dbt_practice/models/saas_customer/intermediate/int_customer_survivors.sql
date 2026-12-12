-- One surviving Salesforce account per email domain (earliest created wins).
-- This is the duplicate-collapse rule: Bright Smiles appears twice in Salesforce.
with ranked as (
    select
        a.*,
        row_number() over (partition by email_domain order by created_date, sf_account_id) as rn,
        count(*)     over (partition by email_domain)                                       as accounts_in_group
    from {{ ref('stg_sf_accounts') }} a
)

select
    md5(sf_account_id)                 as customer_key,
    sf_account_id                      as primary_sf_account_id,
    account_name                       as customer_name,
    account_name_normalized,
    email_domain,
    billing_state,
    account_owner,
    created_date,
    accounts_in_group - 1              as duplicate_accounts_collapsed
from ranked
where rn = 1
