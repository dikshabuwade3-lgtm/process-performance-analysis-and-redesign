-- Purpose: Measure how often documents are missing, and the extra time and work.
-- Reads:   analytics.application_summary

-- name: first_time_complete
-- One row in total: files returned, files never flagged incomplete, and requests for missing documents
SELECT
    COUNT(*)                                                                   AS files_returned,
    COUNT(*) FILTER (WHERE incomplete_count = 0)                               AS never_flagged_incomplete,
    ROUND(100.0 * COUNT(*) FILTER (WHERE incomplete_count = 0) / COUNT(*), 1)  AS never_flagged_pct,
    SUM(incomplete_count)                                                      AS requests_for_missing_documents,
    ROUND(100.0 * COUNT(*) FILTER (WHERE incomplete_count >= 2) / COUNT(*), 1) AS flagged_twice_or_more_pct
FROM analytics.application_summary
WHERE documents_received_at IS NOT NULL;

-- name: complete_files_by_day_35
-- One row in total: share of all applications with an offer that return a complete file within 35 days
WITH offers_sent AS (
    SELECT COALESCE(days_to_documents <= 35, FALSE) AND incomplete_count = 0 AS is_complete
    FROM analytics.application_summary
    WHERE offer_sent_at IS NOT NULL
)

SELECT
    COUNT(*)                                                         AS applications_with_offer,
    COUNT(*) FILTER (WHERE is_complete)                              AS complete_files,
    ROUND(100.0 * COUNT(*) FILTER (WHERE is_complete) / COUNT(*), 1) AS complete_files_pct
FROM offers_sent;

-- name: never_flagged_by_outcome
-- One row per outcome: returned files and share never flagged incomplete
SELECT
    outcome,
    COUNT(*)                                                                  AS files_returned,
    COUNT(*) FILTER (WHERE incomplete_count = 0)                              AS never_flagged_incomplete,
    ROUND(100.0 * COUNT(*) FILTER (WHERE incomplete_count = 0) / COUNT(*), 1) AS never_flagged_pct
FROM analytics.application_summary
WHERE documents_received_at IS NOT NULL
GROUP BY outcome
ORDER BY files_returned DESC;

-- name: cost_of_missing_documents
-- One row per number of requests for missing documents, loans that go ahead: total days and staff minutes
WITH loans AS (
    SELECT
        LEAST(incomplete_count, 3) AS request_count,
        days_total,
        staff_minutes
    FROM analytics.application_summary
    WHERE outcome = 'Went ahead'
)

SELECT
    CASE WHEN request_count = 3 THEN '3 or more' ELSE request_count::TEXT END     AS requests,
    COUNT(*)                                                                      AS loans,
    ROUND(AVG(days_total), 1)                                                     AS average_days,
    ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY days_total)::NUMERIC, 1)    AS median_days,
    ROUND(AVG(staff_minutes), 1)                                                  AS average_staff_minutes,
    ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY staff_minutes)::NUMERIC, 1) AS median_staff_minutes
FROM loans
GROUP BY request_count
ORDER BY request_count;

-- name: result_by_missing_documents
-- One row per number of requests for missing documents: returned files and outcomes in percent
SELECT
    CASE WHEN incomplete_count >= 3 THEN '3 or more' ELSE incomplete_count::TEXT END AS requests,
    COUNT(*)                                                                         AS files,
    ROUND(100.0 * COUNT(*) FILTER (WHERE outcome = 'Went ahead') / COUNT(*), 1)      AS went_ahead_pct,
    ROUND(100.0 * COUNT(*) FILTER (WHERE outcome = 'Refused by bank') / COUNT(*), 1) AS refused_pct,
    ROUND(100.0 * COUNT(*) FILTER (WHERE outcome = 'Cancelled') / COUNT(*), 1)       AS cancelled_pct
FROM analytics.application_summary
WHERE
    documents_received_at IS NOT NULL
    AND outcome <> 'Still open'
GROUP BY requests
ORDER BY requests;

-- name: missing_documents_by_goal
-- One row per loan goal: returned files, share flagged incomplete and requests per file. Small groups are left out
SELECT
    loan_goal,
    COUNT(*)                                                                  AS files,
    ROUND(100.0 * COUNT(*) FILTER (WHERE incomplete_count > 0) / COUNT(*), 1) AS flagged_incomplete_pct,
    ROUND(AVG(incomplete_count), 2)                                           AS requests_per_file
FROM analytics.application_summary
WHERE documents_received_at IS NOT NULL
GROUP BY loan_goal
HAVING COUNT(*) >= 200
ORDER BY flagged_incomplete_pct DESC;
