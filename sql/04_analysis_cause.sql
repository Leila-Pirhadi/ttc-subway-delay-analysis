/* Analysis: delay by cause (Code), joined to stg_delay_codes
   Database: TTC_Delays | Raw table: dbo.[ttc-subway-delay-data-2024] (never modified)
   Each query is independent: select it, then press F5. */

USE TTC_Delays;
GO

/* ---------- 4. Question: which CAUSE (Code)? ---------- */
-- codes in the data that are missing from the delay-codes file (expect PUTO and XXXXX)
SELECT f.Code,
       COUNT(*)         AS event,
       SUM(f.Min_Delay) AS totaldelay
FROM dbo.[ttc-subway-delay-data-2024] AS f
LEFT JOIN dbo.stg_delay_codes AS d
       ON f.Code = d.code
WHERE d.code IS NULL
GROUP BY f.Code
ORDER BY totaldelay DESC;

-- top causes with description (LEFT JOIN keeps unmatched codes)
SELECT TOP 10 f.Code,
       d.description,
       COUNT(*)         AS event,
       SUM(f.Min_Delay) AS totaldelay,
       CAST(SUM(f.Min_Delay) * 100.0
            / (SELECT SUM(Min_Delay) FROM dbo.[ttc-subway-delay-data-2024])
            AS DECIMAL(5,1)) AS perc
FROM dbo.[ttc-subway-delay-data-2024] AS f
LEFT JOIN dbo.stg_delay_codes AS d
       ON f.Code = d.code
GROUP BY f.Code, d.description
ORDER BY totaldelay DESC;
