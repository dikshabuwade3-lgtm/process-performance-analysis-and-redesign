-- Purpose: Build the tables that all analysis and reports use. Shared rules are defined here once.
-- Reads:   raw.staff, raw.applications, raw.offers, raw.process_steps
-- Creates: analytics.to_days, analytics.settings, analytics.work_sessions, analytics.application_dates,
--          analytics.follow_ups, analytics.application_summary, analytics.stage_times

CREATE SCHEMA IF NOT EXISTS analytics;
COMMENT ON SCHEMA analytics IS 'Tables and views built from the raw schema. They can be rebuilt at any time';

DROP VIEW IF EXISTS analytics.monthly_kpis;
DROP TABLE IF EXISTS analytics.stage_times;
DROP TABLE IF EXISTS analytics.application_summary;
DROP TABLE IF EXISTS analytics.follow_ups;
DROP TABLE IF EXISTS analytics.application_dates;
DROP TABLE IF EXISTS analytics.work_sessions;
DROP TABLE IF EXISTS analytics.settings;

-- to_days: an interval as a number of days, with decimals
CREATE OR REPLACE FUNCTION analytics.to_days(length INTERVAL)
RETURNS NUMERIC
LANGUAGE sql
IMMUTABLE
AS $$ SELECT EXTRACT(EPOCH FROM length) / 86400 $$;

-- settings: one row with the limits used in the rules below
CREATE TABLE analytics.settings (
    follow_up_min_gap INTERVAL NOT NULL,  -- shortest time between the offer and a follow-up
    session_max_length INTERVAL NOT NULL  -- longest work session that is counted
);

INSERT INTO analytics.settings (follow_up_min_gap, session_max_length)
VALUES ('30 minutes', '120 minutes');

-- work_sessions: one row per period of staff work, from a start or resume to the next record of the same work item
CREATE TABLE analytics.work_sessions AS
WITH item_records AS (
    SELECT
        application_id,
        step_name,
        step_event,
        staff_id,
        step_time,
        LEAD(step_time) OVER (PARTITION BY application_id, step_name ORDER BY step_id) AS next_time
    FROM raw.process_steps
    WHERE step_name LIKE 'W\_%'
)

SELECT
    r.application_id,
    SUBSTR(r.step_name, 3)                                                     AS work_item,
    r.staff_id,
    r.step_time                                                                AS started_at,
    -- Long sessions are cut to the limit, because the item was probably left open
    EXTRACT(EPOCH FROM LEAST(r.next_time - r.step_time, g.session_max_length)) AS seconds
FROM item_records AS r
CROSS JOIN analytics.settings AS g
WHERE
    r.step_event IN ('start', 'resume')
    AND r.next_time IS NOT NULL;

CREATE INDEX idx_sessions_application ON analytics.work_sessions (application_id);

-- application_dates: one row per application, with the date of each milestone
CREATE TABLE analytics.application_dates AS
SELECT
    p.application_id,
    MIN(p.step_time) FILTER (WHERE p.step_name = 'A_Create Application')                    AS created_at,
    MIN(p.step_time) FILTER (WHERE p.step_name LIKE 'O\_Sent%')                             AS offer_sent_at,
    MAX(p.step_time) FILTER (WHERE p.step_name LIKE 'O\_Sent%')                             AS last_offer_sent_at,
    MIN(p.step_time) FILTER (WHERE p.step_name = 'A_Validating')                            AS documents_received_at,
    MIN(p.step_time) FILTER (WHERE p.step_name IN ('A_Pending', 'A_Denied', 'A_Cancelled')) AS ended_at,
    BOOL_OR(p.step_name = 'A_Submitted')                                                    AS is_online,
    BOOL_OR(p.step_name = 'A_Pending')                                                      AS went_ahead,
    BOOL_OR(p.step_name = 'A_Denied')                                                       AS was_refused,
    BOOL_OR(p.step_name = 'A_Cancelled')                                                    AS was_cancelled,
    BOOL_OR(p.step_name = 'A_Cancelled' AND u.is_system)                                    AS cancelled_by_system,
    (COUNT(*) FILTER (WHERE p.step_name = 'A_Incomplete'))::INTEGER                         AS incomplete_count
