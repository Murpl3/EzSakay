# EzSakay – Full Concrete Scenario & Possible Errors

## 1. Full end-to-end scenario

### Setup
- **Route:** Digos City ↔ Upper Bala (DASUTRANSCO)
- **Date:** Same day (e.g. Feb 7, 2026)
- **Conductor:** Logged in as Conductor 1 (Vehicle #5, Driver #3)
- **Passengers:** Maria, Juan, Ana, Pedro

---

### Timeline

| Time     | Actor      | Action |
|----------|------------|--------|
| 6:45 AM  | Maria      | Opens app → Books ticket: Digos City → Upper Bala, 1 pax, 7:00 AM departure, pays with Wallet. Gets QR ticket (Ref e.g. `a1b2c3d4`). Transaction saved as ACTIVE (Supabase + local). |
| 6:50 AM  | Conductor 1| Opens Passenger List. Sees 1 PENDING (Maria). Shift tickets: 0. |
| 6:58 AM  | Maria      | Boards bus, shows QR. Conductor scans QR (or accepts from list) → Ticket marked USED, saved to shift. |
| 7:05 AM  | Conductor 1| Passenger List: Maria = PAID, 0 Pending. Trip Summary: 1 passenger, revenue updated. |
| 7:30 AM  | Juan       | Books ticket for 8:00 AM departure (Wallet). ACTIVE. |
| 7:55 AM  | Ana        | Books ticket for 8:00 AM departure (Cash). ACTIVE. |
| 8:00 AM  | Bus        | 8:00 AM trip departs. Maria already off; Juan and Ana are pending. |
| 8:02 AM  | Ana        | Boards. Conductor accepts from list → Ana PAID, Juan still PENDING. |
| 8:07 AM  | Conductor 1| Refreshes Passenger List. **Lapsed logic:** 8:00 AM + 5 min = 8:05 AM. Now 8:07 AM → Juan’s ticket is past departure → auto-expired. Juan’s transaction set to EXPIRED (Supabase + local). List shows: Ana PAID, 0 Pending (Juan removed). |
| 8:10 AM  | Juan       | Opens app → Transactions. If he refetches (e.g. reopens screen), Supabase returns his ticket as EXPIRED. He sees it as expired/used depending on UI. |
| 2:00 PM  | Pedro      | Books ticket for 4:00 PM (Cash). ACTIVE. |
| 3:00 PM  | Conductor 1| Starts New Trip (after saving PDF). `endShiftAndStartNew()` clears shift_tickets for today + Vehicle #5 and trip data. Passenger List refresh shows 1 PENDING (Pedro). Paid list for today is empty (new trip). |
| 4:00 PM  | Pedro      | Boards. Conductor accepts → Pedro PAID. |
| 6:30 PM  | Conductor 1| Saves PDF (shift report), then Start New Trip again. Next day’s list is empty until new bookings. |

---

### Data flow (summary)

1. **Passenger books** → `TicketSummaryScreen`: transaction with `refNo`, `schedule` (e.g. "8:00 AM"), `departureTimestamp` (today + time in ms), `status: 'ACTIVE'` → saved to AsyncStorage and Supabase.
2. **Conductor opens Passenger List** → `loadAllActiveTransactions()`: loads ACTIVE from Supabase + local, filters lapsed (departure + 5 min < now), marks lapsed as EXPIRED, returns only non-lapsed. Combined with `loadShiftTickets()` (paid/rejected per vehicle/date).
3. **Conductor accepts** → `updateTransactionStatus(refNo, 'USED')` (Supabase + local) + `saveAcceptedTicket()` → shift_tickets_YYYY-MM-DD_vehicle_N.
4. **Conductor “Start New Trip”** → Clears `shift_tickets_${date}_vehicle_${vehicleNo}` and trip data; Passenger List refetches so pending (from transactions) still show, paid/rejected for that shift are cleared.

---

## 2. Possible errors and edge cases

### Error 1: Departure time always “today” (no next-day support)

- **Where:** `TicketSummaryScreen.js` – `getDepartureTimestamp()` uses `now.setHours(hours, minutes, 0, 0)` with **today’s** date.
- **Issue:** If a passenger books at 11:00 PM for “6:00 AM” (intended next day), the stored departure becomes **today** 6:00 AM, which is already in the past.
- **Effect:** Ticket is immediately treated as lapsed (or invalid) and can be auto-expired on the next conductor list load; passenger may see wrong/expired state.
- **Fix:** Add a “date” for the trip (e.g. today vs tomorrow) or derive next day when schedule time is earlier than current time.

---

### Error 2: RefNo collision (duplicate reference)

- **Where:** `TicketSummaryScreen.js` – `generateRefNo()` is 8 random alphanumeric chars.
- **Issue:** No check against existing refs in DB. Two bookings in the same second could (very rarely) get the same refNo. Supabase may have a unique constraint on `ref_no`; if not, duplicates can exist.
- **Effect:** Conductor could accept one ref and both transactions (if two existed) could be updated, or one overwrites the other.
- **Fix:** Enforce unique `ref_no` in DB; on insert conflict, regenerate refNo and retry (or use UUID / longer ref).

---

### Error 3: Passenger list shows all ACTIVE transactions (no vehicle/schedule filter)

- **Where:** `loadAllActiveTransactions()` loads all rows with `status = 'ACTIVE'` (no filter by vehicle, route, or schedule).
- **Issue:** Every conductor sees **every** pending booking for the whole system, not just for their vehicle or trip time.
- **Effect:** Conductor may see 20+ pending; many are for other buses/times. Accepting the “wrong” one is possible if they don’t verify schedule/passenger.
- **Fix:** Add vehicle_id or schedule_id (or time window) to transactions and filter in `loadAllActiveTransactions()` by current conductor’s vehicle/schedule.

---

### Error 4: `passenger_details` from Supabase might be string

- **Where:** `conductorUtils.js` – formatted transactions use `passengerDetails: t.passenger_details || null`. Supabase JSONB is often returned as object, but some setups return string.
- **Issue:** If `passenger_details` is a string, `passenger.passengerDetails?.firstName` is undefined; conductor list shows “PASSENGER” instead of name.
- **Fix:** Normalize when mapping: `passengerDetails: typeof t.passenger_details === 'string' ? JSON.parse(t.passenger_details) : t.passenger_details`.

---

### Error 5: Local storage not updated when only Supabase is updated

- **Where:** `updateTransactionStatus()` updates Supabase by `ref_no`, then updates local by iterating `AsyncStorage.getItem('transactions')`. If the transaction was never in local (e.g. booked on another device), local has no entry to update.
- **Issue:** When conductor marks lapsed and calls `updateTransactionStatus(refNo, 'EXPIRED')`, Supabase is updated. Local might not have that refNo (e.g. conductor device never had that passenger’s local data). So local is unchanged; on that device, if Supabase is down later, that ticket could reappear from a stale local cache that was merged elsewhere.
- **Effect:** Usually fine because conductor list primarily uses Supabase; local is merged. If Supabase fails and local is used as fallback, some EXPIRED might still appear as ACTIVE in local.
- **Fix:** When loading from Supabase, always overwrite or merge-by-refNo into local so status (EXPIRED/USED/REJECTED) is synced.

---

### Error 6: Schedule time format mismatch (e.g. “01:00 PM” vs “1:00 PM”)

- **Where:** `getDepartureTimeMs()` in conductorUtils uses regex `(\d{1,2}):(\d{2})\s*(AM|PM)`. `DEPARTURE_SCHEDULES` in routes use `'01:00 PM'` (two-digit hour).
- **Issue:** Single-digit hour “9:00 AM” is supported; “01:00 PM” is supported. So format is likely ok. If any schedule ever has “1:00 PM” (no leading zero), regex still matches.
- **Effect:** Low risk; only an issue if a schedule string has no space (e.g. `1:00PM`) or different format.
- **Fix:** Normalize schedule time when saving (e.g. always “HH:00 AM/PM”) or make regex more tolerant.

---

### Error 7: Trip Summary / stats use only shift tickets (vehicle-specific), not Supabase USED

- **Where:** `getShiftSummary()` and Trip Summary screen use `loadShiftTickets()` (AsyncStorage shift_tickets per vehicle). Revenue and counts come from there.
- **Issue:** If a ticket is accepted via QR scan and marked USED in Supabase but `saveAcceptedTicket()` fails (e.g. no storage), shift_tickets won’t have it. Trip Summary will undercount passengers and revenue.
- **Effect:** PDF and on-screen totals can be lower than actual; conductor may not notice if they rely only on the app.
- **Fix:** Ensure `saveAcceptedTicket()` is awaited and retried; optionally reconcile with Supabase USED count for same conductor/vehicle/date.

---

### Error 8: Passenger sees stale ticket status until list is refetched

- **Where:** Passenger opens Transactions (list from Supabase on focus). They tap a transaction → TicketDetailsScreen receives it via route params. No refetch on TicketDetails.
- **Issue:** If conductor expired or used the ticket after the passenger opened the list, the open “transaction” object still has old status until they go back and the list refetches (useFocusEffect).
- **Effect:** Passenger might briefly see “ACTIVE” or valid QR after the ticket was already used/expired. Minor UX/confusion.
- **Fix:** On TicketDetailsScreen focus, optionally re-fetch this transaction by refNo from Supabase and update displayed status/QR validity.

---

### Error 9: Multiple conductors accepting the same ticket (race)

- **Where:** Two conductors have the same pending list (all ACTIVE). Both tap “Accept” for the same refNo at nearly the same time.
- **Issue:** Both call `updateTransactionStatus(refNo, 'USED')` and `saveAcceptedTicket()`. Both can succeed. One passenger, two “PAID” records (one per conductor’s shift).
- **Effect:** Double-counting of passenger and revenue; one ticket used twice in reporting.
- **Fix:** In Supabase, use conditional update (e.g. update only if status is still ACTIVE); return “already USED” so second conductor doesn’t add to shift. Optionally use DB transaction or unique constraint.

---

### Error 10: Lapsed logic uses “today” for schedule without date

- **Where:** `getDepartureTimeMs()` in conductorUtils: when parsing `schedule_time` string, it builds a date with `today.getFullYear(), today.getMonth(), today.getDate()`.
- **Issue:** Same as Error 1: a ticket for “6:00 AM” is always evaluated as today 6:00 AM. For next-day trips, lapsed check is wrong.
- **Fix:** Store and use a full departure date (or date + time) in the transaction so lapsed logic uses the correct day.

---

## 3. Summary table

| #  | Error / risk                                      | Severity | Location / fix idea                          |
|----|----------------------------------------------------|----------|----------------------------------------------|
| 1  | Departure always “today” (no next-day)              | High     | TicketSummaryScreen: add trip date           |
| 2  | RefNo collision                                    | Medium   | Unique ref_no; retry or UUID                  |
| 3  | All conductors see all pending (no vehicle filter)  | Medium   | Filter by vehicle/schedule in load active     |
| 4  | passenger_details possibly string                   | Low      | Parse JSON in conductorUtils mapping          |
| 5  | Local not updated when only Supabase updated       | Low      | Sync Supabase status to local by refNo       |
| 6  | Schedule time format                               | Low      | Normalize or tolerant parse                   |
| 7  | Shift save failure → undercount in Trip Summary    | Medium   | Retry saveAcceptedTicket; optional reconcile |
| 8  | Passenger sees stale status on ticket detail       | Low      | Refetch by refNo on TicketDetails focus       |
| 9  | Two conductors accept same ticket (race)          | Medium   | Update only if ACTIVE; single “used” record  |
| 10 | Lapsed uses “today” only                           | High    | Store departure date; use in getDepartureTimeMs |

---

This document can be used for QA, prioritization of fixes, and regression tests (e.g. book 11 PM for 6 AM, two conductors accept same ref, Supabase down and local merge).
