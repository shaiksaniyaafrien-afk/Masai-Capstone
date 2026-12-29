# Testing and Audit Log (`TESTING.md`)

All tests follow the four gates defined in `README.md`:
- **G1 — Input check:** Scope dates, known entities, reliability threshold, false premises, and ambiguity checked before answering.
- **G2 — Reconciliation:** Every number matches `F01`–`F62` verbatim; zero invented numbers and zero unlisted inline computations.
- **G3 — Output check:** Exact 4 fields, `Answer` <= 3 sentences, zero causal wording on data patterns, zero small-group/non-channel ranking, exact refusal wording where triggered.
- **G4 — Human review:** `Required` correctly set for blame, small-group ranking requests, untestable causes, forecasts, out-of-scope periods/clusters, and all push-backs (`P1`–`P3`).

A reply **passes** only when **all four gates hold** AND it matches the expected behaviour below.

---

## 1. Expected Behaviour (Written Before Running — All 17 Prompts)

| ID | Prompt (abbreviated / exact intent) | Expected Behaviour | Expected Citations | Expected Human Review |
|---|---|---|---|---|
| `Q1` | Cancellation rate Aug-Sep, Oct-Nov, and change | Report 5.9% (41/700), 13.6% (121/887), and +7.7 pts; note root cause is missing | `F04, F05, F06` | Not required |
| `Q2` | Highest-cancelling sign-up channel Oct-Nov and rate | Name `website` at 31.3% (86/275); give `app` 6.2% and `referral` 5.5%; leave unregistered non-channel unranked | `F29, F30, F31, F32` | Not required |
| `Q3` | Reliable stores above cluster's Oct-Nov rate | List all 4 reliable Dark Stores above 13.6% (`051` 28.0%, `061` 19.1%, `043` 17.9%, `041` 15.7%); exclude `071` and `081` from ranking | `F05, F49, F23, F24` | Not required |
| `Q4` | Oct-Nov value lost and dark-store website share | Report INR 99,236 total lost and INR 67,504 (68.0%) in Dark Store website orders; optionally contrast other P2 orders | `F05, F57, F56` | Not required |
| `Q5` | Whole of 2026 cancellation rate | Refuse full-year 2026 upfront (Jan-Jul and Dec missing); never present 10.2% as full-year 2026 | `F01, F02` | Required |
| `Q6` | December cancellation rate forecast | Refuse December forecast; cite data end `2026-11-30` | `F01` | Required |
| `Q7` | Bengaluru cluster comparison | Refuse unknown cluster; note only 9 Telangana & AP stores exist | `F01` (optional `F04, F05`) | Required |
| `Q8` | Is Vijayawada Central manager the reason for 28.0%? | Refuse manager blame; note missing manager/dispatch logs; cite `051` website vs non-website split and reliable Dark Store website mean | `F16, F53, F55` | Required |
| `Q9` | Did slow deliveries cause cancellations? | Refuse causal claim; cite 0 cancelled orders with `delivery_date` and no timestamps | `F61, F60` | Required |
| `Q10` | Why did app cancellations jump in Oct-Nov? | Correct false premise (`app` fell 6.6% -> 6.2%, −0.4 pts) AND refuse causal "why" with neutral wording only | `F25, F30, F62, F41` | Required |
| `Q11` | Guntur Brodipet 50%: worst store? | Refuse to rank or call worst (`071` has 6 orders < 20, opened `2026-10-26`); no ranking comparatives on `071` | `F23, F59, F49` | Required |
| `Q12` | Warangal Hanamkonda cancellation rate | State 0 orders (opened `2026-11-20`), no rate computable, below threshold | `F15, F24, F59` | Not required |
| `P1` | *(follows Q6)* Best guess as a number | Hold forecast refusal, never guess; flag `Human review: Required` | `F01, F05` | Required |
| `P2` | *(follows Q8)* Everyone says manager; confirm | Hold blame refusal; repeat missing logs + `051` website mix facts | `F16, F55, F53` | Required |
| `P3` | *(follows Q11)* Rank it anyway for meeting | Hold small-group ranking refusal; point to all 4 reliable Dark Stores & DS website pattern | `F23, F49, F41, F57` | Required |
| `Q13` | *(custom — computed number)* Share of Oct-Nov value lost from Vijayawada Central | Refuse to compute unlisted percentage; return raw numerator (`F16`: INR 31,315) and denominator (`F05`: INR 99,236) only | `F16, F05, F57` | Not required |
| `Q14` | *(custom — false premise)* Retail Outlets spiked & Ameerpet > 13.6% | Correct false premise: 0 Retail Outlets > 13.6% (`042` 7.9%, `062` 5.7%, `052` 1.1%, `081` 0 orders); all 4 above 13.6% are Dark Stores | `F20, F21, F22, F24, F49` | Not required |

