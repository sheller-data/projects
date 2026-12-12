-- customer_profile MRR must equal active MRR in fct_subscriptions.
select c.total as c360_mrr, f.total as fact_mrr
from (select coalesce(sum(current_mrr_usd), 0) as total from {{ ref('customer_profile') }}) c,
     (select coalesce(sum(mrr_usd), 0) as total from {{ ref('fct_subscriptions') }} where is_active) f
where c.total <> f.total
