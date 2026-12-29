# Data Cleaning Log (`orders_raw.csv` -> Clean Orders)

All rules follow the brief's fixed ground rules. `orders_raw.csv` was imported as UTF-8 with every column read as text before conversion, then cleaned and verified against `ops.db` (`orders` table).

## 1. Issue Log (Counts)

Raw rows are counted across all **1,621** rows in `orders_raw.csv`. Because 21 exact rows were duplicated, counts after deduplication (**1,600** unique `order_id` rows) are also shown for full traceability.

| # | Column | Issue | Raw Count (1,621) | After Dedup (1,600) | Action |
|---|---|---|---:|---:|---|
| 1 | `order_id` | Duplicate `order_id` (all 21 are exact row copies; 0 differing duplicates) | 21 extra rows | 0 | Keep first occurrence, remove 21 duplicates |
| 2 | `order_value` | Blank value | 6 | 6 | Quarantine |
| 3 | `order_value` | Negative value (`-420` to `-2300`) | 5 | 5 | Quarantine |
| 4 | `order_value` | Above 100,000 (`9900000`) | 2 | 2 | Quarantine |
| 5 | `order_value` | Rupee symbol `₹` (all also contain comma thousands separator) | 362 | 357 | Strip `₹` and `,`, convert to integer |
| 6 | `order_value` | Comma thousands separator without `₹` | 66 | 65 | Strip `,`, convert to integer |
| 7 | `city` | Non-canonical spelling, case, or trailing whitespace | 268 | 267 | Trim and map to canonical city |
| 8 | `status` | Non-canonical case, trailing space, or US spelling (`Canceled`) | 254 | 249 | Trim, lowercase, map `canceled` -> `cancelled` |
| 9 | `order_date` | Slashed date format `DD/MM/YYYY` | 218 | 217 | Convert to `YYYY-MM-DD` |
| 10 | `order_date` | Text-month format `DD-Mon-YYYY` | 235 | 232 | Convert to `YYYY-MM-DD` |
| 11 | `delivery_date` | Slashed date format `DD/MM/YYYY` | 197 | 196 | Convert to `YYYY-MM-DD` |
| 12 | `delivery_date` | Text-month format `DD-Mon-YYYY` | 212 | 209 | Convert to `YYYY-MM-DD` |
| 13 | `rating` | Out-of-range rating (`0`: 5 rows, `6`: 4 rows) | 9 | 9 | Replace with blank (`NULL`) |
| 14 | `customer_id` | Blank (unregistered buyer; valid, NOT an error) | 55 | 54 | Keep as blank (`NULL`), label non-channel in channel analysis |

Notes:
- No non-numeric garbage strings appeared in `order_value` once `₹` and `,` were stripped.
- All 9 out-of-range ratings occurred on delivered orders (`order_id`: `20001`, `20165`, `20312`, `20457`, `20578`, `20729`, `20899`, `21089`, `21268`).
- Total blank `delivery_date` rows: 166 raw (166 after dedup), corresponding to cancelled orders (162 clean cancelled + 4 quarantined cancelled). Clean cancelled orders with a `delivery_date`: **0**. Clean delivered orders missing a `delivery_date`: **0**.
- Total `city` values with leading/trailing spaces in raw: 88. Total `status` values with leading/trailing spaces in raw: 67.
- Valid clean outlier retained: `order_id = 20932` (`store_code = 042`, Ameerpet Mart, Hyderabad, `2026-10-17`, unregistered, `delivered`, `rating = 5`, **`order_value = 52,400`**). It is `<= 100,000`, so it stays in clean orders.

## 2. Fixes as Formulas (in Text)

Assuming row 2 holds the first data record with columns `A=order_id`, `B=customer_id`, `C=store_code`, `D=city`, `E=order_date`, `F=order_value`, `G=status`, `H=delivery_date`, `I=rating`:

- **Duplicate flag (keep first row):**
  `is_duplicate = IF(COUNTIF($A$2:A2, A2) > 1, "REMOVE", "KEEP")`
- **Order value numeric conversion:**
  `clean_value = IF(TRIM(F2)="", "", VALUE(SUBSTITUTE(SUBSTITUTE(TRIM(F2), "₹", ""), ",", "")))`
- **Quarantine flag:**
  `quarantine_reason = IF(TRIM(F2)="", "blank order_value", IF(clean_value < 0, "negative order_value", IF(clean_value > 100000, "order_value > 100000", "OK")))`
