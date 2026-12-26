-- Purpose: Show where the time goes for loans that go ahead.
-- Reads:   analytics.application_summary, analytics.stage_times

-- name: time_by_stage
-- One row per stage: average and median days per loan. A loan that skips a stage counts as 0 days
WITH stages (stage_order, stage, waiting_for) AS (
    VALUES
        (1, 'Prepare the offer', 'Bank'),
        (2, 'Wait for documents', 'Customer'),
        (3, 'Check documents', 'Bank'),
        (4, 'Wait for missing documents', 'Customer')
),

loan_days AS (
    SELECT
        g.stage_order, g.stage, g.waiting_for,
        COALESCE(t.days, 0) AS days
    FROM analytics.application_summary AS s
    CROSS JOIN stages AS g
    LEFT JOIN analytics.stage_times AS t
        ON s.application_id = t.application_id AND g.stage_order = t.stage_order
    WHERE s.outcome = 'Went ahead'
)

SELECT
    stage_order,
    stage,
    waiting_for,
    ROUND(AVG(days), 2)                                                  AS average_days_per_loan,
    ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY days)::NUMERIC, 2) AS median_days_per_loan,
    ROUND(100.0 * SUM(days) / SUM(SUM(days)) OVER (), 1)                 AS share_of_time_pct
FROM loan_days
GROUP BY stage_order, stage, waiting_for
ORDER BY stage_order;

-- name: time_by_owner
-- One row per side, customer or bank: average and median days of waiting per loan
WITH loan_days AS (
    SELECT s.application_id, t.waiting_for, SUM(t.days) AS days
    FROM analytics.application_summary AS s
    INNER JOIN analytics.stage_times AS t ON s.application_id = t.application_id
    WHERE s.outcome = 'Went ahead'
    GROUP BY s.application_id, t.waiting_for
)

SELECT
    waiting_for,
    CASE
        WHEN waiting_for = 'Customer' THEN 'True share may be lower'
        ELSE 'True share may be higher'
    END                                                                  AS reading,
    ROUND(AVG(days), 1)                                                  AS average_days_per_loan,
    ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY days)::NUMERIC, 1) AS median_days_per_loan,
    ROUND(100.0 * SUM(days) / SUM(SUM(days)) OVER (), 1)                 AS share_of_time_pct
FROM loan_days
GROUP BY waiting_for
ORDER BY waiting_for;

-- name: loan_time_distribution
-- One row per group of total days: loans and share
SELECT
    CASE
        WHEN days_total <= 7 THEN '1. Up to 7 days'
        WHEN days_total <= 14 THEN '2. 8 to 14 days'
        WHEN days_total <= 21 THEN '3. 15 to 21 days'
        WHEN days_total <= 30 THEN '4. 22 to 30 days'
        ELSE '5. More than 30 days'
    END                                                AS total_time,
    COUNT(*)                                           AS loans,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS share_pct
FROM analytics.application_summary
WHERE outcome = 'Went ahead'
GROUP BY total_time
ORDER BY total_time;
