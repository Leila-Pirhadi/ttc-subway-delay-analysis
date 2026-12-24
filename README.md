# TTC Subway Delay Analysis (2024)

End-to-end analytics project: raw open data → **SQL Server star schema** → **Power BI dashboard** answering *when, where and why* Toronto subway delays happen.

![Dashboard overview](images/01_overview.png)

| Delay Causes | Day & Hour | Stations & Lines |
|---|---|---|
| ![](images/02_delay_causes.png) | ![](images/03_day_hour.png) | ![](images/04_stations_lines.png) |

![Hour of day](docs/figures/hour_share.png)

## Business questions
1. Which **causes** produce the most delay minutes, and how does that differ from incident counts?
2. At what **hours and weekdays** does delay concentrate, after normalizing for how many hours are actually active?
3. Which **lines and stations** carry the most delay, and what drives each station?

## Key findings (full year 2024)
| Finding | Evidence |
|---|---|
| 74,274 delay minutes across 26,467 logged incidents | fact table totals |
| Two cause groups dominate | Miscellaneous 35.0% and Security 33.6% of minutes |
| Largest single cause: *Disorderly patron* | 11.5% of minutes, 12.9% of incidents |
| Frequent is not the same as costly | *Injured/ill customer in station*: 10.1% of incidents but 0.3% of minutes |
| Two daily peaks | 06:00-08:59 and 14:00-17:59 = 7 of 24 hours, 39.8% of minutes; hour 16 peaks at 6.2% |
| Tuesday and Thursday highest, weekend lowest | 16.3% / 15.9% vs 12.1% (Sat) / 11.1% (Sun) |
| Two lines carry 96% of minutes | Line YU 57.1%, Line BD 39.3% |
| Largest station: Bloor-Yonge | 3,581 min (4.8% of total); interchange stations combine both lines |

### Caveats (read before quoting numbers)
- **64.5% of log entries have 0 delay minutes.** "Average delay per incident" (2.81 min) therefore includes zero-minute logs; among non-zero entries the mean is about 7.9 min and the median 5 min.
- Delays are **heavy-tailed**: about 1% of incidents account for about 21% of all minutes, so rankings can move with a single large event.
- Delay minutes are minutes logged per incident, **not passenger-minutes**.
- `dim_time.IsRushHour` uses the conventional definition (06:00-09:59 and 15:00-18:59). The windows found empirically in the data (06:00-08:59 and 14:00-17:59) are slightly different, so the dashboard reports the empirical ones.
- Station "Other" (1,341 incidents, 4.2% of minutes) is excluded from the station ranking.
- Monthly and seasonal slices are small samples; patterns differ by season. Findings describe 2024 only and make **no causal claims**.

## Data model (star schema)
```
dim_date ─┐
dim_time ─┼── fact_delays ──┬─ dim_station
          │                 └─ dim_delaycode
```
| Table | Grain / rows | Notes |
|---|---|---|
| fact_delays | one delay log entry, 26,467 | min_delay, min_gap, line, bound, vehicle |
| dim_date | one calendar day | month, weekday, season, weekend flag |
| dim_time | one minute of day, 1,440 | TimeKey = HHMM, daypart, rush-hour flag |
| dim_station | 71 | surrogate key, actual-station flag |
| dim_delaycode | 141 | category derived from code prefix (EU/MU/PU/SU/TU) |

Full column list: [docs/DATA_DICTIONARY.md](docs/DATA_DICTIONARY.md)

## Dashboard (4 pages)
1. **Overview**: KPIs, monthly trend, minutes by category
2. **Delay Causes**: top causes by minutes vs by incidents
3. **Day & Hour**: share of delay by hour and weekday against an equal-share baseline, season slicer
4. **Stations & Lines**: top 15 stations, line comparison, top causes (cross-filtered)

Design choices: shares instead of raw minutes for time patterns; baseline = 1/21 active hours (hours 02:00-04:59 are nearly empty) and 1/7 for weekdays; a single-hue colour ramp (dark = above band, light = below) with symmetric bands of about 10% around the baseline, explained in a legend; every page has a data-based headline and a source line; cause charts are deliberately not cross-filtered so each ranking stays readable.

## Repository structure
```
├── dashboard/ttc_dashboard.pbix
├── sql/               14 numbered scripts, run in order
├── docs/DATA_DICTIONARY.md
├── images/            dashboard screenshots
└── README.md
```

## How to reproduce
1. Create database `TTC_Delays`. Import the 2024 file from [Toronto Open Data](https://open.toronto.ca/dataset/ttc-subway-delay-data/) as `dbo.[ttc-subway-delay-data-2024]` (SSMS: Tasks > Import Flat File) and the TTC delay-code list as `dbo.stg_delay_codes`.
2. Run the scripts in `sql/` in numeric order:

| Script | What it does |
|---|---|
| 01-04 | Data profiling, then day / hour / cause analysis on the raw table |
| 05 `map_line` | Maps messy line spellings to 6 clean values |
| 06 | Delay by line (raw vs cleaned) |
| 07 `map_station` | Maps 74 raw station names to 70 clean stations (interchanges merged) |
| 08 | Delay by station, interchange check, map coverage |
| 09 `clean_delays` | Cleaned working table (26,467 rows) |
| 10-13 | Dimensions: date, time, station, delay code |
| 14 `fact_delays` | Fact table load and key checks |

3. Check: `SELECT COUNT(*), SUM(min_delay) FROM fact_delays;` must return **26,467** and **74,274**.
4. Open `dashboard/ttc_dashboard.pbix`, then Home > Transform data > Data source settings and point it to your server.

## Tech stack
SQL Server (T-SQL, CTEs, surrogate keys) · Power BI (DAX, conditional formatting, Top-N, interactions)

## Data source and licence
City of Toronto Open Data, *TTC Subway Delay Data*, licensed under the [Open Government Licence - Toronto](https://open.toronto.ca/open-data-license/). This project is independent and not affiliated with the TTC.

## Author
**Leila Pirhadi**: aspiring Data Analyst / BI Developer, relocating to Toronto. [LinkedIn](https://www.linkedin.com/) · [GitHub](https://github.com/Leila-Pirhadi)