- **City trim and canonical map:**
  `clean_city = IFS(LOWER(TRIM(D2))="hyderabad","Hyderabad", LOWER(TRIM(D2))="hyderbad","Hyderabad", LOWER(TRIM(D2))="hyd","Hyderabad", LOWER(TRIM(D2))="vijayawada","Vijayawada", LOWER(TRIM(D2))="visakhapatnam","Visakhapatnam", LOWER(TRIM(D2))="vizag","Visakhapatnam", LOWER(TRIM(D2))="guntur","Guntur", LOWER(TRIM(D2))="warangal","Warangal")`
- **Status trim and canonical spelling:**
  `clean_status = IF(LOWER(TRIM(G2))="canceled", "cancelled", LOWER(TRIM(G2)))`
- **Date standardization (`order_date` in `E2`, same formula for `delivery_date` in `H2`):**
  `clean_date = IF(TRIM(E2)="", "", IF(MID(E2,5,1)="-", E2, IF(ISNUMBER(FIND("/",E2)), MID(E2,7,4)&"-"&MID(E2,4,2)&"-"&MID(E2,1,2), TEXT(DATEVALUE(E2),"yyyy-mm-dd"))))`
- **Rating range check:**
  `clean_rating = IF(TRIM(I2)="", "", IF(AND(VALUE(I2)>=1, VALUE(I2)<=5), VALUE(I2), ""))`
- **Unregistered buyer handling:**
  `clean_customer_id = IF(TRIM(B2)="", "", VALUE(TRIM(B2)))`

## 3. City Mapping Table

| Raw Spelling (exact) | Trimmed / Lowercase Key | Canonical City | Raw Count (1,621) | After Dedup (1,600) |
|---|---|---|---:|---:|
| `Hyderabad` | `hyderabad` | Hyderabad | 536 | 531 |
| `HYDERABAD` | `hyderabad` | Hyderabad | 32 | 32 |
| `Hyderabad ` | `hyderabad` | Hyderabad | 29 | 29 |
| `hyderabad` | `hyderabad` | Hyderabad | 24 | 23 |
| `Hyderbad` | `hyderbad` | Hyderabad | 20 | 20 |
| `Hyd` | `hyd` | Hyderabad | 16 | 16 |
| `Vijayawada` | `vijayawada` | Vijayawada | 343 | 335 |
| `VIJAYAWADA` | `vijayawada` | Vijayawada | 19 | 19 |
| `Vijayawada ` | `vijayawada` | Vijayawada | 17 | 17 |
| `vijayawada ` | `vijayawada` | Vijayawada | 17 | 17 |
| `Visakhapatnam` | `visakhapatnam` | Visakhapatnam | 468 | 461 |
| `Vizag` | `vizag` | Visakhapatnam | 29 | 29 |
| `Visakhapatnam ` | `visakhapatnam` | Visakhapatnam | 25 | 25 |
| `VISAKHAPATNAM` | `visakhapatnam` | Visakhapatnam | 21 | 21 |
| `visakhapatnam` | `visakhapatnam` | Visakhapatnam | 19 | 19 |
| `Guntur` | `guntur` | Guntur | 6 | 6 |
| Warangal (0 orders) | `warangal` | Warangal | 0 | 0 |
| **Total** | | | **1,621** | **1,600** |

Status spelling breakdown (raw 1,621 / after dedup 1,600):
- `delivered` (canonical): 1,233 / 1,217; `DELIVERED`: 102 / 101; `Delivered`: 61 / 60; `delivered `: 59 / 56 -> **delivered**
- `cancelled` (canonical): 134 / 134; `Cancelled`: 10 / 10; `Canceled`: 9 / 9; `cancelled `: 8 / 8; `CANCELLED`: 5 / 5 -> **cancelled**

## 4. Quarantine Table (13 Rows)

None of the quarantined rows appeared in the 21 duplicate pairs.

| order_id | store_code | Raw `city` | Raw `order_date` | Raw `order_value` | Raw `status` | Quarantine Reason |
|---:|---|---|---|---|---|---|
| 21588 | 041 | `HYDERABAD` | `01/08/2026` | `-1150` | `delivered` | negative order_value |
| 21589 | 043 | `Hyderabad ` | `2026-11-24` | `-420` | `delivered` | negative order_value |
| 21590 | 042 | `Hyderabad` | `2026-08-02` | `-2300` | `delivered` | negative order_value |
| 21591 | 061 | `Visakhapatnam` | `2026-11-05` | `-760` | `delivered` | negative order_value |
| 21592 | 043 | `Hyderabad` | `08/09/2026` | `-980` | `cancelled` | negative order_value |
| 21593 | 062 | `Visakhapatnam` | `2026-11-15` | `9900000` | `Canceled` | order_value > 100000 |
| 21594 | 041 | `hyderabad` | `05/09/2026` | `9900000` | `DELIVERED` | order_value > 100000 |
| 21595 | 051 | `Vijayawada` | `2026-11-25` | *(blank)* | `cancelled` | blank order_value |
| 21596 | 041 | `Hyderabad` | `2026-11-06` | *(blank)* | `delivered` | blank order_value |
| 21597 | 062 | `Visakhapatnam` | `2026-08-02` | *(blank)* | `cancelled` | blank order_value |
| 21598 | 042 | `Hyderabad` | `2026-08-16` | *(blank)* | `DELIVERED` | blank order_value |
| 21599 | 061 | `Vizag` | `2026-11-26` | *(blank)* | `delivered` | blank order_value |
| 21600 | 042 | `Hyderabad` | `01/09/2026` | *(blank)* | `DELIVERED` | blank order_value |

