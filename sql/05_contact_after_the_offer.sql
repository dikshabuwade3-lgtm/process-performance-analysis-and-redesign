-- Purpose: Show what happens between the offer and the return of documents.
-- Reads:   analytics.application_summary, analytics.follow_ups, raw.offers, raw.process_steps, raw.staff

-- name: customers_waiting_by_day
-- One row per day after the offer: customers who have not returned documents, and how many later get a loan
WITH offers_sent AS (
    SELECT days_waiting, outcome
    FROM analytics.application_summary
    WHERE
        offer_sent_at IS NOT NULL
        AND outcome <> 'Still open'
)

SELECT
    d.day,
    COUNT(*)                                                                      AS customers_waiting,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM offers_sent), 1)               AS pct_waiting,
    ROUND(100.0 * COUNT(*) FILTER (WHERE o.outcome = 'Went ahead') / COUNT(*), 1) AS pct_that_later_went_ahead
FROM GENERATE_SERIES(0, 35) AS d (day)
INNER JOIN offers_sent AS o ON d.day < o.days_waiting
GROUP BY d.day
ORDER BY d.day;

-- name: follow_ups_by_day
-- One row per day after the offer: number of follow-ups
SELECT
    FLOOR(f.days_after_offer)::INTEGER AS day,
    COUNT(*)                           AS follow_ups
FROM analytics.follow_ups AS f
INNER JOIN analytics.application_summary AS s ON f.application_id = s.application_id
WHERE
    s.outcome <> 'Still open'
    AND f.days_after_offer < 36
GROUP BY day
ORDER BY day;

-- name: follow_ups_before_cancellation
-- One row per number of follow-ups, for customers cancelled with no documents: customers and day of the last follow-up
WITH cancelled AS (
    SELECT
        LEAST(follow_up_count, 3)                            AS records,
        analytics.to_days(last_follow_up_at - offer_sent_at) AS last_day
    FROM analytics.application_summary
    WHERE is_cancelled_no_documents
)

SELECT
    CASE WHEN records = 3 THEN '3 or more' ELSE records::TEXT END            AS follow_up_records,
    COUNT(*)                                                                 AS customers,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)                       AS share_pct,
    ROUND(AVG(last_day), 1)                                                  AS average_day_of_last_record,
    ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY last_day)::NUMERIC, 1) AS median_day_of_last_record
FROM cancelled
GROUP BY records
ORDER BY records;

-- name: contact_gap
-- One row in total, for customers closed by the system with no documents: days from the last follow-up to the end
WITH closed AS (
    SELECT
        follow_up_count,
        analytics.to_days(last_follow_up_at - offer_sent_at) AS last_day,
        analytics.to_days(ended_at - last_follow_up_at)      AS gap_days,
        days_waiting                                         AS days_open,
        analytics.to_days(ended_at - last_offer_sent_at)     AS days_since_last_offer
    FROM analytics.application_summary
    WHERE
        is_cancelled_no_documents
        AND cancelled_by_system
)

SELECT
    COUNT(*)                                                                 AS customers,
    COUNT(*) FILTER (WHERE follow_up_count = 0)                              AS no_follow_up_record,
    ROUND(AVG(last_day), 1)                                                  AS average_day_of_last_record,
    ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY last_day)::NUMERIC, 1) AS median_day_of_last_record,
    ROUND(AVG(gap_days), 1)                                                  AS average_days_without_record,
    ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY gap_days)::NUMERIC, 1) AS median_days_without_record,
    COUNT(*) FILTER (WHERE days_open BETWEEN 29.9 AND 31)                    AS closed_on_day_30,
    COUNT(*) FILTER (WHERE days_since_last_offer BETWEEN 29.9 AND 31)        AS closed_30_days_after_last_offer
FROM closed;

-- name: follow_up_rule_test
-- One row per tested limit: the main follow-up results with a different minimum number of minutes after the offer
WITH rules (rule_minutes) AS (
    VALUES (15), (30), (60)
),

-- All staff records on an open offer, without a minimum time
records AS (
    SELECT
        s.application_id,
        analytics.to_days(p.step_time - s.offer_sent_at) AS day
    FROM analytics.application_summary AS s
    INNER JOIN raw.process_steps AS p ON s.application_id = p.application_id
    INNER JOIN raw.staff AS u ON p.staff_id = u.staff_id
    WHERE
        s.outcome <> 'Still open'
        AND p.step_name = 'W_Call after offers'
        AND p.step_event IN ('start', 'resume')
        AND NOT u.is_system
        AND p.step_time >= s.offer_sent_at
        AND p.step_time < COALESCE(s.documents_received_at, s.ended_at)
),

