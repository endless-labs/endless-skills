---
name: endless-token-auth-minting
description: Controlled token creation/minting with Resource Account and SignerCapability custody.
---

# endless-token-auth-minting

## Purpose
Use when token creation/minting must stay controlled inside the module.

## Trigger Conditions
- Contract creates/mints a designated token for users.
- Resource account custody is required.
- Privileged signer exposure must be minimized.

## Core Pattern
- Create a Resource Account at initialization.
- Store `SignerCapability` in module-owned resource state.
- Generate signer internally from capability for privileged operations.
- External entry functions accept only business parameters.

## Mandatory Rules
- Every privileged supply-management capability must have authorization checks.
- Use account activation protection before external distribution.
- Separate business assets and gas-prepay accounting.

## Common Mistakes
- Privileged signer used directly in public entry without auth.
- Capability access scattered across many unguarded paths.
- Missing account activation protection for first-time recipients.
