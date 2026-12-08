-- One row per region per market day: daily demand and price, with that day's weather.
-- Built in dbt, not Power BI, so it can be tested (decision 13).
-- Two daily prices (decision 26):
--   avg_price_aud_mwh: simple average of the interval prices, the typical price in a slot
--   demand_weighted_price_aud_mwh: sum(price x demand) / sum(demand), what energy actually cost

with daily as (

    select
        region_code,
        date_key,
        count(*) as intervals,
        max(demand_mw) as peak_demand_mw,
        avg(demand_mw) as avg_demand_mw,
        avg(price_aud_mwh) as avg_price_aud_mwh,
        sum(price_aud_mwh * demand_mw) / nullif(sum(demand_mw), 0) as demand_weighted_price_aud_mwh,
        max(price_aud_mwh) as max_price_aud_mwh,
        min(price_aud_mwh) as min_price_aud_mwh,
        count(*) filter (where is_price_spike) as spike_intervals
    from {{ ref('fact_price_demand') }}
    group by region_code, date_key

),

-- Extreme days are set per region, so each region is compared with its own climate (decision 32):
-- hot = the hottest 10% of days by max temperature, cold = the coldest 10% by min temperature
thresholds as (

    select
        region_code,
        percentile_cont(0.9) within group (order by max_temp_c) as hot_threshold_c,
        percentile_cont(0.1) within group (order by min_temp_c) as cold_threshold_c
    from {{ ref('fact_daily_weather') }}
    group by region_code

)

select
    d.region_code,
    d.date_key,
    d.intervals,
    round(d.peak_demand_mw, 2) as peak_demand_mw,
    round(d.avg_demand_mw, 2) as avg_demand_mw,
    round(d.avg_price_aud_mwh, 2) as avg_price_aud_mwh,
    round(d.demand_weighted_price_aud_mwh, 2) as demand_weighted_price_aud_mwh,
    round(d.max_price_aud_mwh, 2) as max_price_aud_mwh,
    round(d.min_price_aud_mwh, 2) as min_price_aud_mwh,
    d.spike_intervals,
    w.max_temp_c,
    w.max_temp_quality,
    w.min_temp_c,
    w.min_temp_quality,
    w.rainfall_mm,
    w.rainfall_period_days,
    w.rainfall_quality,
    -- BOM rainfall covers the 24 hours to 9am, so the NEXT day's value mostly
    -- describes this day. Left blank when that value covers more than one day.
    case
        when lead(w.rainfall_period_days) over (partition by d.region_code order by d.date_key) = 1
            then lead(w.rainfall_mm) over (partition by d.region_code order by d.date_key)
    end as rainfall_day_mm,
    w.solar_exposure_mj_m2,
    case
        when w.max_temp_c >= t.hot_threshold_c then 'Hot'
        when w.min_temp_c <= t.cold_threshold_c then 'Cold'
        when w.max_temp_c is null or w.min_temp_c is null then 'No data'
        else 'Normal'
    end as temp_extreme,
    case
        when w.max_temp_c >= t.hot_threshold_c then 3
        when w.min_temp_c <= t.cold_threshold_c then 1
        when w.max_temp_c is null or w.min_temp_c is null then 4
        else 2
    end as temp_extreme_order
from daily as d
left join {{ ref('fact_daily_weather') }} as w
    on w.region_code = d.region_code
    and w.date_key = d.date_key
left join thresholds as t
    on t.region_code = d.region_code