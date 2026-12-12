-- Records we could not tie to a customer. Nothing is silently dropped:
-- someone reviews this list, fixes the crosswalk or Salesforce, and reruns.
select
    identity_id,
    source_system,
    source_id,
    'no match on crosswalk, email domain, or normalized name' as reason
from {{ ref('int_customer_identity_map') }}
where customer_key is null
