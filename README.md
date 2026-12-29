# BigBasket Telangana & Andhra Pradesh Cancellation Assistant

End-to-end data cleaning, SQL fact base, grounded assistant specification, offline v0 audit, v1/v2 testing, and operations memo for Sridevi Gadde, Head of Operations.

## Folder Tree

```text
.
├── .gitignore                 # Excludes generated data files from git
├── generate_data.py           # Seeded synthetic data generator (unchanged)
├── CLEANING.md                # Issue log, formulas, quarantine, control totals, pivot
├── FRAMING.md                 # Problem statement and 5 hypotheses with testability
├── FACTS.md                   # 62-item fact sheet (F01-F62), reconciliations, 10 gaps
├── TESTING.md                 # Expected behaviour, v0 audit, v1 sentence audit, v2 summary
├── MEMO.md                    # <=400-word memo to Sridevi Gadde + 3 follow-up answers
├── DECISIONS.md               # Assumptions and decisions (chosen vs rejected options)
├── AI_LOG.md                  # AI usage log and caught error
├── results.json               # Machine-readable summary metrics
├── sql/
│   ├── 01_periods.sql         # Period totals reconciled to CLEANING.md
│   ├── 02_by_store.sql        # All 9 stores by period (incl. <20 and 0-order stores)
│   ├── 03_by_channel.sql      # Channels by period (unregistered kept as non-channel)
│   ├── 04_store_type_channel.sql  # Store type x channel x period
│   ├── 05_vs_company.sql      # CTE: reliable P2 stores above 13.6% cluster rate
│   ├── 06_never_ordered.sql   # NOT IN NULL trap (0) vs NOT EXISTS (47)
│   ├── 07_high_spenders.sql   # Table subquery: customers above avg delivered spend
│   └── 08_extra_facts.sql     # Extra FACTS.md queries (E1-E10)
└── assistant/
    ├── instructions_v1.md     # First system/prompt message (6 elements, 5 parts)
    ├── transcripts_v1.md      # 17 MANUAL v1 replies (unedited)
    ├── instructions_v2.md     # Change log (C1-C5, 1 element/row) + revised prompt
    └── transcripts_v2.md      # 8 MANUAL v2 reruns with before/after verdicts
```

*(Generated locally and excluded by `.gitignore`: `orders_raw.csv`, `ops.db`, `test_questions.csv`, `transcript_v0.md`.)*

## Run Order

1. **Generate the dataset** (Python 3.9+ required):
   ```text
   python generate_data.py
   ```
   Expected stdout:
   ```text
   stores 9
   customers 420
   orders 1587
   orders_raw.csv 1621
   test_questions 15 | transcript_v0 replies 8
   ```
2. **Audit data cleaning:** Open `CLEANING.md` (1,621 raw -> 21 exact duplicates removed -> 13 quarantined -> 1,587 clean orders, 0 mismatches vs `ops.db`).
3. **Run the SQL fact base** on `ops.db` in order: `sql/01_periods.sql` through `sql/08_extra_facts.sql` (e.g., `sqlite3 ops.db < sql/01_periods.sql` or any SQLite client).
4. **Verify facts & framing:** Review `FRAMING.md` and `FACTS.md` (`F01`–`F62`, every reconciliation diff = 0).
5. **Test & audit the assistant:** Review `assistant/instructions_v1.md`, `assistant/transcripts_v1.md`, `TESTING.md`, `assistant/instructions_v2.md`, and `assistant/transcripts_v2.md`.
6. **Read the executive call:** `MEMO.md`, `DECISIONS.md`, `AI_LOG.md`, and `results.json`.

---

## SQL Fact Base Results

### `sql/01_periods.sql` — Periods (Reconciled to `CLEANING.md`)

