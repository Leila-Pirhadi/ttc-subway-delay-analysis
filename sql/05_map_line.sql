USE TTC_Delays;

-- Re-runnable: drop the map table if it already exists
DROP TABLE IF EXISTS dbo.map_line;

-- Mapping table for the Line column: one row per raw value found in the data.
-- NULL is not listed here; it becomes 'Unknown' with ISNULL in the queries below.
CREATE TABLE dbo.map_line (
    raw_line   VARCHAR(100) NOT NULL PRIMARY KEY,  -- exactly as it appears in the raw data
    clean_line VARCHAR(30)  NOT NULL               -- the value we report in the analysis
);

INSERT INTO dbo.map_line (raw_line, clean_line) VALUES
-- valid values
('YU', 'YU'),
('BD', 'BD'),
('SHP', 'SHP'),
('SRT', 'SRT'),
-- spelling variants of one line
('YUS', 'YU'),
('LINE 1', 'YU'),
('SHEP', 'SHP'),
('BLOOR DANFORTH', 'BD'),
-- combinations of two or three lines (all have 0 delay minutes)
('BD/ YUS', 'Multiple lines'),
('YU/ BD', 'Multiple lines'),
('YUS/BD', 'Multiple lines'),
('YU/BD/SHP', 'Multiple lines'),
('BD/YU', 'Multiple lines'),
('YU/BD', 'Multiple lines'),
('YU & BD', 'Multiple lines'),
('YU / BD', 'Multiple lines'),
('BD / YU', 'Multiple lines'),
('BD/ YU', 'Multiple lines'),
('ONGE-UNIVERSITY AND BL', 'Multiple lines'),  -- looks like a truncated "Yonge-University and Bloor-Danforth"
-- text that is not a line
('20 CLIFFSIDE', 'Unknown'),
('109 RANEE', 'Unknown'),
('TRACK LEVEL ACTIVITY', 'Unknown');

-- Check 1: expect 22 raw values and 6 clean values
SELECT COUNT(*) AS raw_values, COUNT(DISTINCT clean_line) AS clean_values
FROM dbo.map_line;

-- Check 2: events and minutes per clean line.
-- Totals must stay 26467 events and 74274 minutes.
SELECT ISNULL(m.clean_line, 'Unknown') AS line_clean,
       COUNT(*)         AS event,
       SUM(f.Min_Delay) AS totaldelay
FROM dbo.[ttc-subway-delay-data-2024] AS f
LEFT JOIN dbo.map_line AS m
       ON f.Line = m.raw_line
GROUP BY ISNULL(m.clean_line, 'Unknown')
ORDER BY totaldelay DESC;
