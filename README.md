# JARA Logistics — Partner Payment Reconciliation

## The Business Question

> **Finance says we owe the partner fleet NGN 127,983,042 for November.**
> **The bank says October was NGN 773,146.**
> **Which one is right, and what do we actually owe for November?**

Finance calculated November using raw data with no cleaning, no deduplication, and no unit check. This project rebuilds the pipeline properly and reconciles it to the bank.

---

## The Answer

| Month | Partner Delivered Jobs | Total Km | Amount Due (NGN) | Source |
| :--- | :--- | :--- | :--- | :--- |
| **Oct 2025** | 393 | 3,514.3 | **773,146** | ✅ Matches bank exactly |
| **Nov 2025** | 358 | 3,191.7 | **702,174** | ✅ Defensible - same rules as Oct |
| **Dec 2025** | 397 | 3,526.6 | **775,852** | ✅ Same pattern as Oct |

**Finance's November figure (127,983,042) is wrong by 127,280,868.**
It is 182x too high because it summed 107 distances in metres as if they were kilometres.

**The correct November payment is NGN 702,174.**

Rate: **NGN 220 per km** for partner delivered jobs only.

---

## Key Findings

### 1. The 17-23 Nov Unit Fault - 107 Rows

- **107 rows** in week 17-23 Nov have distances of **1,400 - 26,100 km**.
- As km: impossible. Lagos to Sydney and back on one bike delivery.
- As metres / 1,000: **1.4 - 26.1 km** - perfectly inside the normal range (median 7.1 km, max 30 km).
- All 107 are **partner-only**, all in **one week**. This is a system change, not random error.
- **Fix:** `WHEN distance_km > 1000 THEN distance_km / 1000.0`
- **Evidence:** Customer tickets tripled in the same week (MongoDB). Two independent systems agree.

### 2. Status Chaos - 6 Spellings for 3 Statuses

Raw `status` has: `delivered`, `Delivered`, `completed`, `failed`, `Failed`, `cancelled`.

- `completed` = `delivered`. Proof: October only reconciles to the bank 773,146 if you count `completed`. Finance excluded it and got 769,318.
- **Fix:** `LOWER(TRIM(status))` + map `completed` -> `delivered`.

### 3. Duplicate Payments - 9 Rows

- **9 duplicate `delivery_id`s** (e.g. 80449 appears twice). Without dedupe, you pay twice.
- **Fix:** `ROW_NUMBER() OVER (PARTITION BY delivery_id ORDER BY created_at)` + keep `rn = 1`.

### 4. Orphan Riders - 4 Rows

- **4 jobs** have `rider_id = 9999`, which does not exist in the riders table.
- We **include** them in payment (the bank includes them) and **flag** them.
- The `relationships` test is left **failing on purpose** - it is the evidence, not an error.

### 5. Null Customers - 6 Rows

- **6 deliveries** have null `customer_id`. We keep them, we do not delete real work.

---

## Data Sources

| Source | System | Table / Collection | Rows | Role |
| :--- | :--- | :--- | :--- | :--- |
| Deliveries | Snowflake | `JARA.RAW_JARA.DELIVERIES` | 1,230 | Payment calculation |
| Riders | Snowflake | `JARA.RAW_JARA.RIDERS` | 34 | Rider lookup, fleet check |
| Customers | Snowflake | `JARA.RAW_JARA.CUSTOMERS` | 60 | Customer lookup |
| Tickets | MongoDB | `jara.tickets` | ~250 | Customer experience corroboration |

**Raw data is never modified.** Cleaning happens only in dbt staging models. Raw columns are kept alongside clean columns for audit (`distance_km_raw`, `status_raw`).

---

## Tech Stack

- **Snowflake** - Data Warehouse
- **dbt Cloud / dbt Core** - Transformation & Testing
- **MongoDB** - Ticket data
- **GitHub** - Version control

---

## Project Structure