record_counts AS (
    SELECT
        r.rule_minutes,
        COUNT(*) FILTER (WHERE c.day >= r.rule_minutes / 1440.0) AS records_counted,
        COUNT(*) FILTER (WHERE c.day < r.rule_minutes / 1440.0)  AS records_left_out
    FROM rules AS r
    CROSS JOIN records AS c
    GROUP BY r.rule_minutes
),

-- One row per limit and customer closed by the system with no documents
closed AS (
    SELECT
        r.rule_minutes,
        s.application_id,
        COUNT(c.day) AS record_count,
        MAX(c.day)   AS last_day
    FROM rules AS r
    CROSS JOIN analytics.application_summary AS s
    LEFT JOIN records AS c
        ON s.application_id = c.application_id AND c.day >= r.rule_minutes / 1440.0
    WHERE
        s.is_cancelled_no_documents
        AND s.cancelled_by_system
    GROUP BY r.rule_minutes, s.application_id
)

SELECT
    n.rule_minutes,
    n.records_counted,
    n.records_left_out,
    COUNT(*) FILTER (WHERE c.record_count = 0)                                 AS closed_no_record,
    ROUND(100.0 * COUNT(*) FILTER (WHERE c.record_count = 1) / COUNT(*), 1)    AS closed_one_record_pct,
    ROUND(AVG(c.last_day), 1)                                                  AS average_last_day,
    ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY c.last_day)::NUMERIC, 1) AS median_last_day
FROM record_counts AS n
INNER JOIN closed AS c ON n.rule_minutes = c.rule_minutes
GROUP BY n.rule_minutes, n.records_counted, n.records_left_out
ORDER BY n.rule_minutes;

-- name: result_by_document_return_time
-- One row per time until documents are returned: applications and share that goes ahead
SELECT
    CASE
        WHEN days_to_documents <= 5 THEN '1. Within 5 days'
        WHEN days_to_documents <= 10 THEN '2. 5 to 10 days'
        WHEN days_to_documents <= 20 THEN '3. 10 to 20 days'
        ELSE '4. After 20 days'
    END                                                                         AS documents_returned,
    COUNT(*)                                                                    AS applications,
    ROUND(100.0 * COUNT(*) FILTER (WHERE outcome = 'Went ahead') / COUNT(*), 1) AS went_ahead_pct
FROM analytics.application_summary
WHERE
    documents_received_at IS NOT NULL
    AND outcome <> 'Still open'
GROUP BY documents_returned
ORDER BY documents_returned;

-- name: week_one_records_by_offer_week
-- One row per week of the offer, for customers with no documents after 7 days: share with a follow-up in week 1
SELECT
    DATE_TRUNC('week', offer_sent_at)::DATE AS week_starting,
    COUNT(*)                                AS customers,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE first_follow_up_at <= offer_sent_at + INTERVAL '7 days') / COUNT(*), 1
    )                                       AS with_record_pct
FROM analytics.application_summary
WHERE
    offer_sent_at >= '2016-10-24'
    AND offer_sent_at < '2017-01-01'
    AND outcome <> 'Still open'
    AND days_waiting > 7
GROUP BY week_starting
ORDER BY week_starting;

-- name: before_and_after_21_november
-- One row per measure: result before and after the date, difference in points and 95% confidence interval
WITH offers_sent AS (
    SELECT
        offer_sent_at >= '2016-11-21'           AS is_after,
        COALESCE(days_to_documents <= 7, FALSE) AS returned_in_7_days,
        documents_received_at IS NOT NULL       AS returned,
        outcome = 'Went ahead'                  AS went_ahead
    FROM analytics.application_summary
    WHERE
        offer_sent_at >= '2016-09-01'
        AND offer_sent_at < '2017-01-01'
        AND outcome <> 'Still open'
),

shares AS (
    SELECT
        m.measure_order,
        m.measure,
        COUNT(*) FILTER (WHERE NOT o.is_after)               AS n_before,
        COUNT(*) FILTER (WHERE o.is_after)                   AS n_after,
        AVG(m.result::INTEGER) FILTER (WHERE NOT o.is_after) AS p_before,
        AVG(m.result::INTEGER) FILTER (WHERE o.is_after)     AS p_after
    FROM offers_sent AS o
    CROSS JOIN
        LATERAL (
            VALUES
                (1, 'Documents returned within 7 days', o.returned_in_7_days),
                (2, 'Documents returned', o.returned),
                (3, 'Went ahead', o.went_ahead)
        ) AS m (measure_order, measure, result)
    GROUP BY m.measure_order, m.measure
),