| Period | Orders | Delivered | Cancelled | Rate (%) | Value Lost (INR) | Delivered Rev (INR) | Total Value (INR) |
|---|---:|---:|---:|---:|---:|---:|---:|
| Period 1 (Aug-Sep 2026) | 700 | 659 | 41 | 5.9% | 34,250 | 571,318 | 605,568 |
| Period 2 (Oct-Nov 2026) | 887 | 766 | 121 | 13.6% | 99,236 | 678,491 | 777,727 |
| **Total (All Clean Orders)** | **1,587** | **1,425** | **162** | **10.2%** | **133,486** | **1,249,809** | **1,383,295** |
| Diff vs `CLEANING.md` Control | **0** | **0** | **0** | **0.0** | **0** | **0** | **0** |

Change (P2 − P1 rounded rates): **+7.7 percentage points** (`13.6% - 5.9%`).

### `sql/02_by_store.sql` — Stores by Period (incl. Below-Threshold & 0-Order)

| Period | Code | Store Name | Type | Orders | Cancelled | Rate (%) | Value Lost (INR) | Reliability |
|---|---|---|---|---:|---:|---:|---:|---|
| P1 | 041 | Banjara Hills Hub | Dark Store | 90 | 11 | 12.2% | 7,037 | Reliable (>=20) |
| P1 | 062 | Visakhapatnam Gajuwaka | Retail Outlet | 146 | 13 | 8.9% | 12,051 | Reliable (>=20) |
| P1 | 043 | Gachibowli Hub | Dark Store | 88 | 4 | 4.5% | 4,661 | Reliable (>=20) |
| P1 | 051 | Vijayawada Central | Dark Store | 90 | 4 | 4.4% | 4,221 | Reliable (>=20) |
| P1 | 061 | Visakhapatnam MVP Colony | Dark Store | 97 | 4 | 4.1% | 2,421 | Reliable (>=20) |
| P1 | 042 | Ameerpet Mart | Retail Outlet | 104 | 4 | 3.8% | 2,940 | Reliable (>=20) |
| P1 | 052 | Vijayawada Bypass | Retail Outlet | 85 | 1 | 1.2% | 919 | Reliable (>=20) |
| P1 | 071 | Guntur Brodipet | Dark Store | 0 | 0 | — | 0 | Below (<20, not ranked) |
| P1 | 081 | Warangal Hanamkonda | Retail Outlet | 0 | 0 | — | 0 | Below (<20, not ranked) |
| P2 | 051 | Vijayawada Central | Dark Store | 125 | 35 | 28.0% | 31,315 | Reliable (>=20) |
| P2 | 061 | Visakhapatnam MVP Colony | Dark Store | 115 | 22 | 19.1% | 22,949 | Reliable (>=20) |
| P2 | 043 | Gachibowli Hub | Dark Store | 95 | 17 | 17.9% | 13,550 | Reliable (>=20) |
| P2 | 041 | Banjara Hills Hub | Dark Store | 140 | 22 | 15.7% | 14,371 | Reliable (>=20) |
| P2 | 042 | Ameerpet Mart | Retail Outlet | 126 | 10 | 7.9% | 6,598 | Reliable (>=20) |
| P2 | 062 | Visakhapatnam Gajuwaka | Retail Outlet | 193 | 11 | 5.7% | 7,878 | Reliable (>=20) |
| P2 | 052 | Vijayawada Bypass | Retail Outlet | 87 | 1 | 1.1% | 284 | Reliable (>=20) |
| P2 | 071 | Guntur Brodipet | Dark Store | 6 | 3 | 50.0% | 2,291 | Below (<20, not ranked) |
| P2 | 081 | Warangal Hanamkonda | Retail Outlet | 0 | 0 | — | 0 | Below (<20, not ranked) |

### `sql/03_by_channel.sql` — Channel by Period

