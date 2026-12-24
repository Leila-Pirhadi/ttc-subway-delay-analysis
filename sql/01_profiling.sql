/* Profiling: what exists in the database and data quality checks
   Database: TTC_Delays | Raw table: dbo.[ttc-subway-delay-data-2024] (never modified)
   Each query is independent: select it, then press F5. */

USE TTC_Delays;
GO

/* ---------- 0. What exists in the database? ---------- */
SELECT name, create_date FROM sys.tables ORDER BY create_date;

SELECT COUNT(*) AS raw_rows       FROM dbo.[ttc-subway-delay-data-2024];   -- expect 26467
SELECT COUNT(*) AS delay_code_rows FROM dbo.stg_delay_codes;


/* ---------- 1. Data profiling ---------- */
SELECT
    COUNT(*)                                          AS total_rows,
    SUM(CASE WHEN Line IS NULL THEN 1 ELSE 0 END)     AS null_line,
    SUM(CASE WHEN Min_Delay = 0 THEN 1 ELSE 0 END)    AS zero_delay,
    MIN(Min_Delay)                                    AS min_delay,
    MAX(Min_Delay)                                    AS max_delay,
    MIN([Date])                                       AS first_date,
    MAX([Date])                                       AS last_date
FROM dbo.[ttc-subway-delay-data-2024];

-- the rows without Line
SELECT * FROM dbo.[ttc-subway-delay-data-2024] WHERE Line IS NULL;

SELECT Min_Delay, COUNT(*) AS row_count
FROM dbo.[ttc-subway-delay-data-2024]
WHERE Line IS NULL
GROUP BY Min_Delay;
