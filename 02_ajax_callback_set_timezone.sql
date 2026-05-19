-- ============================================================
-- FILE: 02_ajax_callback_set_timezone.sql
-- PURPOSE: AJAX Callback process — receives timezone from browser
--          and saves it into APP_USER_TIMEZONE session item
-- WHERE:   Shared Components → Application Processes → Create
-- ============================================================

-- APEX Application Process Settings:
--   Name  : SET_TIMEZONE
--   Point : Ajax Callback

-- PL/SQL Source (paste this into the Process Source):
BEGIN
    :APP_USER_TIMEZONE := APEX_APPLICATION.G_X01;
END;

-- ============================================================
-- NOTES:
-- - G_X01 receives the value passed from JavaScript via x01
-- - This process is called by the Page 0 JavaScript on every page
-- - No output needed — just sets the session state
-- ============================================================
