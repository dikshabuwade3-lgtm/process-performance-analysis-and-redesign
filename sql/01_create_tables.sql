-- Purpose: Create the four source tables. Tables that already exist keep their data.
-- Creates: raw.staff, raw.applications, raw.offers, raw.process_steps

CREATE SCHEMA IF NOT EXISTS raw;
COMMENT ON SCHEMA raw IS 'Original data from the source file';

-- staff: one row per account
CREATE TABLE IF NOT EXISTS raw.staff (
    staff_id TEXT PRIMARY KEY,
    is_system BOOLEAN NOT NULL  -- TRUE = system account, FALSE = staff member
);

-- applications: one row per loan application
CREATE TABLE IF NOT EXISTS raw.applications (
    application_id TEXT PRIMARY KEY,
    application_type TEXT NOT NULL,           -- New credit or Limit raise
    loan_goal TEXT NOT NULL,
    requested_amount NUMERIC(10, 2) NOT NULL  -- EUR. 0 means the customer gave no amount
);

-- offers: one row per offer
CREATE TABLE IF NOT EXISTS raw.offers (
    offer_id TEXT PRIMARY KEY,
    application_id TEXT NOT NULL REFERENCES raw.applications (application_id),
    created_at TIMESTAMP NOT NULL,           -- UTC
    created_by TEXT NOT NULL REFERENCES raw.staff (staff_id),
    offered_amount NUMERIC(10, 2) NOT NULL,  -- EUR
    first_withdrawal_amount NUMERIC(10, 2),  -- EUR
    monthly_payment NUMERIC(10, 2) NOT NULL, -- EUR
    number_of_payments INTEGER NOT NULL,
    credit_score INTEGER,                    -- NULL when the source file shows 0
    is_selected BOOLEAN NOT NULL
);

-- process_steps: one row per recorded step
CREATE TABLE IF NOT EXISTS raw.process_steps (
    step_id INTEGER PRIMARY KEY,   -- order of the step in the source file
    application_id TEXT NOT NULL REFERENCES raw.applications (application_id),
    offer_id TEXT REFERENCES raw.offers (offer_id),
    step_name TEXT NOT NULL,       -- A_ = application status, O_ = offer status, W_ = staff work item
    step_event TEXT NOT NULL,      -- complete, schedule, start, suspend, resume, withdraw or ate_abort
    staff_id TEXT NOT NULL REFERENCES raw.staff (staff_id),
    step_time TIMESTAMP NOT NULL   -- UTC
);

CREATE INDEX IF NOT EXISTS idx_steps_application ON raw.process_steps (application_id);
CREATE INDEX IF NOT EXISTS idx_steps_name ON raw.process_steps (step_name);
CREATE INDEX IF NOT EXISTS idx_offers_application ON raw.offers (application_id);
