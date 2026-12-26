-- Purpose: Export the tables for the Power BI data model.
-- Reads:   analytics.application_summary, analytics.stage_times, raw.offers

-- name: applications
-- One row per application. The key is the number in the application ID
SELECT
    SUBSTR(application_id, 13)::INTEGER          AS application_key,
    application_type,
    loan_goal,
    channel,
    requested_amount,
    created_at::DATE                             AS application_date,
    offer_sent_at::DATE                          AS offer_date,
    ended_at::DATE                               AS end_date,
    outcome,
    cancelled_by_system::INTEGER                 AS cancelled_by_system,
    (offer_sent_at IS NOT NULL)::INTEGER         AS offer_sent,
    (documents_received_at IS NOT NULL)::INTEGER AS documents_returned,
    incomplete_count,
    follow_up_count,
    offers_made,
    ROUND(days_total, 2)                         AS days_total,
    ROUND(days_to_offer, 2)                      AS days_to_offer,
    ROUND(days_to_documents, 2)                  AS days_to_documents,
    ROUND(COALESCE(staff_minutes, 0), 1)         AS staff_minutes
FROM analytics.application_summary
ORDER BY application_key;

-- name: stage_times
-- One row per application and stage
SELECT
    SUBSTR(application_id, 13)::INTEGER AS application_key,
    stage_order,
    stage,
    waiting_for,
    ROUND(days, 3)                      AS days
FROM analytics.stage_times
WHERE days IS NOT NULL
ORDER BY application_key, stage_order;

-- name: offers
-- One row per offer
SELECT
    SUBSTR(o.offer_id, 7)::INTEGER                                 AS offer_key,
    SUBSTR(o.application_id, 13)::INTEGER                          AS application_key,
    o.created_at::DATE                                             AS offer_created_date,
    o.offered_amount,
    o.monthly_payment,
    o.number_of_payments,
    o.monthly_payment * o.number_of_payments - o.offered_amount    AS total_interest,
    (o.offer_id IS NOT DISTINCT FROM s.accepted_offer_id)::INTEGER AS is_accepted
FROM raw.offers AS o
INNER JOIN analytics.application_summary AS s ON o.application_id = s.application_id
ORDER BY offer_key;

-- name: expected_values
-- One row per measure: the value that Power BI must show with no filters selected
WITH application_values AS (
    SELECT
        COUNT(*)                                                                AS applications,
        COUNT(*) FILTER (WHERE outcome = 'Went ahead')                          AS loans,
        COUNT(*) FILTER (WHERE outcome = 'Cancelled')                           AS cancelled,
        COUNT(*) FILTER (WHERE outcome = 'Refused by bank')                     AS refused,
        COUNT(*) FILTER (WHERE is_cancelled_no_documents)                       AS cancelled_no_documents,
        COUNT(offer_sent_at)                                                    AS offers_sent,
        COUNT(documents_received_at)                                            AS documents_returned,
        COUNT(documents_received_at) FILTER (WHERE incomplete_count = 0)        AS never_flagged,
        SUM(staff_minutes) / 60                                                 AS staff_hours,
        AVG(COALESCE(staff_minutes, 0))                                         AS average_minutes,
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY COALESCE(staff_minutes, 0)) AS median_minutes
    FROM analytics.application_summary
),

loan_days AS (
    SELECT
        s.application_id,
        s.days_total,
        SUM(t.days)                                           AS stage_days,
        SUM(t.days) FILTER (WHERE t.waiting_for = 'Customer') AS customer_days
    FROM analytics.application_summary AS s
    INNER JOIN analytics.stage_times AS t ON s.application_id = t.application_id
    WHERE s.outcome = 'Went ahead'
    GROUP BY s.application_id
),

loan_values AS (
    SELECT
        AVG(days_total)                                            AS average_days,
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY days_total)    AS median_days,
        AVG(stage_days)                                            AS average_stage_days,
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY stage_days)    AS median_stage_days,
        AVG(customer_days)                                         AS average_customer_days,
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY customer_days) AS median_customer_days
    FROM loan_days
),

lent AS (
    SELECT SUM(o.offered_amount) / 1000000 AS amount_eur_m
    FROM analytics.application_summary AS s
    INNER JOIN raw.offers AS o ON s.accepted_offer_id = o.offer_id
)

SELECT
    m.measure,
    ROUND(m.expected_value::NUMERIC, m.decimals) AS expected_value
FROM application_values AS a
CROSS JOIN loan_values AS l
CROSS JOIN lent AS e
CROSS JOIN
    LATERAL (
        VALUES
            (1, 'Applications', a.applications, 0),
            (2, 'Loans went ahead', a.loans, 0),
            (3, 'Went ahead %', 100.0 * a.loans / a.applications, 1),
            (4, 'Cancelled', a.cancelled, 0),
            (5, 'Cancelled %', 100.0 * a.cancelled / a.applications, 1),
            (6, 'Refused by the bank', a.refused, 0),
            (7, 'Refused by the bank %', 100.0 * a.refused / a.applications, 1),
            (8, 'Cancelled after offer with no documents', a.cancelled_no_documents, 0),
            -- Applications with at least one offer sent, not single offers
            (9, 'Offers sent', a.offers_sent, 0),
            (10, 'Documents returned', a.documents_returned, 0),
            (11, 'Document return %', 100.0 * a.documents_returned / a.offers_sent, 1),
            (12, 'Files never flagged incomplete %', 100.0 * a.never_flagged / a.documents_returned, 1),
            (13, 'Average days to loan', l.average_days, 1),
            (14, 'Median days to loan', l.median_days, 1),
            (15, 'Average days per loan by stage, no filter', l.average_stage_days, 1),
            (16, 'Median days per loan by stage, no filter', l.median_stage_days, 1),
            (17, 'Average days waiting for customer (upper limit)', l.average_customer_days, 1),
            (18, 'Median days waiting for customer (upper limit)', l.median_customer_days, 1),
            (19, 'Staff hours', a.staff_hours, 0),
            (20, 'Average staff minutes per application', a.average_minutes, 1),
            (21, 'Median staff minutes per application', a.median_minutes, 1),
            (22, 'Amount lent EUR m', e.amount_eur_m, 1)
    ) AS m (measure_order, measure, expected_value, decimals)
ORDER BY m.measure_order;
