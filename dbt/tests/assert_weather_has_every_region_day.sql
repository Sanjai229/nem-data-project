select count(*) as row_count
from {{ ref('fact_daily_weather') }}
having count(*) <> (
    (select count(*) from {{ ref('dim_region') }})
    * (select count(*) from {{ ref('dim_date') }})
)