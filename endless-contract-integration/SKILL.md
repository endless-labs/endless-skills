---
name: endless-contract-integration
description: Core standard for Endless-chain contract integration, covering sponsored entry, account activation protection, randomized distribution safety, controlled Auth minting, and module architecture order.
---

# endless-contract-integration

## Purpose
Use this as the baseline policy for Endless Move contracts.

## When to Trigger
- Contract uses sponsored gas (`entry sponsored fun`).
- Contract transfers assets to arbitrary addresses.
- Contract includes controlled minting via Auth/`SignerCapability`.
- Contract includes randomness-based allocation.
- Team needs consistent module layout and review rules.

## Mandatory Rules
1. Sponsored entry points must use `entry sponsored fun`.
2. Outbound transfers should include account activation protection by default.
3. Random allocation must use distributable boundary correction.
4. Token create/mint must execute through controlled signer capability, not exposed privileged mint paths.
5. Module order should be: `use` -> `const/error` -> `resource` -> `event` -> `entry` -> `internal` -> `view` -> `test`.
6. Medium+ complexity logic must be split across modules; avoid all-in-one `.move` files.
7. Contracts must pass local package compile before delivery (`endless move compile --package-dir <pkg>`).
8. Time-window checks must use on-chain time sources (e.g., `timestamp::now_seconds()`), never caller-supplied `now` arguments.
9. Funds should be isolated in a dedicated escrow resource account controlled by `SignerCapability` for settlement/refund paths.
10. Operator-governed contracts must support at least `admin + operator list` with role-list management capabilities and strict auth checks.
11. Asset consistency must be validated on-chain (e.g., metadata/object address equality), not only via off-chain labels or text fields.
12. Production paths must emit auditable events for lifecycle, participation, terminal actions, and config changes.
13. Contracts must expose minimum operational views (status, config, participant/order snapshots) for monitoring and incident response.
14. Example lookup must stay domain-scoped: for betting/order contracts, prioritize framework modules and same-domain examples first; do not reference red-packet/lucky-box templates unless user explicitly asks for that pattern.

## Endless Move Compile Pitfalls (Must Check)
- Do not use Rust-style `let mut x = ...`; Move uses `let x = ...` and allows reassignment later.
- Ensure named addresses are configured in `Move.toml` (`std`, `endless_std`, `endless_framework`, etc.).
- Use modules that actually exist in this framework version (e.g., `endless_std::table`, not `std::table`).
- Validate visibility before calling framework helpers:
  - some APIs are `public(friend)` and cannot be called directly from app modules.
- `init_module` must remain private (`fun init_module(...)`), never `public` / `public(friend)`.
- `acquires` can only list resources declared in the same module. Do not write cross-module acquires like `acquires other_mod::Config`.
- If module B calls `public(friend)` APIs in module A, module A must explicitly list `friend B`.
- Avoid introducing event-handle code unless the exact supported creation path is confirmed for the target framework version.
- For asset transfer, use the chain-supported asset module/API for the selected token path (e.g., EDS via `endless_framework::endless_coin`), not generic placeholders.
- Avoid settlement logic that depends on mutable client input when equivalent verifiable chain state is available.
- `endless_std::table` is not iterable by design; when later full traversal is required (refund/settle all), persist a parallel key index (e.g., `vector<id>`) alongside `Table`.
- Escrow payout requires a real signer: do not design withdraw paths from a raw module address. Use `account::create_resource_account` + stored `SignerCapability` and create signer at payout time.
- Never leave placeholder escrow helpers (e.g., abort-based stub signer creators) in production paths; compile-pass must include executable custody transfer logic.

## Production Checklist (Mandatory Before "Ready")
- Security
  - No caller-provided timestamps in permission-critical paths.
  - No direct custody by mutable operator wallet for pooled user funds; use escrow capability signer.
  - Operator/admin permissions are explicit, test-covered, and least-privilege.
- Correctness
  - Lifecycle state machine is explicit (open -> terminal), with one-way terminal transitions.
  - Amount/option/coin checks are enforced for every user path.
  - Settlement formulas are deterministic and documented.
- Operability
  - Event coverage exists for all critical transitions and config changes.
  - Read APIs support dashboarding/reconciliation.
  - Failure codes are unique and mapped to troubleshooting actions.
- Verification
  - Compile passes.
  - Unit tests cover success + auth failure + duplicate action + time boundary + settlement boundary.

## Delivery Standard
Output should include:
- Complete Move module(s), not snippets.
- Minimal tests: happy path, unauthorized path, duplicate-action failure, boundary failure.
- Deployment notes: init steps, admin requirements, call sequence.
- Abort-code table: business meaning and troubleshooting.

## Required Test Matrix (Abstract, Capability-Based)
- Governance and permission controls:
  - privileged role rotation/update path success.
  - unauthorized caller rejection for every privileged operation.
  - duplicate add and missing remove error branches for role-list operations.
- Configuration validation:
  - valid fee/config update success path.
  - boundary failures for out-of-range config (e.g., bps sum overflow).
- Lifecycle operations:
  - start/open action success + duplicate-id/conflict failure.
  - participation action success + invalid input failures (amount/option/asset/self-action/limit).
  - operator terminal actions success (cancel/settle style flows) + invalid-state rejection.
- Temporal boundaries:
  - pre-window, in-window, post-window behavior checks for user actions.
  - terminal action time gating checks (before allowed time vs after allowed time).
- Settlement and payout correctness:
  - both winner-side branches (initiator side vs counterparty side).
  - escrow inflow/outflow conservation and recipient correctness.
  - rounding and residual handling assertions for proportional distribution.
- Operability:
  - critical events emitted on every state/config transition.
  - view/read APIs reflect authoritative post-transition state.

## Recommended Composition
- Random allocation: add `endless-randomized-distribution`.
- Controlled token minting: add `endless-token-auth-minting`.
- NFT royalty payee logic: add `endless-nft-royalty-payee`.
- Lottery projects: combine with `endless-lottery-contract`.

## Common Mistakes
- Using plain `entry fun` in sponsored scenarios.
- Transferring to unactivated accounts without protection.
- Raw randomness without remaining-distributable correction.
- Exposing privileged minting to external callers.
- Inconsistent module structure that hurts maintainability and auditability.
- Pulling implementation hints from unrelated business examples (e.g., lucky-box/red-packet) when building prediction/order contracts, causing requirement contamination risk.