FROM raw.process_steps AS p
INNER JOIN raw.staff AS u ON p.staff_id = u.staff_id
GROUP BY p.application_id;

ALTER TABLE analytics.application_dates ADD PRIMARY KEY (application_id);

-- follow_ups: one row per staff work record on an open offer, before documents arrive or the application ends
CREATE TABLE analytics.follow_ups AS
SELECT
    d.application_id,
    p.staff_id,
    p.step_time                                      AS followed_up_at,
    analytics.to_days(p.step_time - d.offer_sent_at) AS days_after_offer
FROM analytics.application_dates AS d
CROSS JOIN analytics.settings AS g
INNER JOIN raw.process_steps AS p ON d.application_id = p.application_id
INNER JOIN raw.staff AS u ON p.staff_id = u.staff_id
WHERE
    p.step_name = 'W_Call after offers'
    AND p.step_event IN ('start', 'resume')
    AND NOT u.is_system
    AND p.step_time < COALESCE(d.documents_received_at, d.ended_at, 'infinity')
    -- Earlier records belong to sending the offer
    AND p.step_time >= d.offer_sent_at + g.follow_up_min_gap;

CREATE INDEX idx_follow_ups_application ON analytics.follow_ups (application_id);

-- application_summary: one row per application, with dates, outcome, counts and durations in days
CREATE TABLE analytics.application_summary AS
WITH follow_up_counts AS (
    SELECT
        application_id,
        COUNT(*)::INTEGER   AS follow_up_count,
        MIN(followed_up_at) AS first_follow_up_at,
        MAX(followed_up_at) AS last_follow_up_at
    FROM analytics.follow_ups
    GROUP BY application_id
),

offer_counts AS (
    SELECT
        o.application_id,
        COUNT(*)::INTEGER                                                                     AS offers_made,
        (COUNT(*) FILTER (WHERE o.created_at <= d.offer_sent_at + INTERVAL '1 day'))::INTEGER AS offers_first_day,
        MAX(o.offer_id) FILTER (WHERE o.is_selected AND d.went_ahead)                         AS accepted_offer_id
    FROM raw.offers AS o
    INNER JOIN analytics.application_dates AS d ON o.application_id = d.application_id
    GROUP BY o.application_id
),

staff_time AS (
    SELECT application_id, SUM(seconds) / 60 AS staff_minutes
    FROM analytics.work_sessions
    GROUP BY application_id
)

SELECT
    a.application_id,
    a.application_type,
    a.loan_goal,
    a.requested_amount,
    CASE WHEN d.is_online THEN 'Online' ELSE 'Through staff' END                        AS channel,
    d.created_at,
    d.offer_sent_at,
    d.last_offer_sent_at,
    d.documents_received_at,
    d.ended_at,
    CASE
        WHEN d.went_ahead THEN 'Went ahead'
        WHEN d.was_refused THEN 'Refused by bank'
        WHEN d.was_cancelled THEN 'Cancelled'
        ELSE 'Still open'
    END                                                                                 AS outcome,
    d.cancelled_by_system,
    d.was_cancelled AND d.offer_sent_at IS NOT NULL AND d.documents_received_at IS NULL AS is_cancelled_no_documents,
    d.incomplete_count,
    COALESCE(f.follow_up_count, 0)                                                      AS follow_up_count,
    f.first_follow_up_at,
    f.last_follow_up_at,
    c.offers_made,
    c.offers_first_day,
    c.accepted_offer_id,
    t.staff_minutes,
    analytics.to_days(d.ended_at - d.created_at)                                        AS days_total,
    analytics.to_days(d.offer_sent_at - d.created_at)                                   AS days_to_offer,
    analytics.to_days(d.documents_received_at - d.offer_sent_at)                        AS days_to_documents,
    -- Days from the offer until documents arrive or the application ends
    analytics.to_days(COALESCE(d.documents_received_at, d.ended_at) - d.offer_sent_at)  AS days_waiting
