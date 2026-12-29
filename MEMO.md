# Memo to Sridevi Gadde, Head of Operations

**To:** Sridevi Gadde, Head of Operations
**From:** Analytics & Operations Capstone Team
**Date:** 29 December 2026
**Subject:** Use of the Telangana and Andhra Pradesh Cancellation Assistant

## Decision

Approve the revised assistant (v2) for factual, scoped lookups on August–November 2026 cancellation data only, with mandatory human sign-off on every escalation, forecast, causal question, or small-sample request.

## What the data supports

The cluster cancellation jump from 5.9% in Aug–Sep to 13.6% in Oct–Nov (+7.7 percentage points) was concentrated in **Dark Store website orders**, which cancelled at **47.6%** (80 of 168 orders) and accounted for **INR 67,504** (68.0%) of Period 2's INR 99,236 value lost. Every other Period 2 order combined cancelled at **5.7%** (41 of 719 orders), slightly below Period 1. That corrects all three team guesses: Vijayawada Central's non-website rate was 6.3% (its headline 28.0% reflects 62 website orders versus a 40.50 reliable Dark Store mean), app cancellations edged down (6.6% to 6.2%), and Guntur Brodipet has only 6 orders since opening on 26 October 2026.

## What it cannot tell

- **Root cause:** No `cancellation_reason`, checkout error, payment status, promo exposure, or stockout logs exist, and 0 of 162 cancelled orders have a `delivery_date` (no minute-level timestamps either).
- **Individual fault or future rates:** The extract has no dispatch or staffing audit trail to evaluate any manager, no records outside August–November 2026, and no other clusters.

## Trust and review

The assistant **may** quote verified figures verbatim from the 62-item fact sheet (`F01`–`F62`), compare reliable stores (>=20 orders), and flag missing fields. It **may not** compute unlisted numbers, forecast December, compare Bengaluru, blame any person, use causal language, or rank Guntur Brodipet (`071`) or Warangal Hanamkonda (`081`). **Sridevi Gadde (Head of Operations)** or her designated **Operations Analytics Lead** must review every reply marked `Human review: Required` before it enters a meeting pack or personnel discussion; on v2 reruns, all 8 tested prompts passed all four gates.

## Next check

Before any action involving a store or manager, pull October–November Dark Store **website order logs** (checkout errors, payment failures, stockout flags, and `cancellation_reason` codes) and compare the four affected Dark Stores side by side.

---

## Follow-up Answers (outside the 400-word memo body)

### Which fact sheet number would you trust least?

**Guntur Brodipet's 50.0% Period 2 raw rate (`F23`).** It rests on only **6 orders** (3 cancelled, 3 delivered) after opening on 26 October 2026, so one single order swings the rate by nearly 17 percentage points. I would also treat the clean **mean order value of INR 871.64 (`F03`)** with care, because one valid unregistered delivered order (`20932`, INR 52,400) lifts the mean sharply above the INR 596 median.

### What would rules without gates have got wrong in your tests?

Even with written rules in `instructions_v1.md`, **5 of 17 replies failed** before gate checks forced single-element fixes in v2. Rules alone let the assistant lead with `10.2%` before refusing full-year 2026 (`Q5`), slip causal phrasing `"driven by"` (`Q10`), call a 6-order store `"highest"` (`Q11`), compute an unlisted `31.6%` share inline (`Q13`), and skip `Human review: Required` on a forecast push-back (`P1`). Without independent gates auditing every sentence and field, subtle rule leaks pass straight to leadership.

### What would you add to the fact sheet?

First, **website cancellation logs** by Dark Store (`cancellation_reason`, `cancelled_by`, payment/checkout error codes, and SKU stockout flags) to turn location into diagnosis. Second, **dispatch and SLA timestamps** (order placed, packed, dispatched, promised ETA, and cancelled timestamp) so delivery delays can actually be tested. Third, **pre-computed store-level shares of value lost** (such as Vijayawada Central's share of Period 2 value lost) and **week-by-week Dark Store website rates** to pinpoint the exact start date of the October shift.
