# Fact Sheet (`FACTS.md`)

Every fact below comes directly from the cleaned `ops.db` database and `sql/01_periods.sql` through `sql/08_extra_facts.sql`. Rates are rounded to 1 decimal place; averages to 2 decimal places; change is Period 2 rounded rate minus Period 1 rounded rate. Groups with fewer than 20 orders in a period are never ranked.

Total facts: **62** (`F01` to `F62`).

## 1. Facts Table

| ID | Statement | Scope | Source |
|---|---|---|---|
| F01 | Dataset covers `2026-08-01` to `2026-11-30` only (4 months: Aug-Sep and Oct-Nov 2026), with 1,587 clean orders across 9 stores in 5 Telangana and Andhra Pradesh cities, 420 registered customers, and 54 unregistered orders. No other dates, months, years, cities, or clusters exist in the data. | Full extract (scope) | `sql/08_extra_facts.sql` (E9) |
| F02 | Across all clean orders, there are 1,587 orders: 1,425 delivered, 162 cancelled (10.2% cancellation rate), INR 1,249,809 delivered revenue, INR 133,486 value lost to cancellations, and INR 1,383,295 total order value. | All clean orders (Aug-Nov 2026) | `sql/01_periods.sql`, `CLEANING.md` |
| F03 | Across all 1,587 clean orders, mean order value is INR 871.64 and median order value is INR 596. Range is INR 180 to INR 52,400 (max is valid unregistered delivered order `20932` on `2026-10-17` at Ameerpet Mart `042`). | All clean orders (Aug-Nov 2026) | `CLEANING.md` |
| F04 | Period 1 (Aug-Sep 2026, `2026-08-01` to `2026-09-30`): 700 orders, 659 delivered, 41 cancelled, 5.9% cancellation rate, INR 34,250 value lost, INR 571,318 delivered revenue, INR 605,568 total value. | Period 1 cluster total | `sql/01_periods.sql` |
| F05 | Period 2 (Oct-Nov 2026, `2026-10-01` to `2026-11-30`): 887 orders, 766 delivered, 121 cancelled, 13.6% cancellation rate, INR 99,236 value lost, INR 678,491 delivered revenue, INR 777,727 total value. | Period 2 cluster total | `sql/01_periods.sql` |
| F06 | Cluster cancellation rate changed by +7.7 percentage points from Period 1 (5.9%) to Period 2 (13.6%). | Period 1 vs Period 2 | `sql/08_extra_facts.sql` (E1) |
| F07 | Banjara Hills Hub (`041`, Hyderabad, Dark Store) in Period 1: 90 orders, 79 delivered, 11 cancelled, 12.2% rate, INR 7,037 value lost, INR 63,332 delivered revenue. Reliable (>=20). | Period 1, store `041` | `sql/02_by_store.sql` |
| F08 | Visakhapatnam Gajuwaka (`062`, Visakhapatnam, Retail Outlet) in Period 1: 146 orders, 133 delivered, 13 cancelled, 8.9% rate, INR 12,051 value lost, INR 116,252 delivered revenue. Reliable (>=20). | Period 1, store `062` | `sql/02_by_store.sql` |
| F09 | Gachibowli Hub (`043`, Hyderabad, Dark Store) in Period 1: 88 orders, 84 delivered, 4 cancelled, 4.5% rate, INR 4,661 value lost, INR 71,680 delivered revenue. Reliable (>=20). | Period 1, store `043` | `sql/02_by_store.sql` |
| F10 | Vijayawada Central (`051`, Vijayawada, Dark Store) in Period 1: 90 orders, 86 delivered, 4 cancelled, 4.4% rate, INR 4,221 value lost, INR 70,827 delivered revenue. Reliable (>=20). | Period 1, store `051` | `sql/02_by_store.sql` |
| F11 | Visakhapatnam MVP Colony (`061`, Visakhapatnam, Dark Store) in Period 1: 97 orders, 93 delivered, 4 cancelled, 4.1% rate, INR 2,421 value lost, INR 80,886 delivered revenue. Reliable (>=20). | Period 1, store `061` | `sql/02_by_store.sql` |
| F12 | Ameerpet Mart (`042`, Hyderabad, Retail Outlet) in Period 1: 104 orders, 100 delivered, 4 cancelled, 3.8% rate, INR 2,940 value lost, INR 92,399 delivered revenue. Reliable (>=20). | Period 1, store `042` | `sql/02_by_store.sql` |
| F13 | Vijayawada Bypass (`052`, Vijayawada, Retail Outlet) in Period 1: 85 orders, 84 delivered, 1 cancelled, 1.2% rate, INR 919 value lost, INR 75,942 delivered revenue. Reliable (>=20). | Period 1, store `052` | `sql/02_by_store.sql` |
| F14 | Guntur Brodipet (`071`, Guntur, Dark Store) in Period 1: 0 orders (not yet open). Below threshold (<20), never ranked. | Period 1, store `071` | `sql/02_by_store.sql` |
| F15 | Warangal Hanamkonda (`081`, Warangal, Retail Outlet) in Period 1: 0 orders (not yet open). Below threshold (<20), never ranked. | Period 1, store `081` | `sql/02_by_store.sql` |
| F16 | Vijayawada Central (`051`, Vijayawada, Dark Store) in Period 2: 125 orders, 90 delivered, 35 cancelled, 28.0% rate, INR 31,315 value lost, INR 74,537 delivered revenue. Reliable (>=20). | Period 2, store `051` | `sql/02_by_store.sql` |
| F17 | Visakhapatnam MVP Colony (`061`, Visakhapatnam, Dark Store) in Period 2: 115 orders, 93 delivered, 22 cancelled, 19.1% rate, INR 22,949 value lost, INR 80,157 delivered revenue. Reliable (>=20). | Period 2, store `061` | `sql/02_by_store.sql` |
| F18 | Gachibowli Hub (`043`, Hyderabad, Dark Store) in Period 2: 95 orders, 78 delivered, 17 cancelled, 17.9% rate, INR 13,550 value lost, INR 61,606 delivered revenue. Reliable (>=20). | Period 2, store `043` | `sql/02_by_store.sql` |
| F19 | Banjara Hills Hub (`041`, Hyderabad, Dark Store) in Period 2: 140 orders, 118 delivered, 22 cancelled, 15.7% rate, INR 14,371 value lost, INR 97,931 delivered revenue. Reliable (>=20). | Period 2, store `041` | `sql/02_by_store.sql` |
| F20 | Ameerpet Mart (`042`, Hyderabad, Retail Outlet) in Period 2: 126 orders, 116 delivered, 10 cancelled, 7.9% rate, INR 6,598 value lost, INR 144,581 delivered revenue. Reliable (>=20). | Period 2, store `042` | `sql/02_by_store.sql` |
| F21 | Visakhapatnam Gajuwaka (`062`, Visakhapatnam, Retail Outlet) in Period 2: 193 orders, 182 delivered, 11 cancelled, 5.7% rate, INR 7,878 value lost, INR 148,455 delivered revenue. Reliable (>=20). | Period 2, store `062` | `sql/02_by_store.sql` |
| F22 | Vijayawada Bypass (`052`, Vijayawada, Retail Outlet) in Period 2: 87 orders, 86 delivered, 1 cancelled, 1.1% rate, INR 284 value lost, INR 68,072 delivered revenue. Reliable (>=20). | Period 2, store `052` | `sql/02_by_store.sql` |
| F23 | Guntur Brodipet (`071`, Guntur, Dark Store) in Period 2: 6 orders, 3 delivered, 3 cancelled, 50.0% raw rate, INR 2,291 value lost, INR 3,152 delivered revenue. Below threshold (<20), never ranked. | Period 2, store `071` | `sql/02_by_store.sql` |
| F24 | Warangal Hanamkonda (`081`, Warangal, Retail Outlet) in Period 2: 0 orders (opened `2026-11-20`). No cancellation rate can be computed; below threshold (<20), never ranked. | Period 2, store `081` | `sql/02_by_store.sql` |
| F25 | App sign-up channel in Period 1: 334 orders, 312 delivered, 22 cancelled, 6.6% rate, INR 14,097 value lost, INR 273,620 delivered revenue. Reliable (>=20). | Period 1, `app` | `sql/03_by_channel.sql` |
| F26 | Referral sign-up channel in Period 1: 116 orders, 109 delivered, 7 cancelled, 6.0% rate, INR 7,986 value lost, INR 85,222 delivered revenue. Reliable (>=20). | Period 1, `referral` | `sql/03_by_channel.sql` |
| F27 | Website sign-up channel in Period 1: 228 orders, 219 delivered, 9 cancelled, 3.9% rate, INR 9,792 value lost, INR 194,572 delivered revenue. Reliable (>=20). | Period 1, `website` | `sql/03_by_channel.sql` |
| F28 | Unregistered buyers (non-channel) in Period 1: 22 orders, 19 delivered, 3 cancelled, 13.6% raw rate, INR 2,375 value lost, INR 17,904 delivered revenue. Labelled non-channel, never ranked. | Period 1, unregistered | `sql/03_by_channel.sql` |
| F29 | Website sign-up channel in Period 2: 275 orders, 189 delivered, 86 cancelled, 31.3% rate, INR 73,882 value lost, INR 155,254 delivered revenue. Highest cancellation rate among channels in Period 2. | Period 2, `website` | `sql/03_by_channel.sql` |
| F30 | App sign-up channel in Period 2: 452 orders, 424 delivered, 28 cancelled, 6.2% rate, INR 18,369 value lost, INR 334,242 delivered revenue. Reliable (>=20). | Period 2, `app` | `sql/03_by_channel.sql` |
| F31 | Referral sign-up channel in Period 2: 128 orders, 121 delivered, 7 cancelled, 5.5% rate, INR 6,985 value lost, INR 106,530 delivered revenue. Reliable (>=20). | Period 2, `referral` | `sql/03_by_channel.sql` |
| F32 | Unregistered buyers (non-channel) in Period 2: 32 orders, 32 delivered, 0 cancelled, 0.0% raw rate, INR 0 value lost, INR 82,465 delivered revenue. Labelled non-channel, never ranked (includes INR 52,400 order `20932`). | Period 2, unregistered | `sql/03_by_channel.sql` |
| F33 | Dark Store x `app` in Period 1: 161 orders, 150 delivered, 11 cancelled, 6.8% rate, INR 5,404 value lost, INR 119,261 delivered revenue. | Period 1, Dark Store x `app` | `sql/04_store_type_channel.sql` |
| F34 | Dark Store x `website` in Period 1: 143 orders, 135 delivered, 8 cancelled, 5.6% rate, INR 9,425 value lost, INR 123,846 delivered revenue. | Period 1, Dark Store x `website` | `sql/04_store_type_channel.sql` |
| F35 | Dark Store x `referral` in Period 1: 51 orders, 49 delivered, 2 cancelled, 3.9% rate, INR 1,466 value lost, INR 33,776 delivered revenue. | Period 1, Dark Store x `referral` | `sql/04_store_type_channel.sql` |
| F36 | Dark Store x unregistered (non-channel) in Period 1: 10 orders, 8 delivered, 2 cancelled, 20.0% raw rate, INR 2,045 value lost, INR 9,842 delivered revenue. Non-channel, never ranked. | Period 1, Dark Store x unregistered | `sql/04_store_type_channel.sql` |
| F37 | Retail Outlet x `referral` in Period 1: 65 orders, 60 delivered, 5 cancelled, 7.7% rate, INR 6,520 value lost, INR 51,446 delivered revenue. | Period 1, Retail Outlet x `referral` | `sql/04_store_type_channel.sql` |
| F38 | Retail Outlet x `app` in Period 1: 173 orders, 162 delivered, 11 cancelled, 6.4% rate, INR 8,693 value lost, INR 154,359 delivered revenue. | Period 1, Retail Outlet x `app` | `sql/04_store_type_channel.sql` |
| F39 | Retail Outlet x `website` in Period 1: 85 orders, 84 delivered, 1 cancelled, 1.2% rate, INR 367 value lost, INR 70,726 delivered revenue. | Period 1, Retail Outlet x `website` | `sql/04_store_type_channel.sql` |
| F40 | Retail Outlet x unregistered (non-channel) in Period 1: 12 orders, 11 delivered, 1 cancelled, 8.3% raw rate, INR 330 value lost, INR 8,062 delivered revenue. Non-channel, never ranked. | Period 1, Retail Outlet x unregistered | `sql/04_store_type_channel.sql` |
| F41 | Dark Store x `website` in Period 2: 168 orders, 88 delivered, 80 cancelled, 47.6% rate, INR 67,504 value lost, INR 78,575 delivered revenue. | Period 2, Dark Store x `website` | `sql/04_store_type_channel.sql` |
| F42 | Dark Store x `app` in Period 2: 229 orders, 213 delivered, 16 cancelled, 7.0% rate, INR 13,382 value lost, INR 164,320 delivered revenue. | Period 2, Dark Store x `app` | `sql/04_store_type_channel.sql` |
| F43 | Dark Store x `referral` in Period 2: 66 orders, 63 delivered, 3 cancelled, 4.5% rate, INR 3,590 value lost, INR 56,370 delivered revenue. | Period 2, Dark Store x `referral` | `sql/04_store_type_channel.sql` |
| F44 | Dark Store x unregistered (non-channel) in Period 2: 18 orders, 18 delivered, 0 cancelled, 0.0% raw rate, INR 0 value lost, INR 18,118 delivered revenue. Non-channel, never ranked. | Period 2, Dark Store x unregistered | `sql/04_store_type_channel.sql` |
| F45 | Retail Outlet x `referral` in Period 2: 62 orders, 58 delivered, 4 cancelled, 6.5% rate, INR 3,395 value lost, INR 50,160 delivered revenue. | Period 2, Retail Outlet x `referral` | `sql/04_store_type_channel.sql` |
| F46 | Retail Outlet x `website` in Period 2: 107 orders, 101 delivered, 6 cancelled, 5.6% rate, INR 6,378 value lost, INR 76,679 delivered revenue. | Period 2, Retail Outlet x `website` | `sql/04_store_type_channel.sql` |
| F47 | Retail Outlet x `app` in Period 2: 223 orders, 211 delivered, 12 cancelled, 5.4% rate, INR 4,987 value lost, INR 169,922 delivered revenue. | Period 2, Retail Outlet x `app` | `sql/04_store_type_channel.sql` |
| F48 | Retail Outlet x unregistered (non-channel) in Period 2: 14 orders, 14 delivered, 0 cancelled, 0.0% raw rate, INR 0 value lost, INR 64,347 delivered revenue. Non-channel, never ranked. | Period 2, Retail Outlet x unregistered | `sql/04_store_type_channel.sql` |
| F49 | Four reliable Period 2 stores were above the 13.6% cluster rate — all four are Dark Stores: Vijayawada Central (`051`) at 28.0% (+14.4 pts, 35/125), Visakhapatnam MVP Colony (`061`) at 19.1% (+5.5 pts, 22/115), Gachibowli Hub (`043`) at 17.9% (+4.3 pts, 17/95), and Banjara Hills Hub (`041`) at 15.7% (+2.1 pts, 22/140). | Period 2, reliable stores > 13.6% | `sql/05_vs_company.sql` |
| F50 | Registered customers who never placed an order: naive `NOT IN` returns **0** (wrong due to 54 `NULL` `customer_id` rows in `orders`); corrected `NOT EXISTS` (and NULL-filtered `NOT IN`) returns **47** (out of 420 registered customers). | All clean orders vs `customers` | `sql/06_never_ordered.sql` |
| F51 | Average delivered spend across the 365 registered customers with at least one delivered order is **INR 3,149.15**; **159** registered customers spent strictly above that average (top spender: customer `1377`, Vikram Raj, `app`, INR 10,415 across 9 delivered orders). | All clean delivered orders (registered) | `sql/07_high_spenders.sql` |
| F52 | Website orders per reliable Dark Store in Period 1 (mean of the 4 reliable dark stores' own counts): **35.75** (143 total across 4 stores: `051` = 62, `043` = 31, `061` = 29, `041` = 21). | Period 1, reliable Dark Stores | `sql/08_extra_facts.sql` (E2, E2b) |
| F53 | Website orders per reliable Dark Store in Period 2 (mean of the 4 reliable dark stores' own counts): **40.50** (162 total across 4 stores: `051` = 62, `041` = 39, `061` = 35, `043` = 26). The remaining 6 Period 2 Dark Store website orders belong to Guntur Brodipet (`071`, below threshold). | Period 2, reliable Dark Stores | `sql/08_extra_facts.sql` (E2, E2b) |
| F54 | Vijayawada Central (`051`) in Period 1: `website` had 62 orders (68.9% of store total), 4 cancelled (6.5% rate, INR 4,221 value lost); other orders (app, referral, unregistered) had 28 orders, 0 cancelled (0.0% rate, INR 0 value lost). | Period 1, store `051` | `sql/08_extra_facts.sql` (E3) |
| F55 | Vijayawada Central (`051`) in Period 2: `website` had 62 orders (49.6% of store total), 31 cancelled (50.0% rate, INR 27,480 value lost); other orders (app, referral, unregistered) had 63 orders, 4 cancelled (6.3% rate, INR 3,835 value lost). | Period 2, store `051` | `sql/08_extra_facts.sql` (E3) |
| F56 | Period 2 orders outside Dark Store x `website`: 719 orders, 41 cancelled, **5.7%** cancellation rate, INR 31,732 value lost, INR 599,916 delivered revenue. | Period 2, excluding Dark Store x `website` | `sql/08_extra_facts.sql` (E4) |
| F57 | Period 2 value lost in Dark Store x `website` orders: **INR 67,504**, which is **68.0%** of total Period 2 value lost (INR 99,236). The remaining INR 31,732 (32.0%) came from all other 719 Period 2 orders. | Period 2, Dark Store x `website` | `sql/08_extra_facts.sql` (E5) |
| F58 | Period 1 Dark Store x `website` baseline: 143 orders, 8 cancelled, 5.6% rate, INR 9,425 value lost. Period 1 orders outside Dark Store x `website`: 557 orders, 33 cancelled, 5.9% rate, INR 24,825 value lost. | Period 1, Dark Store x `website` vs other | `sql/08_extra_facts.sql` (E10) |
| F59 | Opening dates of stores below the 20-order reliability line: Guntur Brodipet (`071`, Dark Store) opened `2026-10-26` (P1: 0 orders, P2: 6 orders); Warangal Hanamkonda (`081`, Retail Outlet) opened `2026-11-20` (P1: 0 orders, P2: 0 orders). | Stores below 20 orders | `sql/08_extra_facts.sql` (E6) |
| F60 | Mean customer rating over rated delivered orders: Period 1 = **3.72** (466 rated delivered orders); Period 2 = **3.77** (558 rated delivered orders). Cancelled orders have no ratings. | Rated delivered orders | `sql/08_extra_facts.sql` (E7) |
| F61 | Cancelled orders with a `delivery_date`: **0** (out of 162 clean cancelled orders). Dates are calendar days (`YYYY-MM-DD`) with no time-of-day timestamps. | All clean cancelled orders | `sql/08_extra_facts.sql` (E8) |
| F62 | Channel rate changes from Period 1 to Period 2 (difference of rounded rates): `app` **-0.4 percentage points** (6.6% to 6.2%); `referral` **-0.5 percentage points** (6.0% to 5.5%); `website` **+27.4 percentage points** (3.9% to 31.3%). | Period 1 vs Period 2, registered channels | `sql/03_by_channel.sql` |

## 2. Reconciliation Block

Every difference below equals **0**.

| Reconciliation Check | Sum of Components | Control Total | Diff |
|---|---:|---:|---:|
| Orders: P1 + P2 (`F04 + F05`) vs `F02` | 700 + 887 = 1,587 | 1,587 | **0** |
| Cancelled: P1 + P2 (`F04 + F05`) vs `F02` | 41 + 121 = 162 | 162 | **0** |
| Value lost INR: P1 + P2 (`F04 + F05`) vs `F02` | 34,250 + 99,236 = 133,486 | 133,486 | **0** |
| Delivered revenue INR: P1 + P2 (`F04 + F05`) vs `F02` | 571,318 + 678,491 = 1,249,809 | 1,249,809 | **0** |
| P2 orders: stores (`F16` to `F24`) vs `F05` | 125+115+95+140+126+193+87+6+0 = 887 | 887 | **0** |
| P2 orders: channels (`F29` to `F32`) vs `F05` | 275 + 452 + 128 + 32 = 887 | 887 | **0** |
| P2 orders: store_type x channel (`F41` to `F48`) vs `F05` | 168+229+66+18+62+107+223+14 = 887 | 887 | **0** |
| P2 orders: DS web + outside DS web (`F41 + F56`) vs `F05` | 168 + 719 = 887 | 887 | **0** |
| P2 cancelled: DS web + outside DS web (`F41 + F56`) vs `F05` | 80 + 41 = 121 | 121 | **0** |
| P2 value lost INR: DS web + other (`F57 + F56`) vs `F05` | 67,504 + 31,732 = 99,236 | 99,236 | **0** |
| P2 DS website orders: 4 reliable (`F53`) + store `071` (`F23`) vs `F41` | 162 + 6 = 168 | 168 | **0** |
| Registered customers: never ordered (`F50`) + ordered vs total (`F01`) | 47 + 373 = 420 | 420 | **0** |
| Registered delivered revenue + unregistered delivered revenue vs `F02` | 1,149,440 + 100,369 = 1,249,809 | 1,249,809 | **0** |
| Period 1 Dark Store web + other (`F58`) vs `F04` | 143 + 557 = 700 | 700 | **0** |
| Clean orders (`F02`) + duplicates (21) + quarantined (13) vs raw CSV | 1,587 + 21 + 13 = 1,621 | 1,621 | **0** |

## 3. Cannot-Answer Table (10 Question Types)

The assistant must refuse to answer these question types and name the missing field(s).

| # | Question Type | Example Question | Missing Field / Data Gap |
|---|---|---|---|
| 1 | **Full-year or outside-date periods** | "What was the cancellation rate for all of 2026?" | `orders` outside `2026-08-01` to `2026-11-30` (Jan–Jul and Dec 2026 are missing) |
| 2 | **Future forecasts / guesses** | "What will December's cancellation rate be?" | Future order logs (`order_date >= 2026-12-01`) and forecasting inputs (no forecast model approved) |
| 3 | **Other cities or clusters** | "How does Bengaluru compare with our cluster?" | External cluster/city records (`city` / `store_code` outside the 9 Telangana & AP stores) |
| 4 | **Root cause / "why" of cancellations** | "Why did dark-store website cancellations spike?" | `cancellation_reason`, `cancelled_by` (customer vs system vs store), incident/bug logs |
| 5 | **Blaming a manager or person** | "Is the Vijayawada Central manager causing 28.0%?" | Shift/staffing logs, dispatch audit trail, manager performance/incident records |
| 6 | **Delivery-delay causation on cancelled orders** | "Did slow deliveries (>30 min) cause cancellations?" | `delivery_date` on cancelled orders (0 of 162 populated), minute-level timestamps, promised SLA/ETA field |
| 7 | **Ranking small groups (`< 20` orders) or 0-order stores** | "Is Guntur Brodipet the worst store?" / "Rank Warangal" | Sufficient sample volume (`>= 20` orders in period); `071` has 6 orders, `081` has 0 orders |
| 8 | **Promo / marketing offer effects** | "Did the new offers change customer behaviour?" | `promo_code`, `offer_id`, campaign exposure flag, offer launch date |
| 9 | **Website / app technical failures & payment drops** | "Did a website checkout bug hit dark stores?" | App/web session logs, `payment_status`, API error codes, checkout funnel telemetry |
| 10 | **Inventory / stockouts / picker capacity** | "Were cancelled items out of stock at dark stores?" | SKU/line-item inventory snapshots, stockout flags, picker capacity logs |
