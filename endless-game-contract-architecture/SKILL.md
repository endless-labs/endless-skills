---
name: endless-game-contract-architecture
description: Layered multi-module architecture for Endless mini-game contracts with least-exposure interface design.
---

# endless-game-contract-architecture

## Purpose
Use for game/activity contracts to avoid monolithic single-file implementations.

## Architecture Levels
- L1 (simple): single module for minimal flows.
- L2 (medium): split `entry`, `core`, `vault`.
- L3 (complex): further split `random`, `auth`, `types/views`.

## Mandatory Constraints
- Keep external entry surface minimal.
- Prefer `public(friend)` for internal orchestration.
- Restrict `public fun` to truly necessary APIs.
- Separate state rules, asset custody, and entry wiring.
- Do not mix custody and external auth in one module when complexity is medium+.
- Example selection must be business-aligned: architecture references can come from framework/game modules, but do not borrow lottery/red-packet/lucky-box business flow unless explicitly requested.

## Required Checks
- Sponsored entry points for key user actions when UX requires gas sponsorship.
- Account activation protection before payout.
- Boundary-correct randomness when random allocation exists.
- Friend list minimized and justified.
- Time-sensitive rules use on-chain timestamp, not user-provided time.
- Custody module uses dedicated escrow capability or equivalent isolated vault.
- Operational views are present for status/config/participant snapshots.
- Entry module should not directly `acquires` resources from other modules unless declared locally; put storage access in owning modules.
- Internal module init should remain private `init_module`; only framework-triggered module init pattern is allowed.
- Optional entry params in Move should use explicit encoding (e.g., `vector<u8>` length 0/1) when `Option<T>` is not used.
- If batch terminal actions need iterating participants, verify storage supports traversal (`Table` + explicit key list) before finalizing schema.
- Custody checks must include signer-source validation: escrow outflow must be driven by capability signer, not module address assumptions.

## Delivery Standard
- Explain module split rationale.
- Provide multi-module code matching selected level.
- Provide minimal tests: success, unauthorized, duplicate-action, randomness boundary.
- Provide deployment and integration order.

## Mandatory Test Additions (Beyond Minimal)
- Entry-to-core wiring tests:
  - every externally exposed critical entry has at least one success test and one permission/validation failure test.
- Vault-path tests:
  - inbound user funds enter isolated custody; terminal flows pay expected recipients from custody.
- State machine tests:
  - only documented forward transitions are allowed; terminal states reject re-entry.
- Views consistency tests:
  - status/detail/participant snapshots reflect each critical transition consistently.

## Assets in This Folder
- `module-layout.md`
- `friend-entry-audit-checklist.md`
- `sources-6-file-skeleton/` (reference scaffold)
