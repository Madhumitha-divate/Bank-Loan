-- =====================================================================
-- BANK LOAN ANALYSIS: SQL QUERIES (MySQL)
-- Table  : financial
-- Columns: id, address_state, application_type, emp_length, emp_title,
--          grade, home_ownership, issue_date, last_credit_pull_date,
--          last_payment_date, loan_status, next_payment_date, member_id,
--          purpose, sub_grade, term, verification_status, annual_income,
--          dti, installment, int_rate, loan_amount, total_acc, total_payment
-- Period : 2021 (38,576 loan applications)
-- Definitions used in this project:
--   Good loan = loan_status 'Fully Paid' or 'Current'
--   Bad loan  = loan_status 'Charged Off'
--   Funded amount   = loan_amount
--   Amount received = total_payment
--   MTD = month-to-date (December 2021), PMTD = previous month (November 2021)
-- =====================================================================


-- =====================================================================
-- A. SUMMARY DASHBOARD: KPIs
-- =====================================================================

-- 1. Total loan applications
SELECT COUNT(DISTINCT id) AS total_loan_applications
FROM financial;

-- 1a. MTD applications (December 2021)
SELECT COUNT(id) AS mtd_applications
FROM financial
WHERE MONTH(issue_date) = 12 AND YEAR(issue_date) = 2021;

-- 1b. PMTD applications (November 2021)
SELECT COUNT(id) AS pmtd_applications
FROM financial
WHERE MONTH(issue_date) = 11 AND YEAR(issue_date) = 2021;

-- 2. Total funded amount
SELECT SUM(loan_amount) AS total_funded_amount
FROM financial;

-- 2a. MTD funded amount
SELECT SUM(loan_amount) AS mtd_total_funded_amount
FROM financial
WHERE MONTH(issue_date) = 12 AND YEAR(issue_date) = 2021;

-- 2b. PMTD funded amount
SELECT SUM(loan_amount) AS pmtd_total_funded_amount
FROM financial
WHERE MONTH(issue_date) = 11 AND YEAR(issue_date) = 2021;

-- 3. Total amount received
SELECT SUM(total_payment) AS total_amount_received
FROM financial;

-- 3a. MTD amount received
SELECT SUM(total_payment) AS mtd_total_amount_received
FROM financial
WHERE MONTH(issue_date) = 12 AND YEAR(issue_date) = 2021;

-- 3b. PMTD amount received
SELECT SUM(total_payment) AS pmtd_total_amount_received
FROM financial
WHERE MONTH(issue_date) = 11 AND YEAR(issue_date) = 2021;

-- 4. Average interest rate (int_rate is stored as a decimal, so x100 gives %)
SELECT ROUND(AVG(int_rate), 5) * 100 AS average_interest_rate
FROM financial;

-- 4a. MTD average interest rate
SELECT ROUND(AVG(int_rate), 5) * 100 AS mtd_average_interest_rate
FROM financial
WHERE MONTH(issue_date) = 12 AND YEAR(issue_date) = 2021;

-- 4b. PMTD average interest rate
SELECT ROUND(AVG(int_rate), 5) * 100 AS pmtd_average_interest_rate
FROM financial
WHERE MONTH(issue_date) = 11 AND YEAR(issue_date) = 2021;

-- 5. Average debt-to-income ratio (DTI)
SELECT ROUND(AVG(dti), 4) * 100 AS avg_dti
FROM financial;

-- 5a. MTD average DTI
SELECT ROUND(AVG(dti), 5) * 100 AS mtd_avg_dti
FROM financial
WHERE MONTH(issue_date) = 12 AND YEAR(issue_date) = 2021;

-- 5b. PMTD average DTI
SELECT ROUND(AVG(dti), 5) * 100 AS pmtd_avg_dti
FROM financial
WHERE MONTH(issue_date) = 11 AND YEAR(issue_date) = 2021;


-- =====================================================================
-- B. SUMMARY DASHBOARD: GOOD LOAN vs BAD LOAN
-- =====================================================================

-- GOOD LOANS (Fully Paid or Current)

-- 1. Good loan percentage
SELECT
    COUNT(CASE WHEN loan_status IN ('Fully Paid', 'Current') THEN id END) * 100
    / COUNT(id) AS good_loan_percentage
FROM financial;

-- 2. Good loan applications
SELECT COUNT(id) AS good_loan_applications
FROM financial
WHERE loan_status IN ('Fully Paid', 'Current');