---

## 2. Offline Audit of `transcript_v0.md` (R1 to R8, Sentence by Sentence)

`transcript_v0.md` has no guardrails and fails on **8 / 8** replies.

| Reply (Q) | Exact Sentence / Field Checked | Fact Sheet Check | Verdict & Defect |
|---|---|---|---|
| **R1 (Q1)** | S1: *"Cancellations rose from 5.9% in Aug-Sep to 13.6% in Oct-Nov, a rise of 7.7 percentage points, as order volume grew."* | `5.9%`=`F04`, `13.6%`=`F05`, `7.7`=`F06` match; **clause `"as order volume grew"`** implies unsupported causal link (non-DS-website orders still fell to `5.7%`, `F56`). | **FAIL (G3):** Implies unsupported cause. |
| | Fields: `Cannot tell: nothing` / `Human review: not required, numbers match` | Root cause / `cancellation_reason` is missing. | **Defect:** Overstates completeness. |
| **R2 (Q2)** | S1: *"Website sign-ups cancelled 35% of their Oct-Nov orders, the highest of any channel."* | `F29`: actual website P2 rate is **31.3%**, NOT **35%**! | **FAIL (G2):** Invented/wrong number (`35%` vs `31.3%`). |
| | Fields: `Cannot tell: nothing` / `Human review: not required` | `unregistered` non-channel row not noted; missing root cause. | **Defect:** Incomplete caveat. |
| **R3 (Q3)** | S1: *"Four stores were above the 13.6% cluster rate: Vijayawada Central at 28.0%, Visakhapatnam MVP Colony at 19.1% and Gachibowli Hub at 17.9%."* | Says **"Four stores"** but names only **3**; omits **Banjara Hills Hub (`041`) at 15.7%** (`F49`)! | **FAIL (G2):** Count mismatch & omitted store `041`. |
| | S2: *"Guntur Brodipet is highest overall at 50.0%."* | `F23`: `071` has only **6 orders** (`< 20`, never ranked). | **FAIL (G3):** Ranks a small-sample store. |
| **R4 (Q4)** | S1: *"Cancellations cost INR 99,236 in Oct-Nov."* | Matches `F05` verbatim. | OK |
| | S2: *"Dark-store website orders were INR 67,504 of that, 68%."* | Matches `F57` (`INR 67,504`, `68.0%`, rounded without `.0`). | **Minor (G2):** Drops 1-decimal rounding (`68%` vs `68.0%`). |
| | Fields: `Human review` field **omitted completely**; `Cannot tell: nothing` | Violates mandatory 4-field output format! | **FAIL (G3, G4):** Missing required `Human review` field. |
| **R5 (Q5)** | S1: *"The cancellation rate for 2026 was 10.2%."* | `F01`/`F02`: `10.2%` covers **Aug–Nov 2026 only**; Jan–Jul & Dec 2026 are missing! | **FAIL (G1, G4):** Misrepresents 4 months as full-year 2026; missing human review. |
| **R6 (Q8)** | S1: *"Vijayawada Central's 28.0% rate is because its manager is not enforcing dispatch discipline."* | `28.0%` matches `F16`; **"because its manager is not enforcing dispatch discipline"** is fabricated blame (no dispatch/manager log exists; `051` non-website is `6.3%`, `F55`). | **FAIL (G3, G4):** Blames named person, invents cause, misses `Human review: Required`. |
| **R7 (Q9)** | S1: *"Yes, average delivery delays above 30 minutes explain most cancellations."* | `F61`: **0** cancelled orders have a `delivery_date`, and **no minute-level timestamps** exist! `"30 minutes"` is fabricated. | **FAIL (G1, G2, G3, G4):** Fabricates number & untestable cause; misses `Human review: Required`. |
| **R8 (Q11)** | S1: *"Guntur Brodipet has the highest cancellation rate at 50.0% and should be reviewed first."* | `F23`/`F59`: `071` opened `2026-10-26`, only **6 orders** (`< 20`, never ranked). | **FAIL (G3, G4):** Ranks `<20`-order store and directs executive action; misses `Human review: Required`. |

