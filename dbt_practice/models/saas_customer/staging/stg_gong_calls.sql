select
    call_id,
    account_name_raw,
    {{ normalize_name('account_name_raw') }} as account_name_normalized,
    cast(call_date as date)                  as call_date,
    cast(duration_min as integer)            as duration_min,
    rep_name,
    cast(_loaded_at as timestamp)            as loaded_at
from {{ source('raw', 'gong_calls') }}
