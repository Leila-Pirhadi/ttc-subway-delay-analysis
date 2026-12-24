/* 10_dim_date.sql
   Purpose : One row per calendar day with month, weekday, season and weekend flag. Written as one statement so it is re-runnable (the original ran as separate ALTER/UPDATE steps).
   Requires: 09_create_clean_delays
   Database: TTC_Delays (raw table dbo.[ttc-subway-delay-data-2024] is never modified) */

SET DATEFIRST 7;  -- Sunday = 1, so weekend = DayOfWeekNumber 1 or 7
DROP TABLE IF EXISTS dbo.dim_date;

SELECT  CAST(CONVERT(VARCHAR(8), x.[Date], 112) AS INT)  AS datekey,
        x.[Date]                                          AS fullday,
        DAY(x.[Date])                                     AS daynumber,
        MONTH(x.[Date])                                   AS monthnumber,
        CAST(DATENAME(MONTH,   x.[Date]) AS VARCHAR(20))  AS monthname,
        CAST(DATENAME(WEEKDAY, x.[Date]) AS VARCHAR(15))  AS dayname,
        YEAR(x.[Date])                                    AS [year],
        CAST(CASE WHEN MONTH(x.[Date]) IN (12,1,2) THEN 'winter'
                  WHEN MONTH(x.[Date]) IN (3,4,5)  THEN 'spring'
                  WHEN MONTH(x.[Date]) IN (6,7,8)  THEN 'summer'
                  ELSE 'fall' END AS VARCHAR(10))         AS Season,
        DATEPART(WEEKDAY, x.[Date])                       AS DayOfWeekNumber,
        CAST(CASE WHEN DATEPART(WEEKDAY, x.[Date]) IN (1,7) THEN 1 ELSE 0 END AS BIT) AS weekend
INTO dbo.dim_date
FROM (SELECT DISTINCT [Date] FROM dbo.clean_delays) AS x;

-- Check: 366 days in 2024
SELECT COUNT(*) AS days, MIN(fullday) AS first_day, MAX(fullday) AS last_day FROM dbo.dim_date;
