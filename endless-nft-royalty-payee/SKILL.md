---
name: endless-nft-royalty-payee
description: NFT royalty setup with explicit custom payee, mutable royalty policy, and payee transfer flow.
---

# endless-nft-royalty-payee

## Purpose
Use when NFT royalty recipient is not always the creator and must be governed explicitly.

## Trigger Conditions
- Collection requires custom royalty payee address.
- Royalty update policy must be explicit (`mutable_royalty`).
- Payee transfer flow is required.

## Core Rules
- Set royalty numerator/denominator and explicit `payee_address`.
- Royalty mutability must follow declared policy.
- Payee transfer capability must require current payee authorization.
- New payee must be queryable and covered by tests.

## Delivery Standard
- Provide complete collection setup flow.
- Include tests for governance permissions, payee-authorized transfer, and post-transfer behavior.
- Provide failure-code explanations.

## Common Mistakes
- Setting royalty ratio but forgetting custom payee.
- Locking royalty unintentionally by wrong mutability config.
- Mixing creator privilege and current payee privilege.
