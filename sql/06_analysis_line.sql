/* Analysis: delay by line (raw and cleaned with map_line)
   Database: TTC_Delays | Raw table: dbo.[ttc-subway-delay-data-2024] (never modified)
   Each query is independent: select it, then press F5. */

USE TTC_Delays;
GO

/* ---------- 5. Question: which LINE? ---------- */
-- raw values (shows the messy spellings)
SELECT Line,
       COUNT(*)       AS event,
       SUM(Min_Delay) AS totaldelay,
       CAST(SUM(Min_Delay) * 100.0
            / (SELECT SUM(Min_Delay) FROM dbo.[ttc-subway-delay-data-2024])
            AS DECIMAL(5,1)) AS perc
FROM dbo.[ttc-subway-delay-data-2024]
GROUP BY Line
ORDER BY totaldelay DESC;

-- cleaned values (needs dbo.map_line, see map_line.sql)
-- expected: YU 14150 / 42378, BD 10991 / 29168, SHP 891 / 2671,
--           Unknown 47 / 57, Multiple lines 386 / 0, SRT 2 / 0
SELECT ISNULL(m.clean_line, 'Unknown') AS line_clean,
       COUNT(*)         AS event,
       SUM(f.Min_Delay) AS totaldelay
FROM dbo.[ttc-subway-delay-data-2024] AS f
LEFT JOIN dbo.map_line AS m
       ON f.Line = m.raw_line
GROUP BY ISNULL(m.clean_line, 'Unknown')
ORDER BY totaldelay DESC;
