/* 09_create_clean_delays.sql
   Purpose : Build dbo.clean_delays: raw rows + cleaned station/line/cause (the single source for all dimensions and the fact table)
   Requires: 05_map_line, 07_map_station, stg_delay_codes
   Database: TTC_Delays (raw table dbo.[ttc-subway-delay-data-2024] is never modified) */

USE TTC_Delays;

DROP TABLE IF EXISTS dbo.clean_delays;

SELECT f.[Date],
       f.[Time],
       DATEPART(HOUR, f.[Time])               AS hour_of_day,
       f.[Day],
       ISNULL(ms.clean_name, 'Other')         AS station,
       f.Station                              AS station_raw,
       ISNULL(ml.clean_line, 'Unknown')       AS line,
       f.Line                                 AS line_raw,
       f.Code,
       ISNULL(d.description, 'Unknown code')  AS cause,
       f.Min_Delay,
       f.Min_Gap,
       f.Bound,
       f.Vehicle
INTO dbo.clean_delays
FROM dbo.[ttc-subway-delay-data-2024] AS f
LEFT JOIN dbo.map_station     AS ms ON f.Station = ms.raw_name
LEFT JOIN dbo.map_line        AS ml ON f.Line    = ml.raw_line
LEFT JOIN dbo.stg_delay_codes AS d  ON f.Code    = d.code;

-- Check: expect 26467 events and 74274 minutes
SELECT COUNT(*) AS events, SUM(Min_Delay) AS minutes
FROM dbo.clean_delays;
