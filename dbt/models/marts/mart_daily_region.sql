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
        min(price_aud_mwh) as min_price_aud_mwh
    from {{ ref('fact_price_demand') }}
    group by region_code, date_key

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
    w.max_temp_c,
    w.max_temp_quality,
    w.min_temp_c,
    w.min_temp_quality,
    w.rainfall_mm,
    w.rainfall_period_days,
    w.rainfall_quality,
    w.solar_exposure_mj_m2
from daily as d
left join {{ ref('fact_daily_weather') }} as w
    on w.region_code = d.region_code
    and w.date_key = d.date_key