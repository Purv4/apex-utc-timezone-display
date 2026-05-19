-- ============================================================
-- FILE: 04_app_process_get_timezone.sql
-- PURPOSE: For secondary/other APEX apps — reads timezone that
--          was captured at login and sets it in the local session
-- WHERE:   Shared Components → Application Processes → Create
--          (in each additional app that shares the same login)
-- ============================================================

-- APEX Application Process Settings:
--   Name  : GET_USER_TIMEZONE
--   Point : Before Header

-- PL/SQL Source (paste this into the Process Source):
DECLARE
    v_tz VARCHAR2(100);
BEGIN
    v_tz := APEX_UTIL.GET_SESSION_STATE('APP_USER_TIMEZONE');

    IF v_tz IS NOT NULL THEN
        :APP_USER_TIMEZONE := v_tz;
    ELSE
        :APP_USER_TIMEZONE := 'GMT';
    END IF;
END;

-- ============================================================
-- NOTES:
-- - Only needed in secondary apps that share the same login app
-- - The login/main app uses the AJAX callback (Step 2) instead
-- - The DB function to_user_tz() is a DB-level object and works
--   across ALL apps automatically — no extra setup needed there
-- ============================================================