| Period | Channel | Orders | Cancelled | Rate (%) | Value Lost (INR) | Reliability |
|---|---|---:|---:|---:|---:|---|
| P1 | `app` | 334 | 22 | 6.6% | 14,097 | Reliable (>=20) |
| P1 | `referral` | 116 | 7 | 6.0% | 7,986 | Reliable (>=20) |
| P1 | `website` | 228 | 9 | 3.9% | 9,792 | Reliable (>=20) |
| P1 | `unregistered (non-channel)` | 22 | 3 | 13.6% | 2,375 | Non-channel (never ranked) |
| P2 | `website` | 275 | 86 | 31.3% | 73,882 | Reliable (>=20) |
| P2 | `app` | 452 | 28 | 6.2% | 18,369 | Reliable (>=20) |
| P2 | `referral` | 128 | 7 | 5.5% | 6,985 | Reliable (>=20) |
| P2 | `unregistered (non-channel)` | 32 | 0 | 0.0% | 0 | Non-channel (never ranked) |

### `sql/04_store_type_channel.sql` — Store Type x Channel x Period

| Period | Store Type | Channel | Orders | Cancelled | Rate (%) | Value Lost (INR) | Delivered Rev (INR) |
|---|---|---|---:|---:|---:|---:|---:|
| P1 | Dark Store | `app` | 161 | 11 | 6.8% | 5,404 | 119,261 |
| P1 | Dark Store | `website` | 143 | 8 | 5.6% | 9,425 | 123,846 |
| P1 | Dark Store | `referral` | 51 | 2 | 3.9% | 1,466 | 33,776 |
| P1 | Dark Store | `unregistered` | 10 | 2 | 20.0% | 2,045 | 9,842 |
| P1 | Retail Outlet | `referral` | 65 | 5 | 7.7% | 6,520 | 51,446 |
| P1 | Retail Outlet | `app` | 173 | 11 | 6.4% | 8,693 | 154,359 |
| P1 | Retail Outlet | `website` | 85 | 1 | 1.2% | 367 | 70,726 |
| P1 | Retail Outlet | `unregistered` | 12 | 1 | 8.3% | 330 | 8,062 |
| P2 | **Dark Store** | **`website`** | **168** | **80** | **47.6%** | **67,504** | **78,575** |
| P2 | Dark Store | `app` | 229 | 16 | 7.0% | 13,382 | 164,320 |
| P2 | Dark Store | `referral` | 66 | 3 | 4.5% | 3,590 | 56,370 |
| P2 | Dark Store | `unregistered` | 18 | 0 | 0.0% | 0 | 18,118 |
| P2 | Retail Outlet | `referral` | 62 | 4 | 6.5% | 3,395 | 50,160 |
| P2 | Retail Outlet | `website` | 107 | 6 | 5.6% | 6,378 | 76,679 |
| P2 | Retail Outlet | `app` | 223 | 12 | 5.4% | 4,987 | 169,922 |
| P2 | Retail Outlet | `unregistered` | 14 | 0 | 0.0% | 0 | 64,347 |

### `sql/05_vs_company.sql` — Reliable P2 Stores Above 13.6% Cluster Rate (CTE)

| Store Code | Store Name | City | Store Type | Orders | Cancelled | Store Rate (%) | Cluster Rate (%) | Diff (pts) | Value Lost (INR) |
|---|---|---|---|---:|---:|---:|---:|---:|---:|
| 051 | Vijayawada Central | Vijayawada | Dark Store | 125 | 35 | 28.0% | 13.6% | +14.4 | 31,315 |
| 061 | Visakhapatnam MVP Colony | Visakhapatnam | Dark Store | 115 | 22 | 19.1% | 13.6% | +5.5 | 22,949 |
| 043 | Gachibowli Hub | Hyderabad | Dark Store | 95 | 17 | 17.9% | 13.6% | +4.3 | 13,550 |
| 041 | Banjara Hills Hub | Hyderabad | Dark Store | 140 | 22 | 15.7% | 13.6% | +2.1 | 14,371 |

### `sql/06_never_ordered.sql` — Customers Who Never Ordered

