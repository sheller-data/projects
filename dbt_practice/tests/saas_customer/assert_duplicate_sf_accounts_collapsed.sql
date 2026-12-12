-- The two Bright Smiles Salesforce accounts must resolve to ONE customer.
select customer_name, count(*) as n
from {{ ref('dim_customer') }}
where lower(customer_name) like 'bright smiles%'
group by customer_name
having count(*) <> 1
