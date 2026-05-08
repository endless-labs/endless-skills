---
name: endless-rust-sdk-contract-integration
description: Generate runnable Rust clients for Endless Move contracts from source or ABI, including auth/sponsorship/multisig mapping and sync patterns.
---

# endless-rust-sdk-contract-integration

## Purpose
Convert Move contract interfaces into accurate, runnable Rust SDK integration code.

## Accepted Inputs
- Move source (`module ...`) or
- ABI with entry/view function signatures.

## Output Requirements
1. Compilable Rust code with imports and async execution path.
2. Parameter mapping table: Move type -> Rust type -> BCS encoding.
3. Transaction flow: `simulate -> submit -> wait`.
4. Auth model mapping: normal signer / fee payer / multi-agent / multi-auth-key / keyless.
5. Error handling, including `RestError::Api` branches.
6. If sync is requested: minimal incremental syncer with cursor persistence, retry, idempotency.

## Mandatory Rules
- Always normalize inputs into a function table first.
- Encode each argument explicitly with `bcs::to_bytes` in ABI order.
- Keep type-arg order exact.
- Do not pass raw JSON fields directly as on-chain args.
- Sponsored on-chain entry still requires correct fee-payer signing flow on client side.

## Recommended References
- Prefer adapting `template.rs` in this directory.
- Align patterns with `sdk/examples` and `sdk/src` helper and transaction-builder APIs.

## Common Mistakes
- Treating `entry sponsored` as no fee-payer signature needed.
- Incorrect or missing type-arg prefixes.
- Sequence number drift causing replay/sequence failures.
- Submitting safe-entry flows without pre-simulation checksum.
- Missing persistent cursors in block/event sync.
