-- Purpose: Show where applications stop before they become loans.
-- Reads:   analytics.application_summary

-- name: outcomes
-- One row per outcome: applications, share, and average and median days
SELECT
    outcome,
    COUNT(*)                                                                   AS applications,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)                         AS share_pct,
    ROUND(AVG(days_total), 1)                                                  AS average_days,
    ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY days_total)::NUMERIC, 1) AS median_days
FROM analytics.application_summary
GROUP BY outcome
ORDER BY applications DESC;

-- name: funnel
-- One row per stage: applications that reach it, and the outcome of those that stop before it
WITH furthest AS (
    SELECT
        outcome,
        CASE
            WHEN outcome = 'Went ahead' THEN 4
            WHEN documents_received_at IS NOT NULL THEN 3
            WHEN offer_sent_at IS NOT NULL THEN 2
            ELSE 1
        END AS last_stage
    FROM analytics.application_summary
),

stages (stage_order, stage) AS (
    VALUES (1, 'Application received'), (2, 'Offer sent'), (3, 'Documents returned'), (4, 'Loan goes ahead')
)

SELECT
    s.stage_order,
    s.stage,
    COUNT(*) FILTER (WHERE f.last_stage >= s.stage_order)                                      AS applications,
    ROUND(100.0 * COUNT(*) FILTER (WHERE f.last_stage >= s.stage_order) / COUNT(*), 1)         AS pct_of_received,
    COUNT(*) FILTER (WHERE f.last_stage = s.stage_order - 1 AND f.outcome = 'Cancelled')
        AS cancelled_before_stage,
    COUNT(*) FILTER (WHERE f.last_stage = s.stage_order - 1 AND f.outcome = 'Refused by bank') AS refused_before_stage,
    COUNT(*) FILTER (WHERE f.last_stage = s.stage_order - 1 AND f.outcome = 'Still open')
        AS still_open_before_stage
FROM stages AS s
CROSS JOIN furthest AS f
GROUP BY s.stage_order, s.stage
ORDER BY s.stage_order;

-- name: cancelled_and_refused
-- One row per outcome and last stage reached: applications, and whether the system or staff recorded it
SELECT
    outcome,
    CASE
        WHEN offer_sent_at IS NULL THEN '1. Before an offer'
        WHEN documents_received_at IS NULL THEN '2. After an offer, no documents returned'
        ELSE '3. After documents were returned'
    END                                                                    AS last_stage,
    COUNT(*)                                                               AS applications,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY outcome), 1) AS share_of_outcome_pct,
    COUNT(*) FILTER (WHERE cancelled_by_system)                            AS recorded_by_system,
    COUNT(*) FILTER (WHERE NOT cancelled_by_system)                        AS recorded_by_staff
FROM analytics.application_summary
WHERE outcome IN ('Cancelled', 'Refused by bank')
GROUP BY outcome, last_stage
ORDER BY outcome, last_stage;

-- name: outcome_by_segment
-- One row per channel, application type and loan goal: outcomes in percent. Small groups are left out
SELECT
    g.segment_type,
    g.segment,
    COUNT(*)                                                                           AS applications,
    ROUND(100.0 * COUNT(*) FILTER (WHERE s.outcome = 'Went ahead') / COUNT(*), 1)      AS went_ahead_pct,
    ROUND(100.0 * COUNT(*) FILTER (WHERE s.outcome = 'Cancelled') / COUNT(*), 1)       AS cancelled_pct,
    ROUND(100.0 * COUNT(*) FILTER (WHERE s.is_cancelled_no_documents) / COUNT(*), 1)
        AS cancelled_after_offer_no_documents_pct,
    ROUND(100.0 * COUNT(*) FILTER (WHERE s.outcome = 'Refused by bank') / COUNT(*), 1) AS refused_pct
FROM analytics.application_summary AS s
CROSS JOIN
    LATERAL (
        VALUES
            ('Channel', s.channel),
            ('Application type', s.application_type),
            ('Loan goal', s.loan_goal)
    ) AS g (segment_type, segment)
GROUP BY g.segment_type, g.segment
HAVING COUNT(*) >= 100
ORDER BY g.segment_type, applications DESC;

-- name: channel_new_credit_only
-- One row per channel, new credit only: share cancelled after an offer with no documents returned
SELECT
    channel,
    COUNT(*) AS applications,
    ROUND(100.0 * COUNT(*) FILTER (WHERE is_cancelled_no_documents) / COUNT(*), 1)
        AS cancelled_after_offer_no_documents_pct
FROM analytics.application_summary
WHERE application_type = 'New credit'
GROUP BY channel
ORDER BY channel;

-- name: monthly_results
-- One row per month of application: volume, outcomes in percent, and days to loan
SELECT
    TO_CHAR(created_at, 'YYYY-MM')                                                   AS month,
    COUNT(*)                                                                         AS applications,
    ROUND(100.0 * COUNT(*) FILTER (WHERE outcome = 'Went ahead') / COUNT(*), 1)      AS went_ahead_pct,
    ROUND(100.0 * COUNT(*) FILTER (WHERE outcome = 'Cancelled') / COUNT(*), 1)       AS cancelled_pct,
    ROUND(100.0 * COUNT(*) FILTER (WHERE outcome = 'Refused by bank') / COUNT(*), 1) AS refused_pct,
    ROUND(AVG(days_total) FILTER (WHERE outcome = 'Went ahead'), 1)                  AS average_days_went_ahead,
    ROUND((
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY days_total) FILTER (WHERE outcome = 'Went ahead')
    )::NUMERIC, 1)                                                                   AS median_days_went_ahead
FROM analytics.application_summary
GROUP BY month
ORDER BY month;
