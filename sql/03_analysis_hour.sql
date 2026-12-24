/* Analysis: delay by hour of day
   Database: TTC_Delays | Raw table: dbo.[ttc-subway-delay-data-2024] (never modified)
   Each query is independent: select it, then press F5. */

USE TTC_Delays;
GO

/* ---------- 3. Question: which HOUR? ---------- */
SELECT DATEPART(HOUR, [Time]) AS hofday,
       COUNT(*)               AS event,
       SUM(Min_Delay)         AS totaldelay,
       ROUND(SUM(Min_Delay) * 100.0
             / (SELECT SUM(Min_Delay) FROM dbo.[ttc-subway-delay-data-2024]), 1) AS perc
FROM dbo.[ttc-subway-delay-data-2024]
GROUP BY DATEPART(HOUR, [Time])
ORDER BY totaldelay DESC;