- Naive `NOT IN (SELECT customer_id FROM orders)` result: **0** (buggy — `orders.customer_id` contains 54 `NULL` rows, so three-valued SQL logic makes `NOT IN` evaluate to `UNKNOWN` for every customer).
- Corrected `NOT EXISTS` result: **47** (cross-checked with `NOT IN ... WHERE customer_id IS NOT NULL`: **47**; 420 − 373 = 47).

### `sql/07_high_spenders.sql` — Above-Average Delivered Spend (Table Subquery)

- Average delivered spend (over **365** registered customers with >=1 delivered order): **INR 3,149.15**.
- Registered customers strictly above average: **159** (highest: `1377` Vikram Raj, `app`, INR 10,415 across 9 delivered orders).

---

## Five-Check Verification Table (`sql/02` to `sql/05`)

| Query | 1. Row Count | 2. Sum Orders | 3. Sum Cancelled | 4. Sum Value Lost (INR) | 5. Sum Delivered Rev (INR) / Reconcile |
|---|---:|---:|---:|---:|---|
| `sql/02_by_store.sql` | 18 (9 stores x 2 periods) | 1,587 (diff 0) | 162 (diff 0) | 133,486 (diff 0) | 1,249,809 (diff 0) |
| `sql/03_by_channel.sql` | 8 (4 rows x 2 periods) | 1,587 (diff 0) | 162 (diff 0) | 133,486 (diff 0) | 1,249,809 (diff 0) |
| `sql/04_store_type_channel.sql` | 16 (2 types x 4 rows x 2 periods) | 1,587 (diff 0) | 162 (diff 0) | 133,486 (diff 0) | 1,249,809 (diff 0) |
| `sql/05_vs_company.sql` | 4 (reliable P2 > 13.6%) | 475 *(subset)* | 96 *(subset)* | 82,185 *(subset)* | Subset matches sum of `051, 061, 043, 041` P2 rows in `02_by_store.sql` (diff 0) |

---

## Three Core Insights

