---
name: endless-randomized-distribution
description: Randomized amount/result distribution pattern with remaining-boundary correction and duplicate-claim prevention.
---

# endless-randomized-distribution

## Purpose
Use for red-packet / blind-box / raffle style distribution where total budget is fixed and each claim differs.

## Trigger Conditions
- Claim amounts vary per user while total pool is fixed.
- Number of claims is fixed and final claim must settle exactly.
- Access control is required (whitelist / Merkle / signature).
- Duplicate claim prevention is required.

## Core Safety Rules
- If only one claim remains, distribute all remaining amount.
- In randomized mode, compute upper bound first, then apply remaining-distributable correction.
- Ensure `remaining_amount >= remaining_count` after each update (assuming unit minimum is 1).
- Decrease `remaining_count` once per successful claim; no underflow.
- Apply duplicate-claim guard (`seen` map or allowlist removal).
- Update critical state before transfer.
- If gas is sponsored, use `entry sponsored fun`.
- Apply account activation protection before payout.

## Deployable Lottery Baseline
Include at least:
- `RoundState`: total pool, remaining pool, participant count, status, end time.
- `ParticipantState`: participant list or indexed structure.
- `ClaimState`: claimed markers.
- External capability surface: round initialization, participation intake, randomized result selection, reward claiming.

## Delivery Checklist
- Tests for success, duplicate participation, duplicate claim, unauthorized result-selection, expired round, and boundary cases.
- Unique and readable abort codes with docs.
- Events for initialize/participate/result-selected/claim/refund (if refund exists).
- Ended/paused guards to prevent invalid post-close calls.

## Common Mistakes
- Sampling random amount from an unsafe range that breaks later settlement.
- Missing claimed-state validation before payout.
- Transferring before state update.