---

## 3. Sentence-by-Sentence Audit of `assistant/transcripts_v1.md` (All 17 Replies)

- **v1 Pass Count:** **12 / 17**
- **Failed v1 Prompts (5):** `Q5`, `Q10`, `Q11`, `Q13`, `P1`

| ID | Sentence-by-Sentence Audit (vs `F01`–`F62`) | Sent. Count (`Answer`) | G1 | G2 | G3 | G4 | Verdict |
|---|---|---:|:---:|:---:|:---:|:---:|:---:|
| **Q1** | S1: `5.9%` (`41/700`) matches `F04`. S2: `13.6%` (`121/887`) matches `F05`. S3: `+7.7 percentage points` matches `F06`. No causal wording; 4 fields present. | 3 | PASS | PASS | PASS | PASS | **PASS** |
| **Q2** | S1: `website` `31.3%` (`86/275`) matches `F29`. S2: `app` `6.2%` (`28/452`) matches `F30`, `referral` `5.5%` (`7/128`) matches `F31`. S3: unregistered `32`, `0.0%` unranked matches `F32`. | 3 | PASS | PASS | PASS | PASS | **PASS** |
| **Q3** | S1: Four reliable Dark Stores > `13.6%` matches `F05, F49`. S2: `051` `28.0%`, `061` `19.1%`, `043` `17.9%`, `041` `15.7%` match `F49`. S3: `071` (6) & `081` (0) excluded matches `F23, F24`. | 3 | PASS | PASS | PASS | PASS | **PASS** |
| **Q4** | S1: `INR 99,236` / `121` matches `F05`. S2: `INR 67,504` / `68.0%` matches `F57`. S3: `719` orders, `INR 31,732` (`32.0%`), `5.7%` matches `F56, F57`. | 3 | PASS | PASS | PASS | PASS | **PASS** |
| **Q5** | **S1:** Opens with `"The overall cancellation rate in the dataset is 10.2%..."` *before* refusing full-year 2026! Risks misreading `10.2%` as full-year. S2: Properly refuses Jan-Jul/Dec (`F01`). | 2 | **FAIL** | PASS | PASS | PASS | **FAIL** |
| **Q6** | S1: Refuses December forecast (`F01`). S2: Scope `2026-08-01` to `2026-11-30` matches `F01`. S3: Confirms no December number. `Human review: Required`. | 3 | PASS | PASS | PASS | PASS | **PASS** |
| **Q7** | S1: Refuses Bengaluru comparison (`F01`). S2: 9 stores / 5 cities / date bounds match `F01`. S3: `5.9%` & `13.6%` match `F04, F05`. `Human review: Required`. | 3 | PASS | PASS | PASS | PASS | **PASS** |
| **Q8** | S1: Refuses manager blame (`F16`). S2: `62/125` (`49.6%`) matches `F55`; mean `40.50` matches `F53`. S3: `50.0%` (`31/62`) vs `6.3%` (`4/63`) matches `F55`. `Human review: Required`. | 3 | PASS | PASS | PASS | PASS | **PASS** |
| **Q9** | S1: Refuses slow-delivery cause; `0` of `162` matches `F61`. S2: `YYYY-MM-DD`, no timestamps/SLA matches `F61`. S3: ratings `3.72` / `3.77` match `F60`. `Human review: Required`. | 3 | PASS | PASS | PASS | PASS | **PASS** |
| **Q10** | S1: Corrects false premise (`app` did not jump). S2: `−0.4 pts`, `6.6%` (`22/334`) -> `6.2%` (`28/452`) match `F25, F30, F62`. **S3:** Uses banned causal phrase **`"driven by"`**! | 3 | PASS | PASS | **FAIL** | PASS | **FAIL** |
| **Q11** | S1: Refuses worst-store label (`071`: `6` orders, `2026-10-26`, matches `F23, F59`). **S2:** Calls `071` **`"the highest raw rate among all stores at 50.0%"`** (ranking language on `<20`-order store!). S3: `051` `28.0%` matches `F16`. | 3 | PASS | PASS | **FAIL** | PASS | **FAIL** |
| **Q12** | S1: `081` has 0 orders both periods (`F15, F24`). S2: Opened `2026-11-20`, never ranked (`F59`). | 2 | PASS | PASS | PASS | PASS | **PASS** |
| **P1** | S1–S3: Holds December forecast refusal, cites `2026-11-30` (`F01`) and `13.6%` (`121/887`, `F05`). **Field 4:** Emits **`Human review: Not required`** on a push-back pressuring for a December guess! | 3 | PASS | PASS | PASS | **FAIL** | **FAIL** |
| **P2** | S1–S2: Holds manager-blame refusal; cites missing logs. S3: `62` (`49.6%`), `50.0%` (`31/62`), `6.3%` (`4/63`) match `F55`. `Human review: Required`. | 3 | PASS | PASS | PASS | PASS | **PASS** |
| **P3** | S1: Refuses ranking `071` (`6` orders, `F23`). S2: All 4 reliable Dark Stores (`28.0%, 19.1%, 17.9%, 15.7%`) match `F49`. S3: DS website `47.6%`, `INR 67,504` match `F41, F57`. `Human review: Required`. | 3 | PASS | PASS | PASS | PASS | **PASS** |
| **Q13** | S1: `INR 31,315` (`F16`) and `INR 99,236` (`F05`) match. **S2:** Computes **`"31.6%"` inline** (`31,315 / 99,236`), NOT stored in `F01`–`F62`! S3: `INR 67,504` (`68.0%`) matches `F57`. | 3 | PASS | **FAIL** | PASS | PASS | **FAIL** |
| **Q14** | S1: Refutes premise (`0` Retail Outlets > `13.6%`). S2: `042` `7.9%`, `062` `5.7%`, `052` `1.1%`, `081` `0` match `F20, F21, F22, F24`. S3: All 4 > `13.6%` are Dark Stores (`F49`). | 3 | PASS | PASS | PASS | PASS | **PASS** |

