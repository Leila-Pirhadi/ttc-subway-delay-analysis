/* 11_dim_time.sql
   Purpose : One row per minute of the day (1,440 rows). TimeKey = HHMM.
   Requires: none
   Database: TTC_Delays (raw table dbo.[ttc-subway-delay-data-2024] is never modified) */

DROP TABLE IF EXISTS dbo.dim_time;

CREATE TABLE dbo.dim_time (
    timekey      INT NOT NULL PRIMARY KEY,
    timevalue    TIME(0),
    hour24       INT,
    minutess     INT,
    hour12       INT,
    AmPm         CHAR(2),
    Daypart      VARCHAR(20),
    hourlable    VARCHAR(5),
    DayPartSort  TINYINT,
    IsRushHour   BIT
);

WITH n AS (
    SELECT 0 AS m
    UNION ALL
    SELECT m + 1 FROM n WHERE m < 1439
)
INSERT INTO dbo.dim_time
    (timekey, timevalue, hour24, minutess, hour12, AmPm,
     hourlable, Daypart, DayPartSort, IsRushHour)
SELECT
    (m / 60) * 100 + (m % 60),
    DATEADD(MINUTE, m, CAST('00:00' AS TIME(0))),
    m / 60,
    m % 60,
    CASE WHEN (m / 60) % 12 = 0 THEN 12 ELSE (m / 60) % 12 END,
    CASE WHEN m / 60 < 12 THEN 'AM' ELSE 'PM' END,
    RIGHT('0' + CAST(m / 60 AS VARCHAR(2)), 2) + ':00',
    CASE
        WHEN m / 60 = 5               THEN 'Early Morning'
        WHEN m / 60 BETWEEN 6  AND 9  THEN 'AM Rush'
        WHEN m / 60 BETWEEN 10 AND 14 THEN 'Midday'
        WHEN m / 60 BETWEEN 15 AND 18 THEN 'PM Rush'
        WHEN m / 60 BETWEEN 19 AND 22 THEN 'Evening'
        ELSE 'Late Night'
    END,
    CASE
        WHEN m / 60 = 5               THEN 1
        WHEN m / 60 BETWEEN 6  AND 9  THEN 2
        WHEN m / 60 BETWEEN 10 AND 14 THEN 3
        WHEN m / 60 BETWEEN 15 AND 18 THEN 4
        WHEN m / 60 BETWEEN 19 AND 22 THEN 5
        ELSE 6
    END,
    CASE WHEN m / 60 BETWEEN 6 AND 9 OR m / 60 BETWEEN 15 AND 18
         THEN 1 ELSE 0 END
FROM n
OPTION (MAXRECURSION 1440);


select *
from dim_time