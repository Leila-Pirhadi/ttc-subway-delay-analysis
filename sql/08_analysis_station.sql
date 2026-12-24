/* Analysis: delay by station (raw, distribution, interchange check, map_station)
   Database: TTC_Delays | Raw table: dbo.[ttc-subway-delay-data-2024] (never modified)
   Each query is independent: select it, then press F5. */

USE TTC_Delays;
GO

/* ---------- 6. Question: which STATION? ---------- */
SELECT TOP 10 Station,
       COUNT(*)       AS event,
       SUM(Min_Delay) AS totaldelay,
       CAST(SUM(Min_Delay) * 100.0
            / (SELECT SUM(Min_Delay) FROM dbo.[ttc-subway-delay-data-2024])
            AS DECIMAL(5,1)) AS perc
FROM dbo.[ttc-subway-delay-data-2024]
GROUP BY Station
ORDER BY totaldelay DESC;

-- how many distinct station names? (expect 456)
SELECT COUNT(DISTINCT Station) AS distinct_names
FROM dbo.[ttc-subway-delay-data-2024];

-- how are the names spread by event count? (expect 456 / 273 with 1 event / 2 between 50 and 100)
SELECT
    COUNT(*)                                                AS distinct_names,
    SUM(CASE WHEN cnt = 1 THEN 1 ELSE 0 END)                AS only_1,
    SUM(CASE WHEN cnt BETWEEN 2 AND 49 THEN 1 ELSE 0 END)   AS from_2_to_49,
    SUM(CASE WHEN cnt BETWEEN 50 AND 99 THEN 1 ELSE 0 END)  AS from_50_to_99,
    SUM(CASE WHEN cnt >= 100 THEN 1 ELSE 0 END)             AS from_100_up
FROM (
    SELECT Station, COUNT(*) AS cnt
    FROM dbo.[ttc-subway-delay-data-2024]
    GROUP BY Station
) AS t;

-- names with 50+ events or 100+ minutes (the "important" names, alphabetical)
SELECT Station,
       COUNT(*)       AS event,
       SUM(Min_Delay) AS totaldelay
FROM dbo.[ttc-subway-delay-data-2024]
GROUP BY Station
HAVING COUNT(*) >= 50 OR SUM(Min_Delay) >= 100
ORDER BY Station;

-- interchange check: does each raw name belong mostly to one line?
SELECT Station, Line, COUNT(*) AS event
FROM dbo.[ttc-subway-delay-data-2024]
WHERE Station IN ('SHEPPARD STATION', 'SHEPPARD-YONGE STATION',
                  'BLOOR STATION', 'YONGE BD STATION',
                  'ST GEORGE YUS STATION', 'ST GEORGE BD STATION',
                  'SPADINA YUS STATION', 'SPADINA BD STATION')
GROUP BY Station, Line
ORDER BY Station, event DESC;

-- station map coverage (needs dbo.map_station, see map_station.sql)
-- expected: Mapped 25126 / 71147, Other 1341 / 3127
SELECT CASE WHEN m.clean_name IS NULL THEN 'Other' ELSE 'Mapped' END AS grp,
       COUNT(*)         AS event,
       SUM(f.Min_Delay) AS totaldelay
FROM dbo.[ttc-subway-delay-data-2024] AS f
LEFT JOIN dbo.map_station AS m
       ON f.Station = m.raw_name
GROUP BY CASE WHEN m.clean_name IS NULL THEN 'Other' ELSE 'Mapped' END;