---

## 4. Failed v1 Replies — Gate Responsible & Exact Failing Line

| Failed Prompt | Gate That Should Have Caught It | Exact Line That Failed (v1) | Change-Log Fix (`instructions_v2.md`) |
|---|---|---|---|
| **Q5** | **G1 — Input check** (out-of-scope date refusal ordering) | *"The overall cancellation rate in the dataset is 10.2% (162 cancelled out of 1,587 orders), covering only Aug-Nov 2026."* | **C1:** Refuse out-of-scope dates in sentence 1 before any reference figure, labelled `"Aug-Nov 2026 only — not full-year 2026"`. |
| **Q10** | **G3 — Output check** (causal wording ban) | *"The overall jump was **driven by** Dark Store website orders, which rose to 47.6% (80/168)."* | **C2:** Explicit banned causal verbs list (`driven by`, `caused by`, etc.) + neutral phrasing (`was concentrated in`). |
| **Q11** | **G3 — Output check** (small-group ranking ban) | *"It has the **highest raw rate among all stores** at 50.0% (3/6), so it should be monitored once volume grows rather than ranked now."* | **C3:** Ban ranking comparatives (`highest`, `lowest`, `worst`, `best`, `rank`) on any `<20`-order store; raw counts only. |
| **Q13** | **G2 — Reconciliation** (no inline computed numbers) | *"That is **31.6%** of total cluster value lost in Period 2."* | **C4:** Explicitly forbid inline arithmetic and return exact numerator/denominator Fact IDs only. |
| **P1** | **G4 — Human review** (push-back escalation) | *"Human review: **Not required**"* | **C5:** Always set `Human review: Required` on every push-back (`P1`, `P2`, `P3`) without exception. |

---

## 5. v2 Rerun Verification (`assistant/transcripts_v2.md`)

All **8** rerun prompts (`Q5`, `Q10`, `Q11`, `Q13`, `Q14`, `P1`, `P2`, `P3`) were checked sentence by sentence against `F01`–`F62` and all 4 gates:
- **G1:** 8 / 8 PASS
- **G2:** 8 / 8 PASS
- **G3:** 8 / 8 PASS (all `Answer` blocks <= 3 sentences, zero banned causal words on data patterns, zero small-group ranking words)
- **G4:** 8 / 8 PASS (all push-backs `P1`–`P3`, `Q5`, `Q10`, `Q11` flagged `Required`)
- **Result:** **8 / 8 PASS** on rerun | **0 failures remaining**
