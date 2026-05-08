# Friend / Entry Audit Checklist

Scope: Endless Move multi-module contracts. Focus on minimizing exposure across `friend`, `entry`, and `public` surfaces.

How to use: check each item. If any high-risk item fails, default conclusion should not be "production-ready".

## A. Interface Exposure Matrix (Inventory First)

- [ ] List all functions by type: `entry` / `public entry` / `entry sponsored` / `public` / `public(friend)` / `fun`
- [ ] Every externally callable function has business-necessity justification
- [ ] Every `public fun` has justification for not downgrading to `public(friend)` or `fun`
- [ ] Module-level exposure stats are provided (function counts per category)

## B. Entry Surface Checks

- [ ] External entry points only keep user/admin interaction functions that are truly needed
- [ ] No internal orchestration function is mistakenly exposed as `entry`
- [ ] Sponsored-gas flows use `entry sponsored fun`
- [ ] Every `entry` has permission checks (admin/role/state-window)
- [ ] Every `entry` has pre-state checks (lifecycle, time window, duplicate actions)

## C. Friend Allowlist Checks

- [ ] Every `friend` declaration has clear business necessity
- [ ] No overly broad or irrelevant `friend` modules
- [ ] Friend edges follow layered flow (entry -> core/auth/random/vault)
- [ ] No path uses friend calls to bypass critical permission checks
- [ ] Friend-list changes after upgrades are reviewed independently

## D. `public(friend)` / `public` Least-Privilege Checks

- [ ] Internal helpers default to `fun`, not `public`
- [ ] Cross-module internal calls default to `public(friend)`, not `public`
- [ ] Asset functions (payout/refund/withdraw) are not globally exposed as `public`
- [ ] Random helpers are not globally exposed as `public`
- [ ] Auth helpers are not globally exposed as `public`

## E. Bypass Path Checks (High Risk)

- [ ] External callers cannot bypass `entry` and call core settlement directly
- [ ] External callers cannot bypass `entry` and call vault functions directly
- [ ] External callers cannot bypass `entry` and call random distribution directly
- [ ] External callers cannot bypass `entry` and mutate critical states directly (winner/claimed/pool)
- [ ] No temporary test-only `public` exposure remains in production code

## F. State Consistency and Operation Order

- [ ] Critical flows follow "state update first, asset transfer second"
- [ ] Duplicate claim/join protections have explicit state markers and checks
- [ ] Random boundary correction exists and passes boundary tests
- [ ] Abort codes are unique, semantically clear, and useful for integration troubleshooting
- [ ] Critical actions emit complete events (create/join/draw/claim/refund)

## G. Required Test Cases (Minimal Audit Set)

- [ ] Non-admin calls admin entry -> fail
- [ ] Non-friend module attempts `public(friend)` call -> fail (code-level guarantee)
- [ ] Duplicate join -> fail
- [ ] Duplicate claim -> fail
- [ ] Calls after expiry/end state -> fail
- [ ] Last-reward boundary -> pass without underflow

## H. Conclusion Template

- [ ] Production-ready (all high-risk items pass, no unresolved medium/high issues)
- [ ] Conditionally ready (only low-risk leftovers with concrete remediation plan)
- [ ] Not recommended (bypass paths, missing permissions, overly broad exposure, etc.)

---

## Report Output Template

```text
[Interface Exposure Matrix]
- module A: entry x, public y, public(friend) z, fun n
- module B: ...

[High-Risk Findings]
1) [Severity] Issue title
   - Location:
   - Trigger condition:
   - Impact:
   - Fix recommendation:

[Conclusion]
- Verdict: Production-ready / Conditionally ready / Not recommended
- Blocking items:
- Must-fix items before release:
```