FROM raw.applications AS a
INNER JOIN analytics.application_dates AS d ON a.application_id = d.application_id
LEFT JOIN follow_up_counts AS f ON a.application_id = f.application_id
LEFT JOIN offer_counts AS c ON a.application_id = c.application_id
LEFT JOIN staff_time AS t ON a.application_id = t.application_id;

ALTER TABLE analytics.application_summary ADD PRIMARY KEY (application_id);

-- stage_times: one row per application and stage, with the days spent and who the process waits for
-- Customer time is an upper limit, because the log has the date documents were registered, not the arrival date
CREATE TABLE analytics.stage_times AS
WITH status_changes AS (
    SELECT
        application_id,
        step_name,
        step_time,
        LEAD(step_time) OVER (PARTITION BY application_id ORDER BY step_id) AS next_time
    FROM raw.process_steps
    WHERE step_name IN ('A_Validating', 'A_Incomplete', 'A_Pending', 'A_Denied', 'A_Cancelled')
)

SELECT
    application_id,
    1                                                                 AS stage_order,
    'Prepare the offer'                                               AS stage,
    'Bank'                                                            AS waiting_for,
    analytics.to_days(COALESCE(offer_sent_at, ended_at) - created_at) AS days
FROM analytics.application_summary
UNION ALL
SELECT application_id, 2, 'Wait for documents', 'Customer', days_waiting
FROM analytics.application_summary
WHERE offer_sent_at IS NOT NULL
UNION ALL
SELECT application_id, 3, 'Check documents', 'Bank', analytics.to_days(SUM(next_time - step_time))
FROM status_changes
WHERE step_name = 'A_Validating'
GROUP BY application_id
UNION ALL
SELECT application_id, 4, 'Wait for missing documents', 'Customer', analytics.to_days(SUM(next_time - step_time))
FROM status_changes
WHERE step_name = 'A_Incomplete'
GROUP BY application_id;

ALTER TABLE analytics.stage_times ADD PRIMARY KEY (application_id, stage_order);

-- name: table_checks
-- One row per rule: the number of records in the new tables that break it
WITH loan_stage_days AS (
    SELECT s.application_id, s.days_total, SUM(t.days) AS stage_days
    FROM analytics.application_summary AS s
    INNER JOIN analytics.stage_times AS t ON s.application_id = t.application_id
    WHERE s.outcome = 'Went ahead'
    GROUP BY s.application_id, s.days_total
),

checks AS (
    SELECT 1 AS check_id, 'Every application is in application_summary' AS rule, COUNT(*) AS failed_records
    FROM raw.applications AS a
    LEFT JOIN analytics.application_summary AS s ON a.application_id = s.application_id
    WHERE s.application_id IS NULL
    UNION ALL
    SELECT 2, 'Only applications that are still open have no end date', COUNT(*)
    FROM analytics.application_summary
    WHERE (outcome = 'Still open') <> (ended_at IS NULL)
    UNION ALL
    SELECT 3, 'No stage has a negative number of days', COUNT(*)
    FROM analytics.stage_times
    WHERE days < 0
    UNION ALL
    SELECT 4, 'The stages of a loan add up to its total days', COUNT(*)
    FROM loan_stage_days
    WHERE ABS(days_total - stage_days) > 0.01
    UNION ALL
    SELECT 5, 'No work session is negative or longer than the limit', COUNT(*)
    FROM analytics.work_sessions AS w
    CROSS JOIN analytics.settings AS g
    WHERE w.seconds < 0 OR w.seconds > EXTRACT(EPOCH FROM g.session_max_length)
)

SELECT
    check_id,
    rule,
    failed_records,
    CASE WHEN failed_records = 0 THEN 'OK' ELSE 'CHECK' END AS status
FROM checks
ORDER BY check_id;
