-- Purpose: Show how much staff time the process uses, and where.
-- Reads:   analytics.application_summary, analytics.work_sessions

-- name: staff_time_by_work_item
-- One row per work item: applications, staff hours and share. Small items are left out
SELECT
    work_item,
    COUNT(DISTINCT application_id)                             AS applications,
    ROUND(SUM(seconds) / 3600, 0)                              AS hours,
    ROUND(100.0 * SUM(seconds) / SUM(SUM(seconds)) OVER (), 1) AS share_pct
FROM analytics.work_sessions
GROUP BY work_item
HAVING SUM(seconds) / 3600 >= 50
ORDER BY hours DESC;

-- name: staff_time_by_outcome
-- One row per outcome: staff hours, and average and median minutes per application
SELECT
    outcome,
    COUNT(*)                                                                      AS applications,
    ROUND(SUM(staff_minutes) / 60, 0)                                             AS hours,
    ROUND(AVG(staff_minutes), 1)                                                  AS average_minutes,
    ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY staff_minutes)::NUMERIC, 1) AS median_minutes
FROM analytics.application_summary
WHERE staff_minutes IS NOT NULL
GROUP BY outcome
ORDER BY hours DESC;