-- 3. Good loan funded amount
SELECT SUM(loan_amount) AS good_loan_funded_amount
FROM financial
WHERE loan_status IN ('Fully Paid', 'Current');

-- 4. Good loan total amount received
SELECT SUM(total_payment) AS good_loan_total_received_amount
FROM financial
WHERE loan_status IN ('Fully Paid', 'Current');

-- BAD LOANS (Charged Off)

-- 1. Bad loan percentage
SELECT
    COUNT(CASE WHEN loan_status = 'Charged Off' THEN id END) * 100
    / COUNT(id) AS bad_loan_percentage
FROM financial;

-- 2. Bad loan applications
SELECT COUNT(id) AS bad_loan_applications
FROM financial
WHERE loan_status = 'Charged Off';

-- 3. Bad loan funded amount
SELECT SUM(loan_amount) AS bad_loan_funded_amount
FROM financial
WHERE loan_status = 'Charged Off';

-- 4. Bad loan total amount received
SELECT SUM(total_payment) AS bad_loan_total_received_amount
FROM financial
WHERE loan_status = 'Charged Off';


-- =====================================================================
-- C. SUMMARY DASHBOARD: LOAN STATUS GRID
-- =====================================================================

-- Overall loan status summary
SELECT
    loan_status,
    COUNT(id)                         AS total_applications,
    SUM(total_payment)                AS total_amount_received,
    SUM(loan_amount)                  AS total_amount_funded,
    ROUND(AVG(int_rate * 100), 2)     AS interest_rate,
    ROUND(AVG(dti * 100), 2)          AS dti
FROM financial
GROUP BY loan_status;

-- MTD (December 2021) loan status summary
SELECT
    loan_status,
    SUM(total_payment) AS mtd_total_amount_received,
    SUM(loan_amount)   AS mtd_total_amount_funded
FROM financial
WHERE MONTH(issue_date) = 12 AND YEAR(issue_date) = 2021
GROUP BY loan_status;


-- =====================================================================
-- D. OVERVIEW DASHBOARD: CHARTS
-- =====================================================================

-- 1. Monthly trend by issue date
-- NOTE: see "Data limitations" in the README. Issue dates cluster on
-- days 7-11 of each month, so treat the monthly trend with caution.
SELECT
    MONTH(issue_date)      AS month_number,
    MONTHNAME(issue_date)  AS month_name,
    COUNT(id)              AS total_loan_applications,
    SUM(loan_amount)       AS total_funded_amount,
    SUM(total_payment)     AS total_amount_received
FROM financial
GROUP BY MONTH(issue_date), MONTHNAME(issue_date)
ORDER BY MONTH(issue_date);

-- 2. Regional analysis by state
SELECT
    address_state,
    COUNT(id)           AS total_loan_applications,
    SUM(loan_amount)    AS total_funded_amount,
    SUM(total_payment)  AS total_amount_received
FROM financial
GROUP BY address_state
ORDER BY address_state DESC;

-- 3. Loan term analysis (36 vs 60 months)
SELECT
    term,
    COUNT(id)           AS total_loan_applications,
    SUM(loan_amount)    AS total_funded_amount,
    SUM(total_payment)  AS total_amount_received
FROM financial
GROUP BY term
ORDER BY term;

-- 4. Employee length analysis
SELECT
    emp_length,
    COUNT(id)           AS total_loan_applications,
    SUM(loan_amount)    AS total_funded_amount,
    SUM(total_payment)  AS total_amount_received
FROM financial
GROUP BY emp_length
ORDER BY emp_length;

-- 5. Loan purpose breakdown
SELECT
    purpose,
    COUNT(id)           AS total_loan_applications,
    SUM(loan_amount)    AS total_funded_amount,
    SUM(total_payment)  AS total_amount_received
FROM financial
GROUP BY purpose
ORDER BY COUNT(id) DESC;

-- 6. Home ownership analysis
SELECT
    home_ownership,
    COUNT(id)           AS total_loan_applications,
    SUM(loan_amount)    AS total_funded_amount,
    SUM(total_payment)  AS total_amount_received
FROM financial
GROUP BY home_ownership
ORDER BY COUNT(id) DESC;


-- =====================================================================
-- E. DETAILS DASHBOARD
-- The grid view shows the whole dataset (all columns) as a table:
-- =====================================================================
SELECT * FROM financial;
