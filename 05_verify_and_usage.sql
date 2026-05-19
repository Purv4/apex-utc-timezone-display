-- ============================================================
-- FILE: 05_verify_and_usage.sql
-- PURPOSE: Verify the setup is working + usage examples
-- RUN: In SQL Workshop → SQL Commands or any APEX page
-- ============================================================


-- ── VERIFICATION QUERY ──────────────────────────────────────
-- Run this to confirm timezone is being captured correctly

SELECT
    V('APP_USER_TIMEZONE')                                AS browser_timezone,
    TO_CHAR(
        SYSTIMESTAMP AT TIME ZONE V('APP_USER_TIMEZONE'),
        'DD-MON-YYYY HH:MI:SS AM TZR'
    )                                                     AS local_time,
    TO_CHAR(SYSTIMESTAMP AT TIME ZONE 'GMT',
        'DD-MON-YYYY HH:MI:SS AM'
    )                                                     AS utc_time
FROM DUAL;


-- ── USAGE IN REPORTS ────────────────────────────────────────
-- Before: raw UTC column
SELECT created_date
FROM your_table;

-- After: wrap with to_user_tz() — keep the same alias
SELECT to_user_tz(created_date) AS created_date
FROM your_table;

-- Works with any timestamp column — just wrap and go
SELECT
    employee_id,
    employee_name,
    to_user_tz(hire_date)       AS hire_date,
    to_user_tz(last_login_date) AS last_login_date
FROM employees;

-- ============================================================
-- NOTES:
-- - Use V('APP_USER_TIMEZONE') inside SQL — NOT :APP_USER_TIMEZONE
--   The bind variable syntax does NOT work inside AT TIME ZONE
-- - Always store UTC in DB — convert only at display time
-- ============================================================
