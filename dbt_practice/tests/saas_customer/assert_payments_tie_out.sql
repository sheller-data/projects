-- Every succeeded Stripe dollar must be either in fct_payments or in the review queue.
with raw_total as (
    select coalesce(sum(amount_usd), 0) as amt
    from {{ ref('stg_stripe_payments') }}
    where status = 'succeeded'
),
matched as (
    select coalesce(sum(amount_usd), 0) as amt
    from {{ ref('fct_payments') }}
    where status = 'succeeded'
),
unmatched as (
    select coalesce(sum(p.amount_usd), 0) as amt
    from {{ ref('stg_stripe_payments') }} p
    join {{ ref('identity_review_queue') }} q
        on q.source_system = 'stripe' and q.source_id = p.stripe_customer_id
    where p.status = 'succeeded'
)
select r.amt as raw_amt, m.amt as matched_amt, u.amt as unmatched_amt
from raw_total r, matched m, unmatched u
where r.amt <> m.amt + u.amt
