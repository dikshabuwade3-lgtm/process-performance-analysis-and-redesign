-- Purpose: Report the process KPIs per month. The view can be used again when new data is loaded.
-- Reads:   analytics.application_summary, analytics.follow_ups
-- Creates: analytics.monthly_kpis

DROP VIEW IF EXISTS analytics.monthly_kpis;

-- monthly_kpis: one row per month of application
CREATE VIEW analytics.monthly_kpis AS
WITH applications_by_month AS (
    SELECT
        TO_CHAR(s.created_at, 'YYYY-MM')                  AS month,
        s.outcome,
        s.is_cancelled_no_documents,
        s.documents_received_at IS NOT NULL               AS has_documents,
        s.incomplete_count,
        s.days_total,
        s.staff_minutes,
        s.outcome <> 'Still open' AND s.days_waiting > 10 AS is_waiting_day_10,
        s.outcome <> 'Still open' AND s.days_waiting > 14 AS is_waiting_day_14,
        EXISTS(
            SELECT 1 FROM analytics.follow_ups AS f
            WHERE
                f.application_id = s.application_id
                AND f.days_after_offer BETWEEN 10 AND 21
        )                                                 AS has_late_follow_up
    FROM analytics.application_summary AS s
),

monthly_totals AS (
    SELECT
        month,
        COUNT(*)                                                                                      AS applications,
        COUNT(*) FILTER (WHERE outcome = 'Went ahead')                                                AS loans,
        COUNT(*) FILTER (WHERE outcome = 'Cancelled')                                                 AS cancelled,
        COUNT(*) FILTER (WHERE outcome = 'Refused by bank')                                           AS refused,
        COUNT(*) FILTER (WHERE outcome = 'Still open')                                                AS still_open,
        COUNT(*) FILTER (WHERE is_cancelled_no_documents)
            AS cancelled_no_documents,
        AVG(days_total) FILTER (WHERE outcome = 'Went ahead')                                         AS average_days,
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY days_total) FILTER (WHERE outcome = 'Went ahead') AS median_days,
        COUNT(*) FILTER (WHERE has_documents)                                                         AS files_returned,
        COUNT(*) FILTER (WHERE has_documents AND incomplete_count = 0)
            AS files_never_flagged,
        COUNT(*) FILTER (WHERE is_waiting_day_10)                                                     AS waiting_day_10,
        COUNT(*) FILTER (WHERE is_waiting_day_10 AND has_documents)
            AS returned_after_day_10,
        COUNT(*) FILTER (WHERE is_waiting_day_14)                                                     AS waiting_day_14,
        COUNT(*) FILTER (WHERE is_waiting_day_14 AND has_late_follow_up)
            AS with_late_follow_up,
        SUM(staff_minutes) / 60                                                                       AS staff_hours
    FROM applications_by_month
    GROUP BY month
)

SELECT
    month,
    applications,
    loans,
    cancelled,
    refused,
    still_open,
    ROUND(100.0 * loans / applications, 1)                              AS went_ahead_pct,
    ROUND(100.0 * cancelled / applications, 1)                          AS cancelled_pct,
    ROUND(100.0 * refused / applications, 1)                            AS refused_pct,
    ROUND(100.0 * cancelled_no_documents / applications, 1)             AS cancelled_no_documents_pct,
    ROUND(average_days, 1)                                              AS average_days_to_loan,
    ROUND(median_days::NUMERIC, 1)                                      AS median_days_to_loan,
    files_returned,
    ROUND(100.0 * files_never_flagged / NULLIF(files_returned, 0), 1)   AS files_never_flagged_pct,
    waiting_day_10,
    ROUND(100.0 * returned_after_day_10 / NULLIF(waiting_day_10, 0), 1) AS returned_after_day_10_pct,
    waiting_day_14,
    ROUND(100.0 * with_late_follow_up / NULLIF(waiting_day_14, 0), 1)   AS follow_up_day_10_to_21_pct,
    ROUND(staff_hours, 0)                                               AS staff_hours
FROM monthly_totals;

-- name: monthly_kpis
-- One row per month of application: all KPIs
SELECT
    month,
    applications,
    loans,
    cancelled,
    refused,
    still_open,
    went_ahead_pct,
    cancelled_pct,
    refused_pct,
    cancelled_no_documents_pct,
    average_days_to_loan,
    median_days_to_loan,
    files_returned,
    files_never_flagged_pct,
    waiting_day_10,
    returned_after_day_10_pct,
    waiting_day_14,
    follow_up_day_10_to_21_pct,
    staff_hours
FROM analytics.monthly_kpis
ORDER BY month;

-- name: monthly_kpi_checks
-- One row per total: the months added together and the same total in application_summary
WITH view_totals AS (
    SELECT SUM(applications) AS applications, SUM(loans) AS loans, SUM(files_returned) AS files_returned
    FROM analytics.monthly_kpis
),

table_totals AS (
    SELECT
        COUNT(*)                                       AS applications,
        COUNT(*) FILTER (WHERE outcome = 'Went ahead') AS loans,
        COUNT(documents_received_at)                   AS files_returned
    FROM analytics.application_summary
)

SELECT
    m.check_id,
    m.measure,
    m.kpi_total::INTEGER                                             AS kpi_total,
    m.table_total::INTEGER                                           AS table_total,
    CASE WHEN m.kpi_total = m.table_total THEN 'OK' ELSE 'CHECK' END AS status
FROM view_totals AS v
CROSS JOIN table_totals AS t
CROSS JOIN
    LATERAL (
        VALUES
            (1, 'Applications', v.applications, t.applications),
            (2, 'Loans', v.loans, t.loans),
            (3, 'Files returned', v.files_returned, t.files_returned)
    ) AS m (check_id, measure, kpi_total, table_total)
ORDER BY m.check_id;
