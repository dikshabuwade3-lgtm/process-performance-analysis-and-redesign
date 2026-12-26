-- Purpose: Compare results by number, timing and value of offers.
-- Reads:   analytics.application_summary, raw.offers

-- name: offers_simple_view
-- One row per number of offers made: customers and share that goes ahead
WITH offers_sent AS (
    SELECT LEAST(offers_made, 3) AS offer_count, outcome
    FROM analytics.application_summary
    WHERE offer_sent_at IS NOT NULL
)

SELECT
    CASE WHEN offer_count = 3 THEN '3 or more' ELSE offer_count::TEXT END       AS offers_made,
    COUNT(*)                                                                    AS customers,
    ROUND(100.0 * COUNT(*) FILTER (WHERE outcome = 'Went ahead') / COUNT(*), 1) AS went_ahead_pct
FROM offers_sent
GROUP BY offer_count
ORDER BY offer_count;

-- name: offers_fair_comparison
-- One row per channel, application type and number of offers on the first day: customers and share that goes ahead
SELECT
    channel,
    application_type,
    CASE WHEN offers_first_day >= 2 THEN '2. Two or more' ELSE '1. One offer' END AS first_day_offers,
    COUNT(*)                                                                      AS customers,
    ROUND(100.0 * COUNT(*) FILTER (WHERE outcome = 'Went ahead') / COUNT(*), 1)   AS went_ahead_pct
FROM analytics.application_summary
WHERE offer_sent_at IS NOT NULL
GROUP BY channel, application_type, first_day_offers
ORDER BY channel, application_type DESC, first_day_offers;

-- name: offers_first_day_difference
-- One row per channel, new credit only: two or more first-day offers against one, with 95% confidence interval
WITH shares AS (
    SELECT
        channel,
        COUNT(*) FILTER (WHERE offers_first_day >= 2)                               AS n_two,
        COUNT(*) FILTER (WHERE offers_first_day < 2)                                AS n_one,
        AVG((outcome = 'Went ahead')::INTEGER) FILTER (WHERE offers_first_day >= 2) AS p_two,
        AVG((outcome = 'Went ahead')::INTEGER) FILTER (WHERE offers_first_day < 2)  AS p_one
    FROM analytics.application_summary
    WHERE
        offer_sent_at IS NOT NULL
        AND application_type = 'New credit'
    GROUP BY channel
),

-- margin: half the width of the 95% confidence interval for the difference between two shares
spread AS (
    SELECT *, 1.96 * SQRT(p_two * (1 - p_two) / n_two + p_one * (1 - p_one) / n_one) AS margin
    FROM shares
)

SELECT
    channel,
    ROUND(100 * p_one, 1)                    AS one_offer_pct,
    ROUND(100 * p_two, 1)                    AS two_or_more_pct,
    ROUND(100 * (p_two - p_one), 1)          AS difference_points,
    ROUND(100 * (p_two - p_one - margin), 1) AS range_low,
    ROUND(100 * (p_two - p_one + margin), 1) AS range_high
FROM spread
ORDER BY channel;

-- name: speed_of_first_offer
-- One row per channel and time to the first offer: customers and share that goes ahead
SELECT
    channel,
    CASE
        WHEN days_to_offer < 1 THEN '1. Under 1 day'
        WHEN days_to_offer < 2 THEN '2. 1 to 2 days'
        WHEN days_to_offer < 4 THEN '3. 2 to 4 days'
        ELSE '4. 4 days or more'
    END                                                                         AS time_to_offer,
    COUNT(*)                                                                    AS customers,
    ROUND(100.0 * COUNT(*) FILTER (WHERE outcome = 'Went ahead') / COUNT(*), 1) AS went_ahead_pct
FROM analytics.application_summary
WHERE offer_sent_at IS NOT NULL
GROUP BY channel, time_to_offer
ORDER BY channel, time_to_offer;

-- name: loan_value
-- One row in total: average size, length and interest of accepted offers. Interest = all payments minus the amount lent
SELECT
    COUNT(*)                                                                   AS loans,
    ROUND(AVG(o.offered_amount), 0)                                            AS average_amount_eur,
    ROUND(AVG(o.number_of_payments), 0)                                        AS average_payments,
    ROUND(AVG(o.monthly_payment * o.number_of_payments - o.offered_amount), 0) AS average_interest_eur,
    ROUND(SUM(o.offered_amount) / 1000000, 1)                                  AS total_lent_eur_m,
    ROUND(100.0 * AVG(o.first_withdrawal_amount / o.offered_amount), 1)        AS average_first_withdrawal_pct
FROM analytics.application_summary AS s
INNER JOIN raw.offers AS o ON s.accepted_offer_id = o.offer_id;

-- name: interest_by_loan_year
-- One row per year of the loan: average interest paid per loan. Assumes full payout on day one and no early repayment
WITH RECURSIVE accepted_offers AS (
    SELECT
        o.offer_id,
        o.offered_amount::DOUBLE PRECISION  AS amount,
        o.monthly_payment::DOUBLE PRECISION AS payment,
        o.number_of_payments                AS payments
    FROM analytics.application_summary AS s
    INNER JOIN raw.offers AS o ON s.accepted_offer_id = o.offer_id
),

-- Finds the monthly rate step by step, with a smaller step each round, because the source has no interest rate
search AS (
    SELECT
        offer_id, amount, payment, payments,
        0.05::DOUBLE PRECISION  AS rate,
        0.025::DOUBLE PRECISION AS step,
        0                       AS round_number
    FROM accepted_offers
    UNION ALL
    SELECT
        offer_id, amount, payment, payments,
        CASE
            WHEN payment * (1 - POWER(1 + rate, -payments)) / rate > amount THEN rate + step
            ELSE rate - step
        END,
        step / 2,
        round_number + 1
    FROM search
    WHERE round_number < 40
),

-- One row per loan, with the monthly rate after the last round
rates AS (
    SELECT offer_id, amount, payment, payments, rate
    FROM search
    WHERE round_number = 40
),

-- One row per loan and year, with the number of payments made before and after that year
periods AS (
    SELECT
        r.*,
        y.loan_year,
        LEAST(12 * (y.loan_year - 1), r.payments) AS paid_before,
        LEAST(12 * y.loan_year, r.payments)       AS paid_after
    FROM rates AS r
    CROSS JOIN GENERATE_SERIES(1, 15) AS y (loan_year)
),

-- Open balance at the start and end of each year
balances AS (
    SELECT
        loan_year,
        payment * (paid_after - paid_before)                                                        AS paid_in_year,
        amount * POWER(1 + rate, paid_before) - payment * (POWER(1 + rate, paid_before) - 1) / rate AS balance_before,
        amount * POWER(1 + rate, paid_after) - payment * (POWER(1 + rate, paid_after) - 1) / rate   AS balance_after
    FROM periods
),

interest AS (
    SELECT loan_year, (paid_in_year - (balance_before - balance_after))::NUMERIC AS interest_eur
    FROM balances
)

SELECT
    loan_year,
    ROUND(AVG(interest_eur), 1)                                          AS average_interest_eur,
    ROUND(100.0 * SUM(interest_eur) / SUM(SUM(interest_eur)) OVER (), 1) AS share_pct
FROM interest
GROUP BY loan_year
ORDER BY loan_year;
