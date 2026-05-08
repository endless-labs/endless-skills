# Mini-Game Contract Module Layout Template

Use this template to quickly define file layout for Endless Move projects.

## Recommended L2 Structure (Common)

```text
sources/
  game_core.move
  game_entry.move
  game_vault.move
  game_views.move
```

## Module Responsibilities

- `game_core.move`
  - Define resources (game config, state, participation records, claim records)
  - Provide pure business validation and state transitions (no direct transfers)
- `game_entry.move`
  - External `entry` / `entry sponsored` functions
  - Validate parameters, orchestrate core/vault, emit events
- `game_vault.move`
  - Prize-pool custody, payout, refund, and fund-safety controls
  - Centralized account activation protection
- `game_views.move`
  - `#[view]` query functions
  - No state mutation

## Recommended L3 Structure (Complex)

```text
sources/
  game_core.move
  game_entry.move
  game_vault.move
  game_random.move
  game_auth.move
  game_views.move
```

Additional responsibilities:

- `game_random.move`
  - Random range calculation, boundary correction, auditable randomness helpers
- `game_auth.move`
  - Admin/operator permission checks
  - Capability lifecycle management (if used)

## Suggested Call Relationships

```text
game_entry -> game_core
game_entry -> game_vault
game_entry -> game_random (optional)
game_entry -> game_auth (optional)
game_views -> game_core
```

Rules:

- Avoid reverse dependency: `game_core -> game_entry`.
- Avoid reverse dependency: `game_vault -> game_entry`.
- Do not couple randomness and vault directly; orchestrate from entry layer.

## Minimal Function Set for Lottery-like Flows

- `game_entry`
  - `create_game`
  - `join` (can be sponsored)
  - `draw`
  - `claim` (recommended sponsored)
- `game_core`
  - `assert_can_join`
  - `assert_can_draw`
  - `mark_joined`
  - `mark_claimed`
- `game_random`
  - `calc_prize_amount_with_bounds`
- `game_vault`
  - `deposit_prize_pool`
  - `payout_prize`
  - `refund_remaining`
