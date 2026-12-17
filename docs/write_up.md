# What drives electricity demand and prices in Australia?

## The question

How do weather and time of day affect electricity demand and prices across the five states in Australia's main power grid (the NEM)? I used one year of public data, from October 2025 to September 2026: a price and demand figure every 5 minutes for each state, next to the daily weather in each capital city.

## How I built it

Python downloads the data and loads it into PostgreSQL, dbt cleans and joins it and runs 61 automatic checks, and Power BI shows the results on four pages. Three decisions I'd point to:

- **Switching to AEMO's monthly archive.** I first planned to use the daily report files, but they only keep about 12 months. When I checked, 1 to 14 October 2025 had already been deleted. The monthly archive keeps everything, and it's 24 files instead of 365.
- **Safe re-runs.** Before loading a file, the script deletes any rows from that same file, all in one step. So running it twice never doubles the data, and a failed load never leaves a month empty.
- **The 288 test.** A day has 288 five-minute intervals, so a dbt test checks that every state has exactly 288 on every one of the 1,825 state-days. Nothing missing, nothing counted twice.

The full setup is in the [README](../README.md), and every main choice and its trade-off is in the [decision log](decision_log.md).

## What I found

The charts behind these numbers are in the [dashboard screenshots](../README.md#dashboard).

**1. Rooftop solar empties the grid at midday.** On a spring day in SA, grid demand falls to about 450 MW at midday, then climbs to about 1,600 MW in the evening. People still use power at midday, but their own solar panels cover most of it.

**2. Cheap middays, expensive evenings.** In SA the median midday price is below $0 in spring and summer, then about $100/MWh at 6 PM. Because far more power is used in the evening, the average price weighted by demand is about 25% higher than the simple average. A simple average makes power look cheaper than it really was.

**3. Hot days bring price spikes.** I counted a spike as any 5-minute price above $300/MWh. On the hottest 10% of days, SA had a spike on 59% of days, against 18% on normal days. NSW went from 7% to 39%. Some days hit $20,300/MWh, the 2025-26 market price cap. NSW reached it on 10 October 2025. The cap rose to $23,200/MWh on 1 July 2026.

**4. Tasmania is the opposite.** Its cold days had a spike 18% of the time, against 8% of its hot days. Tasmania is cooler, so winter heating is the likely reason its system gets stretched in the cold.

## Limitations

- **Rooftop solar isn't counted in demand.** The figures only show power taken from the grid, so real use at midday is higher.
- **Some weather data isn't checked yet.** 35% of the temperature values and 57% of the rain values are still marked "not yet quality checked" by the Bureau of Meteorology. I kept them, and the dashboard shows the share for each state.
- **One weather station per state.** The capital city's weather doesn't match the whole state.
- **One year only.** There are only a handful of very hot days, so those results could shift with more data.

## What I'd do next

Add more years of data and AEMO's rooftop solar estimates, so the results rest on more days and show total use, not just grid demand.
