---
name: endless-lottery-contract
description: End-to-end lottery contract delivery standard for deployable code, safety checks, and test coverage.
---

# endless-lottery-contract

## Purpose
Use to deliver production-grade lottery/raffle contracts, not demo snippets.

## Trigger Conditions
- Requirements include full lifecycle flows (initialize/participate/select-result/claim).
- User expects deployable code in one pass.
- Sponsored UX is required.

## Suggested Architecture
- `ConfigState`: governance role(s), time window, lifecycle status.
- `PoolState`: prize assets, remaining pool, remaining winner slots.
- `LedgerState`: participation records, winner records, claim markers.
- Events: initialize / participate / result-selected / claimed / refunded (if any).
- External entry surface (capability template): initialize-round, participate, select-result, claim-reward, optional close/refund.

## Mandatory Rules
- Random results must map into valid ranges with remaining-bound correction.
- User-facing actions need duplicate-prevention guards.
- Payout must include account activation protection.
- Update critical state before transfer.
- Admin actions require explicit permission checks and event logs.
- Sponsored entries must explicitly use `sponsored` keyword.

## Delivery Requirements
- Complete compilable Move module(s).
- Tests for success, unauthorized privileged actions, duplicate participation/claim, expiry/end-state, random boundary cases.
- Deployment/integration notes with init order, example params, and abort-code troubleshooting.

## Build Order
1. Define constants/errors/resources/events.
2. Implement lifecycle start + participation capabilities.
3. Implement result selection + claim capabilities.
4. Add sponsored entries and account activation protection.
5. Complete tests and failure-code docs.
