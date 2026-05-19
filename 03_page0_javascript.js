// ============================================================
// FILE: 03_page0_javascript.js
// PURPOSE: Capture browser timezone and send to APEX session
// WHERE:   Page 0 → Execute when Page Loads
// ============================================================
// Page 0 runs on every page load automatically — so this fires
// on every page without any extra setup per page.
// ============================================================

var userTZ = Intl.DateTimeFormat().resolvedOptions().timeZone;

apex.server.process(
    'SET_TIMEZONE',
    { x01: userTZ },
    {
        success: function(data) { console.log('TZ set: ' + userTZ); },
        error:   function(err)  { console.error('TZ error', err); }
    }
);

// ============================================================
// NOTES:
// - Intl.DateTimeFormat() is a native browser API — no library needed
// - apex.server.process calls the AJAX Callback 'SET_TIMEZONE'
// - x01 is the standard APEX way to pass a single value to PL/SQL
// - The call is async — on the very first page load after login,
//   timezone may briefly show as GMT. A refresh corrects this.
// ============================================================
