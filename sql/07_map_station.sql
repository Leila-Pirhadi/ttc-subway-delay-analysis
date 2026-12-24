USE TTC_Delays;

-- Re-runnable: drop the map table if it already exists
DROP TABLE IF EXISTS dbo.map_station;

-- Mapping table: one row per raw station name we decided to keep.
-- PRIMARY KEY guarantees a raw name can appear only once, so a later JOIN cannot double count.
CREATE TABLE dbo.map_station (
    raw_name   VARCHAR(100) NOT NULL PRIMARY KEY,  -- exactly as it appears in the raw data
    clean_name VARCHAR(100) NOT NULL               -- the name we report in the analysis
);

INSERT INTO dbo.map_station (raw_name, clean_name) VALUES
('BATHURST STATION', 'Bathurst'),
('BAY STATION', 'Bay'),
('BAYVIEW STATION', 'Bayview'),
('BESSARION STATION', 'Bessarion'),
('BLOOR STATION', 'Bloor-Yonge'),
('BROADVIEW STATION', 'Broadview'),
('CASTLE FRANK STATION', 'Castle Frank'),
('CHESTER STATION', 'Chester'),
('CHRISTIE STATION', 'Christie'),
('COLLEGE STATION', 'College'),
('COXWELL STATION', 'Coxwell'),
('DAVISVILLE STATION', 'Davisville'),
('DON MILLS STATION', 'Don Mills'),
('DONLANDS STATION', 'Donlands'),
('DOWNSVIEW PARK STATION', 'Downsview Park'),
('DUFFERIN STATION', 'Dufferin'),
('DUNDAS STATION', 'Dundas'),
('DUNDAS WEST STATION', 'Dundas West'),
('DUPONT STATION', 'Dupont'),
('EGLINTON STATION', 'Eglinton'),
('EGLINTON WEST STATION', 'Eglinton West'),
('FINCH STATION', 'Finch'),
('FINCH WEST STATION', 'Finch West'),
('GLENCAIRN STATION', 'Glencairn'),
('GREENWOOD STATION', 'Greenwood'),
('HIGH PARK STATION', 'High Park'),
('HIGHWAY 407 STATION', 'Highway 407'),
('ISLINGTON STATION', 'Islington'),
('JANE STATION', 'Jane'),
('KEELE STATION', 'Keele'),
('KENNEDY BD STATION', 'Kennedy'),
('KING STATION', 'King'),
('KIPLING STATION', 'Kipling'),
('LANSDOWNE STATION', 'Lansdowne'),
('LAWRENCE STATION', 'Lawrence'),
('LAWRENCE WEST STATION', 'Lawrence West'),
('LESLIE STATION', 'Leslie'),
('MAIN STREET STATION', 'Main Street'),
('MUSEUM STATION', 'Museum'),
('NORTH YORK CTR STATION', 'North York Centre'),
('OLD MILL STATION', 'Old Mill'),
('OSGOODE STATION', 'Osgoode'),
('OSSINGTON STATION', 'Ossington'),
('PAPE STATION', 'Pape'),
('PIONEER VILLAGE STATIO', 'Pioneer Village'),
('QUEEN STATION', 'Queen'),
('QUEEN''S PARK STATION', 'Queen''s Park'),
('ROSEDALE STATION', 'Rosedale'),
('ROYAL YORK STATION', 'Royal York'),
('RUNNYMEDE STATION', 'Runnymede'),
('SHEPPARD STATION', 'Sheppard-Yonge'),
('SHEPPARD WEST STATION', 'Sheppard West'),
('SHEPPARD-YONGE STATION', 'Sheppard-Yonge'),
('SHERBOURNE STATION', 'Sherbourne'),
('SPADINA BD STATION', 'Spadina'),
('SPADINA YUS STATION', 'Spadina'),
('ST ANDREW STATION', 'St Andrew'),
('ST CLAIR STATION', 'St Clair'),
('ST CLAIR WEST STATION', 'St Clair West'),
('ST GEORGE BD STATION', 'St George'),
('ST GEORGE YUS STATION', 'St George'),
('ST PATRICK STATION', 'St Patrick'),
('SUMMERHILL STATION', 'Summerhill'),
('UNION STATION', 'Union'),
('VAUGHAN MC STATION', 'Vaughan Metropolitan Centre'),
('VICTORIA PARK STATION', 'Victoria Park'),
('WARDEN STATION', 'Warden'),
('WELLESLEY STATION', 'Wellesley'),
('WILSON STATION', 'Wilson'),
('WOODBINE STATION', 'Woodbine'),
('YONGE BD STATION', 'Bloor-Yonge'),
('YORK MILLS STATION', 'York Mills'),
('YORK UNIVERSITY STATIO', 'York University'),
('YORKDALE STATION', 'Yorkdale');

-- Check 1: expect 74 raw names and 70 clean stations
SELECT COUNT(*) AS raw_names, COUNT(DISTINCT clean_name) AS clean_stations
FROM dbo.map_station;

-- Check 2: how much of the data the map covers.
-- Totals across both groups must stay 26467 events and 74274 minutes.
SELECT CASE WHEN m.clean_name IS NULL THEN 'Other' ELSE 'Mapped' END AS grp,
       COUNT(*)         AS event,
       SUM(f.Min_Delay) AS totaldelay
FROM dbo.[ttc-subway-delay-data-2024] AS f
LEFT JOIN dbo.map_station AS m
       ON f.Station = m.raw_name
GROUP BY CASE WHEN m.clean_name IS NULL THEN 'Other' ELSE 'Mapped' END;
