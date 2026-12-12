select
    ticket_id,
    {{ email_domain('requester_email') }} as email_domain,
    subject,
    lower(status)                         as status,
    cast(created_at as timestamp)         as created_at,
    cast(_loaded_at as timestamp)         as loaded_at
from {{ source('raw', 'support_tickets') }}
