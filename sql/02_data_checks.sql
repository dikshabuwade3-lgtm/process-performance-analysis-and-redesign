-- Purpose: Check the loaded data before any analysis. Every row must show OK.
-- Reads:   raw.staff, raw.applications, raw.offers, raw.process_steps

-- name: source_row_counts
-- One row per source table: rows in the 2016 source file and rows loaded
WITH row_counts AS (
    SELECT 'staff' AS table_name, 149 AS expected_rows, COUNT(*) AS loaded_rows FROM raw.staff
    UNION ALL
    SELECT 'applications', 31509, COUNT(*) FROM raw.applications
    UNION ALL
    SELECT 'offers', 42995, COUNT(*) FROM raw.offers
    UNION ALL
    SELECT 'process_steps', 1202267, COUNT(*) FROM raw.process_steps
)

SELECT
    table_name,
    expected_rows,
    loaded_rows,
    CASE WHEN loaded_rows = expected_rows THEN 'OK' ELSE 'CHECK' END AS status
FROM row_counts
ORDER BY expected_rows;

-- name: data_checks
-- One row per rule: the number of records that break it
WITH ordered_steps AS (
    SELECT
        step_name,
        step_time,
        ROW_NUMBER() OVER (PARTITION BY application_id ORDER BY step_id)   AS step_number,
        LAG(step_time) OVER (PARTITION BY application_id ORDER BY step_id) AS previous_time
    FROM raw.process_steps
),

outcomes_per_application AS (
    SELECT
        application_id,
        COUNT(DISTINCT step_name) FILTER (WHERE step_name IN ('A_Pending', 'A_Denied', 'A_Cancelled')) AS outcome_types,
        COUNT(*) FILTER (WHERE step_name = 'A_Pending')                                                AS loans,
        COUNT(*) FILTER (WHERE step_name = 'O_Accepted')
            AS accepted_offers
    FROM raw.process_steps
    GROUP BY application_id
),

checks AS (
    SELECT 1 AS check_id, 'Every application has at least one step' AS rule, COUNT(*) AS failed_records
    FROM raw.applications AS a
    LEFT JOIN outcomes_per_application AS o ON a.application_id = o.application_id
    WHERE o.application_id IS NULL
    UNION ALL
    SELECT 2, 'No step has a date in the future', COUNT(*)
    FROM raw.process_steps
    WHERE step_time > CURRENT_TIMESTAMP
    UNION ALL
    SELECT 3, 'Every application starts with a create step', COUNT(*)
    FROM ordered_steps
    WHERE step_number = 1 AND step_name <> 'A_Create Application'
    UNION ALL
    SELECT 4, 'No step is recorded earlier than the step before it', COUNT(*)
    FROM ordered_steps
    WHERE step_time < previous_time
    UNION ALL
    SELECT 5, 'No application has more than one type of outcome', COUNT(*)
    FROM outcomes_per_application
    WHERE outcome_types > 1
    UNION ALL
    SELECT 6, 'Every loan that goes ahead has exactly one accepted offer', COUNT(*)
    FROM outcomes_per_application
    WHERE loans <> accepted_offers
    UNION ALL
    SELECT 7, 'Every offer has an amount, a payment and a number of payments above zero', COUNT(*)
    FROM raw.offers
    WHERE offered_amount <= 0 OR monthly_payment <= 0 OR number_of_payments <= 0
    UNION ALL
    SELECT 8, 'The system account never starts or resumes a work item', COUNT(*)
    FROM raw.process_steps AS p
    INNER JOIN raw.staff AS u ON p.staff_id = u.staff_id
    WHERE u.is_system AND p.step_event IN ('start', 'resume')
)

SELECT
    check_id,
    rule,
    failed_records,
    CASE WHEN failed_records = 0 THEN 'OK' ELSE 'CHECK' END AS status
FROM checks
ORDER BY check_id;
