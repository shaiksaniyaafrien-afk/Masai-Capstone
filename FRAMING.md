# Problem Framing (`FRAMING.md`)

## One Precise Question

> **Between Period 1 (1 Aug – 30 Sep 2026) and Period 2 (1 Oct – 30 Nov 2026), which reliable store, store-type, and sign-up-channel segments explain the jump in the Telangana and Andhra Pradesh cluster's cancellation rate — and can the available data identify who or what caused it?**

---

## Hypotheses, Columns, and Tests

Each hypothesis specifies the exact table/column(s) used and how it is tested on `ops.db`.

| # | Hypothesis (Owner) | Columns Used | Test | Testable? | Result / Verdict |
|---|---|---|---|---|---|
| H1 | **Vijayawada Central's manager lost control of dispatch** *(Store Operations)* | `orders.store_code`, `orders.status`, `orders.order_date`, `stores.store_name`, `stores.manager`, `customers.sign_up_channel` | Compare Vijayawada Central (`051`) cancellation rate against other reliable stores (`sql/02_by_store.sql`, `sql/05_vs_company.sql`), then split `051` into `website` vs non-`website` orders (`sql/08_extra_facts.sql` E3) and compare website share across reliable dark stores (E2/E2b). | **Partially testable** — we can test whether `051` is elevated across *all* channels vs only `website`. **Cannot test** whether the *manager* caused it (no dispatch/staff/discipline log exists). | **Not supported as store-wide dispatch failure.** `051` is 28.0% overall in P2 only because 62/125 (49.6%) of its orders are `website` (vs mean 40.50 across reliable dark stores). Its non-website P2 rate is 4/63 (**6.3%**), matching the non-dark-store-website cluster (5.7%). |
| H2 | **App customers changed behaviour after the new offers** *(Marketing)* | `orders.customer_id`, `orders.status`, `orders.order_date`, `customers.sign_up_channel` | Compare cancellation rate by `sign_up_channel` in P1 vs P2 (`sql/03_by_channel.sql`), keeping unregistered buyers as a separate non-channel row. | **Rate change is testable; offer effect is NOT testable** — there is no promo/offer exposure, redemption, or launch-date column. | **Refuted for rate jump.** App cancellation rate actually *fell* from **6.6%** (22/334) in P1 to **6.2%** (28/452) in P2 (−0.4 pts). Website jumped from **3.9%** (9/228) to **31.3%** (86/275) (+27.4 pts). |
| H3 | **Guntur Brodipet is the worst store in the cluster** *(Finance)* | `orders.store_code`, `orders.status`, `orders.order_date`, `stores.store_name`, `stores.date_opened` | Count P2 orders for Guntur Brodipet (`071`) and check `orders >= 20` reliability rule (`sql/02_by_store.sql`, `sql/08_extra_facts.sql` E6). | **Cannot be tested reliably** — `071` opened on `2026-10-26` and has only **6 orders** in P2 (3 cancelled, 50.0%), below the 20-order reliability line. | **Unrankable / insufficient sample.** Per the ground rule, groups with < 20 orders are never ranked. Same for Warangal Hanamkonda (`081`, opened `2026-11-20`, 0 orders). |
| H4 | **The jump is concentrated in the Dark Store x Website segment in Period 2** *(Analyst cross-check)* | `stores.store_type`, `customers.sign_up_channel`, `orders.status`, `orders.order_date`, `orders.order_value` | Cross-tabulate `store_type` x `sign_up_channel` x `period` (`sql/04_store_type_channel.sql`) and compare Dark Store + `website` vs all other P2 orders (`sql/08_extra_facts.sql` E4, E5, E10). | **Testable (pattern only, not root cause).** | **Strongly supported as concentration pattern.** Dark-store website jumped from **5.6%** (8/143) in P1 to **47.6%** (80/168) in P2, accounting for **INR 67,504 (68.0%)** of P2 value lost. All other 719 P2 orders cancelled at **5.7%** (41/719), slightly below P1's 5.9%. |
| H5 | **Slow deliveries caused the cancellations** *(Common operational assumption)* | `orders.status`, `orders.order_date`, `orders.delivery_date`, `orders.rating` | Check how many cancelled orders have a `delivery_date` (`sql/08_extra_facts.sql` E8) and inspect granularity of dates (`YYYY-MM-DD`, no time). Also compare delivered-order mean rating and day lag across periods. | **CANNOT BE TESTED** — see reasons below. | **Untestable.** 0 of 162 cancelled orders have a `delivery_date`, and no timestamps (hours/minutes) or promised-SLA fields exist in the extract. |

---

## Why Specific Hypotheses Cannot Be Tested

1. **H5 (Slow deliveries caused cancellations):**
   - **0 cancelled orders** have a `delivery_date` (`sql/08_extra_facts.sql` E8), so delivery duration cannot be measured for cancelled orders.
   - Dates are whole calendar days (`YYYY-MM-DD`) with **no timestamps** (cannot measure minute-level delays such as "above 30 minutes").
   - No promised ETA/SLA column or cancellation-reason log exists.
   - *(Context only: on delivered orders, mean day lag stayed virtually flat — Dark Stores 0.65 days in P1 vs 0.66 in P2; Retail Outlets 1.14 vs 1.18 — and mean ratings moved from 3.72 to 3.77.)*
2. **H1 Manager-blame portion:**
   - Order data only records `stores.manager` as a static attribute. There are no shift schedules, staffing levels, dispatch-system logs, or incident tickets showing *who* acted or *what* broke.
3. **H2 Offer-causation portion:**
   - Even if a channel had risen, there is no offer flag, coupon code, campaign ID, or promo launch date in `orders` or `customers` to link behaviour to offers.
4. **H3 Finance "worst store" ranking:**
   - Guntur Brodipet (`071`) has only **6 orders** (opened `2026-10-26`), which fails the fixed reliability threshold of **>= 20 orders per period**. Comparing 3/6 to mature stores with 87–193 orders is statistically unreliable and violates the ground rule.
