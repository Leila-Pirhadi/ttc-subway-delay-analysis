/* 12_dim_station.sql
   Purpose : One row per cleaned station; "Other" is flagged as not an actual station.
   Requires: 09_create_clean_delays
   Database: TTC_Delays (raw table dbo.[ttc-subway-delay-data-2024] is never modified) */

DROP TABLE IF EXISTS dbo.dim_station;

CREATE TABLE dbo.dim_station (
    stationkey      INT IDENTITY(1,1) PRIMARY KEY,
    stationname     VARCHAR(100) NOT NULL UNIQUE,
    isactualstation BIT NOT NULL
);

INSERT INTO dbo.dim_station (stationname, isactualstation)
SELECT DISTINCT
    station,
    CASE WHEN station = 'Other' THEN 0 ELSE 1 END
FROM dbo.clean_delays
WHERE station IS NOT NULL;

-- Check: 71 rows (70 stations + Other)
SELECT COUNT(*) AS stations FROM dbo.dim_station;
