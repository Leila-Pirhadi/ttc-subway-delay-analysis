/* Analysis: delay by day of week
   Database: TTC_Delays | Raw table: dbo.[ttc-subway-delay-data-2024] (never modified)
   Each query is independent: select it, then press F5. */

USE TTC_Delays;
GO

/* ---------- 2. Question: which DAY? ---------- */
SELECT [Day],
       COUNT(*)       AS event,
       SUM(Min_Delay) AS totaldelay,
       CAST(SUM(Min_Delay) * 100.0
            / (SELECT SUM(Min_Delay) FROM dbo.[ttc-subway-delay-data-2024])
            AS DECIMAL(5,1)) AS perc
FROM dbo.[ttc-subway-delay-data-2024]
GROUP BY [Day]
ORDER BY totaldelay DESC;
