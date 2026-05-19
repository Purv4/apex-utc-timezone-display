-- ============================================================
-- FILE: 01_db_function_to_user_tz.sql
-- PURPOSE: Create the UTC → Local Time conversion function
-- RUN: Once in SQL Workshop → SQL Commands
-- ============================================================

CREATE OR REPLACE FUNCTION to_user_tz(
    p_timestamp IN TIMESTAMP WITH TIME ZONE
) RETURN VARCHAR2
IS
    v_tz VARCHAR2(100);
BEGIN
    v_tz := NVL(V('APP_USER_TIMEZONE'), 'GMT');

    RETURN TO_CHAR(
        p_timestamp AT TIME ZONE v_tz,
        'DD-MON-YYYY HH:MI:SS AM'
    );

EXCEPTION
    WHEN OTHERS THEN
        RETURN TO_CHAR(p_timestamp, 'DD-MON-YYYY HH:MI:SS AM');
END;
/

-- ============================================================
-- NOTES:
-- - V('APP_USER_TIMEZONE') reads the session item set via AJAX
-- - Falls back to GMT if the item is empty (safe default)
-- - EXCEPTION block ensures raw timestamp shown on any error
-- - This is a DB-level object — works across ALL APEX apps
-- ============================================================
