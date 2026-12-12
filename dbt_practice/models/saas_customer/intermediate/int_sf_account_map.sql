-- Every Salesforce account (including duplicates) -> surviving customer_key.
select
    a.sf_account_id,
    s.customer_key
from {{ ref('stg_sf_accounts') }} a
join {{ ref('int_customer_survivors') }} s
    on a.email_domain = s.email_domain