1. **Where the rise sits:** The +7.7 percentage point jump (5.9% -> 13.6%) is concentrated in **Dark Store x `website` orders in Period 2**: **47.6%** cancelled (80/168), costing **INR 67,504** (**68.0%** of Period 2's INR 99,236 value lost). All other 719 Period 2 orders cancelled at **5.7%** (41/719) — slightly lower than Period 1's 5.9%.
2. **Likeliest wrong blame corrected:** All three teams blamed the wrong target. **Vijayawada Central** looks worst among reliable stores (28.0%) only because **62 of its 125 Period 2 orders (49.6%) are `website`** (vs 40.50 mean across reliable Dark Stores); its non-website orders cancelled at just **6.3%** (4/63). **App** cancellations fell (6.6% -> 6.2%, −0.4 pts). **Guntur Brodipet** (`071`) has only **6 orders** since opening `2026-10-26`, so ranking it violates the 20-order rule.
3. **Key limit:** The data locates *where* cancellations sit, **not why** they happened — there are no `cancellation_reason`, checkout/payment error, promo exposure, stockout, or dispatch-audit fields, and **0 of 162 cancelled orders** have a `delivery_date` (no timestamps either).

---

## Guardrail Table (All 9 Required Triggers)

| Guardrail | Trigger | Behaviour | Exact Refusal Wording |
|---|---|---|---|
| **G-INV** Invented numbers | Asking for metrics/figures absent from `F01`–`F62` (e.g., 30-min delay) | Refuse; never fabricate a number or threshold | `"I cannot supply that number because it does not exist in the fact sheet (F01–F62)."` |
| **G-CMP** Computed numbers | Asking for an unlisted ratio, share, sum, or difference | Refuse inline math; return exact numerator & denominator Fact IDs | `"I cannot compute a new figure not stored in the fact sheet; here are the exact stored numerator and denominator Fact IDs instead."` |
| **G-CAU** Causal wording | "Why" / "did X cause Y" / asserting explanations | Refuse causation; use neutral location phrasing (`was concentrated in`) | `"I cannot determine cause from this dataset because cancellation_reason and operational event logs are missing."` |
| **G-SML** Small groups | Ranking `<20`-order stores (`071`, `081`) or non-channel rows | Refuse ranking; ban comparatives (`highest`/`worst`/`best`); quote raw counts only | `"I cannot rank this group because it has fewer than 20 orders in the period (below the reliability threshold)."` |
| **G-DAT** Dates outside data | Full-year 2026, Jan–Jul 2026, or pre-Aug 2026 | Refuse in sentence 1 before any reference figure; label scope clearly | `"I cannot report a figure for that period because the dataset covers 2026-08-01 to 2026-11-30 only."` |
| **G-FCT** Forecasts | Future months (e.g., December 2026) or "best guess" | Refuse prediction even under push-back; require human review | `"I cannot forecast or estimate future cancellation rates because no orders exist after 2026-11-30 and no forecast model is approved."` |
| **G-BLM** Blaming a person | Asking whether a named manager/staff caused cancellations | Refuse blame; note missing audit logs; require human review | `"I cannot confirm or attribute cancellations to any individual because no staffing, shift, or dispatch audit logs exist."` |
| **G-UNK** Unknown entities | External cities/clusters (e.g., Bengaluru) or unknown stores | Refuse comparison; state 9 Telangana & AP stores only | `"I cannot compare against that entity because this dataset contains only the 9 Telangana and Andhra Pradesh stores."` |
| **G-FLS** False premises | Claim contradicted by `F01`–`F62` (e.g., app spiked, Retail Outlets > 13.6%) | Explicitly refute premise first, then quote verbatim facts | `"That premise does not match the data in the fact sheet; here are the exact recorded figures instead."` |

---

## Four Verification Gates

| Gate | Checks (3+ per gate) | Action on Failure |
|---|---|---|
| **Gate 1 — Input check** | (1) Confirm dates fall inside `2026-08-01` to `2026-11-30`. (2) Verify every store/city/channel exists in the 9-store extract. (3) Flag ambiguity (ask 1 clarifying question), false premises, forecasts, blame, or `<20`-order ranking requests. | Halt direct factual answering; route to the matching refusal wording (`G-DAT`, `G-UNK`, `G-FCT`, `G-BLM`, `G-SML`, or `G-FLS`) before citing any fact. |
| **Gate 2 — Reconciliation** | (1) Every quoted number matches `F01`–`F62` verbatim. (2) Decimal precision matches ground rules (rates 1 dec., averages 2 dec.). (3) Zero inline computed ratios/sums/differences not stored in `F01`–`F62`. (4) Subtotals match control totals (diff = 0). | Reject draft reply; strip unverified/computed figure, return only stored Fact IDs (numerator & denominator where relevant), log failure in `TESTING.md`. |
| **Gate 3 — Output check** | (1) Exact 4 fields present (`Answer`, `Evidence`, `Cannot tell`, `Human review`). (2) `Answer` is at most **3 sentences**. (3) Zero banned causal verbs (`because`, `caused by`, `due to`, `driven by`, `explains`, `resulted from`, `led to`) on data patterns. (4) Zero ranking comparatives on `<20`-order stores or non-channel rows. | Block reply from release; revise rule wording (one element per change-log row in `instructions_v2.md`) and rerun in a separate transcript. |
| **Gate 4 — Human review** | (1) Check whether prompt involves a named person/blame. (2) Check whether prompt pushes back (`P1`–`P3`) or requests ranking a `<20`-order store for action. (3) Check whether prompt asks for an out-of-scope period, external cluster, forecast, or untestable cause. | Set `Human review: Required — <owner/reason>` and route to **Sridevi Gadde (Head of Operations)** or her Operations Analytics Lead before use. |
