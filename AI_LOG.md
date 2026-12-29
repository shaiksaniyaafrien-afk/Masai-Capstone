# AI Log (`AI_LOG.md`)

## Tools

- Antigravity coding assistant (Gemini Helium (High)): reconstructed `generate_data.py` formatting from the pasted brief, ran verification scripts against `ops.db`, drafted SQL queries (`sql/01`–`08`), documentation (`CLEANING.md`, `FRAMING.md`, `FACTS.md`, `DECISIONS.md`, `TESTING.md`, `MEMO.md`, `README.md`), `results.json`, and offline `MANUAL` assistant configs/transcripts (`assistant/`).

## Chat Logs

### Block 1 — End-to-End Capstone Build (Stage 1, Stage 2, Stage 3)
- **Stage:** Stage 1 (Frame & Clean), Stage 2 (SQL Fact Base, Fact Sheet, Assistant v1/v2 & Audit), Stage 3 (Memo & Packaging).
- **Prompt summary:** Supplied the full BigBasket Telangana & Andhra Pradesh capstone brief and the seeded `generate_data.py` script; requested a complete, verified, text-only end-to-end project adhering to every fixed ground rule.
- **Outputs shaped:** Reconstructed `generate_data.py` (exact stdout verified), ran cleaning analysis against `ops.db` (0 mismatches across 1,587 rows), wrote `sql/01_periods.sql` to `sql/08_extra_facts.sql`, compiled 62 facts in `FACTS.md`, audited `transcript_v0.md` R1–R8 sentence by sentence, wrote `assistant/instructions_v1.md`, `transcripts_v1.md` (`MANUAL`, 12/17 pass), `instructions_v2.md` (5 single-element changes `C1`–`C5`), `transcripts_v2.md` (`MANUAL`, 8/8 rerun pass), `MEMO.md`, `README.md`, `DECISIONS.md`, and `results.json`.
- **Verification note:** External S3 zip link (`AI_LOG_PROMPT.md`) was not downloaded inside the offline workspace; all three required sections of `AI_LOG.md` follow the brief's stated format verbatim.

## One Catch

During the initial v1 self-audit before finalizing `TESTING.md`, I noticed **Q5** led with the `10.2%` Aug–Nov rate before refusing full-year 2026 and **Q13** computed `31.6%` (`31,315 / 99,236`) inline — alongside causal phrasing (`"driven by"` in `Q10`), a ranking comparative (`"highest raw rate"` on 6-order `071` in `Q11`), and a missing `Human review: Required` flag on push-back `P1`. I verified every sentence against `F01`–`F62` and the four gates, left `assistant/transcripts_v1.md` completely unedited (`12/17`), added five single-element fixes (`C1`–`C5`) in `assistant/instructions_v2.md`, and reran all 8 required prompts in `assistant/transcripts_v2.md` (`8/8` pass).
