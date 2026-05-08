# 6-File Skeleton Guide

This directory provides a directly adaptable layered mini-game contract skeleton (simplified L3):

- `game_types.move`: error codes, resources, event definitions
- `game_auth.move`: permission and time-window checks
- `game_random.move`: randomness and boundary correction
- `game_vault.move`: payout account activation and vault placeholders
- `game_core.move`: state transitions and business rules
- `game_entry.move`: external entry / sponsored entry

## Cross-Module Call Chain

```text
game_entry -> game_core
game_entry -> game_auth
game_entry -> game_vault
game_core  -> game_auth
game_core  -> game_random
```

## Friend Relationships (Example)

```text
game_core   friend game_entry
game_auth   friend game_core, game_entry
game_random friend game_core
game_vault  friend game_entry
```

Notes:

- Keep only necessary external `entry` functions; run internal flows with `public(friend)`.
- During audit, focus on unnecessary `public fun` paths that can bypass entry guards.

## Quick Start Steps

1. Replace `your_addr` with the real module address.
2. Implement real payout asset logic in `game_vault.move` (Coin/FA/NFT).
3. Add vault funding logic in `create_game` inside `game_entry.move` (if needed).
4. Extend `GameConfig/GameState/GameLedger` for your gameplay fields.
5. Add tests: success, unauthorized, duplicate join, duplicate claim, randomness boundary.
6. Add interface exposure audit: verify `entry` / `public` / `public(friend)` follow least-privilege principles.
