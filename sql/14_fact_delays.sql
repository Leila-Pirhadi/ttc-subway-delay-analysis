/* 14_fact_delays.sql
   Purpose : Create and load the fact table (grain: one delay log entry). Column types reconstructed: adjust them if your table differs.
   Requires: 10-13
   Database: TTC_Delays (raw table dbo.[ttc-subway-delay-data-2024] is never modified) */

DROP TABLE IF EXISTS dbo.fact_delays;

CREATE TABLE dbo.fact_delays (
    delayid      INT IDENTITY(1,1) PRIMARY KEY,
    datekey      INT,
    timekey      INT,
    stationkey   INT,
    delaycodekey INT,
    line         VARCHAR(30),
    bound        VARCHAR(10),
    vehicle      INT,
    min_delay    INT,
    min_gap      INT
);

INSERT INTO dbo.fact_delays
    (datekey, timekey, stationkey, delaycodekey,
     line, bound, vehicle, min_delay, min_gap)
SELECT
    dd.datekey,
    DATEPART(HOUR, c.[Time]) * 100 + DATEPART(MINUTE, c.[Time]),
    ds.stationkey,
    dc.delaycodekey,
    c.line,
    c.Bound,
    c.Vehicle,
    c.Min_Delay,
    c.Min_Gap
FROM dbo.clean_delays c
LEFT JOIN dbo.dim_date      dd ON dd.fullday     = c.[Date]
LEFT JOIN dbo.dim_station   ds ON ds.stationname = c.station
LEFT JOIN dbo.dim_delaycode dc ON dc.delaycode   = c.Code;


SELECT COUNT(*) AS fact_rows, SUM(min_delay) AS fact_minutes
FROM dbo.fact_delays;

-- Check: expect 26467 rows and 74274 minutes
-- Check: no unmatched keys (all four counts should be 0)
SELECT SUM(CASE WHEN datekey      IS NULL THEN 1 ELSE 0 END) AS null_date,
       SUM(CASE WHEN stationkey   IS NULL THEN 1 ELSE 0 END) AS null_station,
       SUM(CASE WHEN delaycodekey IS NULL THEN 1 ELSE 0 END) AS null_code
FROM dbo.fact_delays;
