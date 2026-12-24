# Data dictionary

## fact_delays (26,467 rows; grain = one delay log entry)
| Column | Description |
|---|---|
| delayid | surrogate key |
| datekey, timekey, stationkey, delaycodekey | foreign keys to dimensions (timekey = HHMM) |
| line | YU, BD, SHP, other/unknown |
| bound | direction of travel |
| vehicle | vehicle number |
| min_delay | minutes of delay logged (0 for 64.5% of rows) |
| min_gap | minutes of gap between trains |

## dim_date
datekey, full date, monthnumber, monthname, dayname, DayOfWeekNumber, Season, weekend flag.

## dim_time (1,440 rows)
TimeKey (HHMM), hour24, hourlable, Daypart, DayPartSort, IsRushHour.

## dim_station (71 rows)
stationkey (surrogate), stationname, isactualstation (False for 'Other').

## dim_delaycode (141 rows)
delaycodekey, delaycode, delaydescription, delaycategory (from prefix: EU Equipment, MU Miscellaneous, PU Plant/Infrastructure, SU Security, TU Transportation; XXXXX Unknown).

## Measures
| Measure | Definition |
|---|---|
| Total Delay Minutes | SUM(fact_delays[min_delay]) |
| Total Incidents | COUNTROWS(fact_delays) |
| Avg Delay per Incident | DIVIDE([Total Delay Minutes],[Total Incidents]) |
| grand total delay | CALCULATE([Total Delay Minutes], ALLSELECTED()) |
| delay share % | DIVIDE([Total Delay Minutes],[grand total delay]) |
