with expected as (

    select r.region_code, d.date_key
    from {{ ref('dim_region') }} as r
    cross join {{ ref('dim_date') }} as d

),

actual as (

    select region_code, date_key, count(*) as intervals
    from {{ ref('fact_price_demand') }}
    group by region_code, date_key

)

select
    e.region_code,
    e.date_key,
    coalesce(a.intervals, 0) as intervals
from expected as e
left join actual as a
    on a.region_code = e.region_code
    and a.date_key = e.date_key
where coalesce(a.intervals, 0) <> 288