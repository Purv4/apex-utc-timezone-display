# Dynamic Timezone Display in Oracle APEX

> Store UTC in DB · Show Local Time Based on Browser Timezone

---

## What This Does

Timestamps are stored in the database in **UTC**. When displayed in the application, they are automatically converted to the **user's local timezone** — based on whatever timezone the user's browser is set to. No manual timezone selection needed.

**Example:** A record saved at `10-May-2026 01:24 PM GMT` in the DB shows as:

| User's Location | Browser Timezone | Time Displayed |
|---|---|---|
| United Kingdom | Europe/London | 10-May-2026 02:24 PM BST |
| USA – New York | America/New_York | 10-May-2026 09:24 AM EDT |
| USA – Los Angeles | America/Los_Angeles | 10-May-2026 06:24 AM PDT |
| India | Asia/Kolkata | 10-May-2026 06:54 PM IST |
| Gulf / UAE | Asia/Dubai | 10-May-2026 05:24 PM GST |

Same UTC value in the DB — different display per user, automatically.

---

## How It Works

```
1. User opens the app in their browser
        ↓
2. JavaScript reads the browser timezone  e.g. "Asia/Kolkata"
        ↓
3. Timezone is sent to APEX via AJAX and stored in: APP_USER_TIMEZONE
        ↓
4. Every query that shows a timestamp wraps the column with to_user_tz()
        ↓
5. The function converts UTC → user's local time and returns a formatted string
```

Three things are set up once: an **Application Item**, an **AJAX Callback process**, and a **database function**. After that, using it in any query is a one-line change.

---

## Files in This Repo

| File | What It Does |
|---|---|
| `01_db_function_to_user_tz.sql` | The core DB function that converts UTC → local time |
| `02_ajax_callback_set_timezone.sql` | APEX Application Process (AJAX Callback) to receive timezone |
| `03_page0_javascript.js` | JavaScript for Page 0 to capture browser timezone |
| `04_app_process_get_timezone.sql` | For multi-app setups — reads timezone in secondary apps |
| `05_verify_and_usage.sql` | Verification query + usage examples in reports |

---

## Setup Steps

### Step 1 — Create Application Item

This item holds the user's timezone for the entire session.

| Setting | Value |
|---|---|
| Location | Shared Components → Application Items → Create |
| Name | `APP_USER_TIMEZONE` |
| Scope | Application |
| Session State Protection | Unrestricted |

---

### Step 2 — Add JavaScript to Page 0

Page 0 runs on every page automatically — so this fires everywhere without any extra setup per page.

📄 **File:** [`03_page0_javascript.js`](03_page0_javascript.js)

Go to **Page 0 → Execute when Page Loads** and paste the code from this file.

```js
var userTZ = Intl.DateTimeFormat().resolvedOptions().timeZone;

apex.server.process(
    'SET_TIMEZONE',
    { x01: userTZ },
    {
        success: function(data) { console.log('TZ set: ' + userTZ); },
        error:   function(err)  { console.error('TZ error', err); }
    }
);
```

---

### Step 3 — Create AJAX Callback Process

This receives the timezone from JavaScript and saves it into the session item.

📄 **File:** [`02_ajax_callback_set_timezone.sql`](02_ajax_callback_set_timezone.sql)

| Setting | Value |
|---|---|
| Location | Shared Components → Application Processes → Create |
| Name | `SET_TIMEZONE` |
| Point | Ajax Callback |

Paste the PL/SQL from this file into the Process Source.

---

### Step 4 — Create the DB Conversion Function

Run this **once** in SQL Workshop → SQL Commands.

📄 **File:** [`01_db_function_to_user_tz.sql`](01_db_function_to_user_tz.sql)

This is a DB-level object — it works across **all** your APEX applications automatically.

---

### Step 5 — Use It in Your Queries

That's it! Now in any report or page, just wrap your timestamp column:

```sql
-- Before
SELECT created_date FROM your_table;

-- After
SELECT to_user_tz(created_date) AS created_date FROM your_table;
```

📄 More examples in [`05_verify_and_usage.sql`](05_verify_and_usage.sql)

---

## Multi-App Setup (Shared Login)

If you have multiple APEX apps sharing the same login page, the timezone is captured once at login. Each other app needs:

1. The **Application Item** `APP_USER_TIMEZONE` (same as Step 1 above)
2. An **Application Process** to read the timezone at page load

📄 **File:** [`04_app_process_get_timezone.sql`](04_app_process_get_timezone.sql)

| Setting | Value |
|---|---|
| Location | Shared Components → Application Processes → Create |
| Name | `GET_USER_TIMEZONE` |
| Point | Before Header |

The DB function `to_user_tz()` already works across all apps — no extra setup needed there.

---

## Verify It's Working

Run this in SQL Workshop after setup:

📄 **File:** [`05_verify_and_usage.sql`](05_verify_and_usage.sql)

```sql
SELECT
    V('APP_USER_TIMEZONE')                            AS browser_timezone,
    TO_CHAR(
        SYSTIMESTAMP AT TIME ZONE V('APP_USER_TIMEZONE'),
        'DD-MON-YYYY HH:MI:SS AM TZR'
    )                                                 AS local_time,
    TO_CHAR(SYSTIMESTAMP AT TIME ZONE 'GMT',
        'DD-MON-YYYY HH:MI:SS AM'
    )                                                 AS utc_time
FROM DUAL;
```

---

## Important Notes

- Use `V('APP_USER_TIMEZONE')` inside SQL — **not** `:APP_USER_TIMEZONE`. The bind variable syntax does not work inside `AT TIME ZONE`.
- The AJAX call is async. On the very first page load after login, the timezone may briefly show as GMT. A refresh corrects this.
- Always store timestamps as UTC in the DB. Convert **only at display time** using `to_user_tz()`.

---

## Common Timezones Reference

| Country / Region | Timezone ID | UTC Offset |
|---|---|---|
| United Kingdom | Europe/London | 0:00 / +01:00 (BST) |
| USA – Eastern | America/New_York | -05:00 / -04:00 (EDT) |
| USA – Central | America/Chicago | -06:00 / -05:00 (CDT) |
| USA – Pacific | America/Los_Angeles | -08:00 / -07:00 (PDT) |
| India | Asia/Kolkata | +05:30 |
| Gulf / UAE / Oman | Asia/Dubai | +04:00 |
| Germany / France | Europe/Berlin | +01:00 / +02:00 (CEST) |
| Australia – Sydney | Australia/Sydney | +10:00 / +11:00 (AEDT) |

---

*Oracle APEX · UTC Storage · Browser Timezone Detection · Dynamic Conversion*