-- margin: half the width of the 95% confidence interval for the difference between two shares
spread AS (
    SELECT *, 1.96 * SQRT(p_before * (1 - p_before) / n_before + p_after * (1 - p_after) / n_after) AS margin
    FROM shares
)

SELECT
    measure,
    n_before                                      AS offers_before,
    n_after                                       AS offers_after,
    ROUND(100 * p_before, 1)                      AS before_pct,
    ROUND(100 * p_after, 1)                       AS after_pct,
    ROUND(100 * (p_after - p_before), 1)          AS difference_points,
    ROUND(100 * (p_after - p_before - margin), 1) AS range_low,
    ROUND(100 * (p_after - p_before + margin), 1) AS range_high
FROM spread
ORDER BY measure_order;

-- name: no_record_by_period
-- One row per period, for customers closed by the system with no documents: share with no follow-up
SELECT
    CASE
        WHEN offer_sent_at < '2016-11-21' THEN 'Offer before 21 November'
        ELSE 'Offer from 21 November'
    END                                                                      AS period,
    COUNT(*)                                                                 AS customers,
    COUNT(*) FILTER (WHERE follow_up_count = 0)                              AS no_follow_up_record,
    ROUND(100.0 * COUNT(*) FILTER (WHERE follow_up_count = 0) / COUNT(*), 1) AS no_record_pct
FROM analytics.application_summary
WHERE
    is_cancelled_no_documents
    AND cancelled_by_system
GROUP BY period
ORDER BY period;

-- name: pilot_baseline
-- One row in total, for customers with no documents on day 10: size of the group and later results
WITH waiting AS (
    SELECT
        outcome,
        is_cancelled_no_documents,
        documents_received_at IS NOT NULL AS has_documents
    FROM analytics.application_summary
    WHERE
        outcome <> 'Still open'
        AND days_waiting > 10
)

SELECT
    COUNT(*)                                                                    AS customers_waiting_day_10,
    ROUND(COUNT(*) / 12.0, 0)                                                   AS customers_per_month,
    ROUND(100.0 * COUNT(*) FILTER (WHERE has_documents) / COUNT(*), 1)          AS later_returned_documents_pct,
    ROUND(100.0 * COUNT(*) FILTER (WHERE outcome = 'Went ahead') / COUNT(*), 1) AS later_went_ahead_pct,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE outcome = 'Went ahead') / COUNT(*) FILTER (WHERE has_documents), 1
    )                                                                           AS went_ahead_pct_of_returned,
    COUNT(*) FILTER (WHERE is_cancelled_no_documents)                           AS cancelled_no_documents,
    COUNT(*) FILTER (WHERE outcome = 'Refused by bank' AND NOT has_documents)   AS refused_no_documents
FROM waiting;

-- name: late_contact
-- One row in total, for customers with no documents on day 14: share with a follow-up or a new offer from day 10 to 21
WITH waiting AS (
    SELECT
        application_id,
        offer_sent_at,
        COALESCE(documents_received_at, ended_at) AS wait_end
    FROM analytics.application_summary
    WHERE
        outcome <> 'Still open'
        AND days_waiting > 14
),

contact AS (
    SELECT
        EXISTS(
            SELECT 1 FROM analytics.follow_ups AS f
            WHERE
                f.application_id = c.application_id
                AND f.days_after_offer BETWEEN 10 AND 21
        ) AS has_record,
        EXISTS(
            SELECT 1 FROM raw.offers AS o
            INNER JOIN raw.staff AS u ON o.created_by = u.staff_id
            WHERE
                o.application_id = c.application_id
                AND NOT u.is_system
                AND analytics.to_days(o.created_at - c.offer_sent_at) BETWEEN 10 AND 21
                AND o.created_at < c.wait_end
        ) AS has_new_offer
    FROM waiting AS c
)

SELECT
    COUNT(*)                                                                         AS customers_waiting_day_14,
    COUNT(*) FILTER (WHERE has_record)                                               AS with_record_day_10_to_21,
    ROUND(100.0 * COUNT(*) FILTER (WHERE has_record) / COUNT(*), 1)                  AS with_record_pct,
    COUNT(*) FILTER (WHERE has_new_offer)                                            AS with_new_offer_day_10_to_21,
    ROUND(100.0 * COUNT(*) FILTER (WHERE has_new_offer) / COUNT(*), 1)               AS with_new_offer_pct,
    ROUND(100.0 * COUNT(*) FILTER (WHERE has_record OR has_new_offer) / COUNT(*), 1) AS with_either_pct
FROM contact;