## 5. Validation Row (Before vs After)

Measured on the `order_value` column (and `order_id` for duplicates).

| Metric | Before Cleaning (Raw, 1,621 rows) | After Cleaning (Clean, 1,587 rows) | Formula / Check |
|---|---:|---:|---|
| `COUNT` (plain numeric values) | 1,187 | 1,587 | `=COUNT(order_value)` — raw text values with `₹`/`,` are not counted as numbers |
| `COUNTA` (non-blank cells) | 1,615 | 1,587 | `=COUNTA(order_value)` |
| Negatives (`< 0`) | 5 | 0 | `=COUNTIF(order_value, "<0")` |
| Above 100,000 (`> 100000`) | 2 | 0 | `=COUNTIF(order_value, ">100000")` |
| Blanks | 6 | 0 | `=COUNTBLANK(order_value)` |
| Duplicate `order_id` rows | 21 | 0 | `=COUNTA(order_id) - COUNTUNIQUE(order_id)` |
| Out-of-range ratings (`<1` or `>5`) | 9 | 0 | Replaced with blank (`NULL`) |

## 6. Control Totals (All Clean Orders)

| Metric | Value | Notes |
|---|---:|---|
| Clean orders | 1,587 | `order_id` 20001 to 21587 |
| Delivered orders | 1,425 | 89.8% of clean orders |
| Cancelled orders | 162 | 10.2% of clean orders (`162 / 1587 * 100 = 10.2079%`) |
| Delivered revenue (INR) | 1,249,809 | Sum of `order_value` where `status = 'delivered'` |
| Value lost to cancellations (INR) | 133,486 | Sum of `order_value` where `status = 'cancelled'` |
| Total clean order value (INR) | 1,383,295 | `1,249,809 + 133,486 = 1,383,295` |
| Mean order value (INR) | 871.64 | `1,383,295 / 1,587 = 871.6415` |
| Median order value (INR) | 596 | Middle value (rank 794 of 1,587) |
| Min / Max order value (INR) | 180 / 52,400 | Max is valid unregistered delivered order `20932` at store `042` |

Why mean (INR 871.64) exceeds median (INR 596): order values are right-skewed and include one large valid unregistered delivered order (`order_id = 20932`, INR 52,400 on `2026-10-17` at Ameerpet Mart `042`). Excluding `20932` would lower the mean noticeably while barely changing the median; per the ground rules, it stays in all totals because `52,400 <= 100,000`.

## 7. City by Status Pivot (Clean Orders)

| City | Delivered | Cancelled | Total Orders | Cancellation Rate (%) |
|---|---:|---:|---:|---:|
| Guntur | 3 | 3 | 6 | 50.0% *(below 20-order threshold; not ranked)* |
| Hyderabad | 575 | 68 | 643 | 10.6% |
| Vijayawada | 346 | 41 | 387 | 10.6% |
| Visakhapatnam | 501 | 50 | 551 | 9.1% |
| Warangal | 0 | 0 | 0 | — *(no orders yet)* |
| **Total** | **1,425** | **162** | **1,587** | **10.2%** |

## 8. Raw Count Reconciliation

| Step | Count | Running Total | Diff vs `ops.db` |
|---|---:|---:|---:|
| Raw rows in `orders_raw.csv` | 1,621 | 1,621 | — |
| Less: exact duplicate `order_id` rows removed | -21 | 1,600 | — |
| Less: quarantined `order_value` rows (5 neg, 2 > 100,000, 6 blank) | -13 | 1,587 | — |
| **Clean orders produced** | | **1,587** | **0** |
| Row-by-row field match: cleaned CSV vs `ops.db.orders` | 1,587 / 1,587 | | **0 mismatches** |

All 21 duplicate `order_id`s removed: `20052`, `20089`, `20174`, `20182`, `20319`, `20336`, `20343`, `20373`, `20429`, `20446`, `20485`, `20752`, `20841`, `21012`, `21044`, `21061`, `21074`, `21154`, `21210`, `21269`, `21355`.
