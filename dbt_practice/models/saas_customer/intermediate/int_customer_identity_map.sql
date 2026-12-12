-- Long table: every source record/ID -> customer_key, with the rule that matched it.
-- Match priority: 1) crosswalk (exact IDs)  2) email domain  3) normalized name  else 'unmatched'.
with sf_map as (select * from {{ ref('int_sf_account_map') }}),
survivors  as (select * from {{ ref('int_customer_survivors') }}),
crosswalk  as (select * from {{ ref('stg_id_crosswalk') }}),

salesforce as (
    select
        'salesforce'            as source_system,
        sf_account_id           as source_id,
        customer_key,
        'sf_domain_dedup'       as match_rule
    from sf_map
),

maxio_customers as (
    select distinct maxio_customer_id, email_domain
    from {{ ref('stg_maxio_subscriptions') }}
),
maxio as (
    select
        'maxio'                                   as source_system,
        c.maxio_customer_id                       as source_id,
        coalesce(m.customer_key, s.customer_key)  as customer_key,
        case
            when m.customer_key is not null then 'crosswalk'
            when s.customer_key is not null then 'email_domain'
            else 'unmatched'
        end                                       as match_rule
    from maxio_customers c
    left join crosswalk x  on x.maxio_customer_id = c.maxio_customer_id
    left join sf_map m     on m.sf_account_id = x.sf_account_id
    left join survivors s  on s.email_domain = c.email_domain
),

stripe_customers as (
    select distinct stripe_customer_id, email_domain
    from {{ ref('stg_stripe_payments') }}
),
stripe as (
    select
        'stripe'                                  as source_system,
        c.stripe_customer_id                      as source_id,
        coalesce(m.customer_key, s.customer_key)  as customer_key,
        case
            when m.customer_key is not null then 'crosswalk'
            when s.customer_key is not null then 'email_domain'
            else 'unmatched'
        end                                       as match_rule
    from stripe_customers c
    left join crosswalk x  on x.stripe_customer_id = c.stripe_customer_id
    left join sf_map m     on m.sf_account_id = x.sf_account_id
    left join survivors s  on s.email_domain = c.email_domain
),

support as (
    select
        'support'                                 as source_system,
        t.ticket_id                               as source_id,
        s.customer_key,
        case when s.customer_key is not null then 'email_domain' else 'unmatched' end as match_rule
    from {{ ref('stg_support_tickets') }} t
    left join survivors s on s.email_domain = t.email_domain
),

gong as (
    select
        'gong'                                    as source_system,
        g.call_id                                 as source_id,
        s.customer_key,
        case when s.customer_key is not null then 'normalized_name' else 'unmatched' end as match_rule
    from {{ ref('stg_gong_calls') }} g
    left join survivors s on s.account_name_normalized = g.account_name_normalized
),

unioned as (
    select * from salesforce
    union all select * from maxio
    union all select * from stripe
    union all select * from support
    union all select * from gong
)

select
    concat(source_system, ':', source_id) as identity_id,
    source_system,
    source_id,
    customer_key,
    match_rule
from unioned
