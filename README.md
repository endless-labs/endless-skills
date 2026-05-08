# Endless Move Skill Suite

This directory contains 7 composable skills for Endless-chain (Aptos-style) smart contract development and integration.

## Included Skills

- `endless-contract-integration`: Core integration standard, including module structure order, sponsored entry rules, account activation protection, and unified validation checklist.
- `endless-randomized-distribution`: Randomized distribution pattern for red packets / blind boxes / raffles, including boundary correction and duplicate-claim prevention.
- `endless-token-auth-minting`: Controlled token minting with Auth (`SignerCapability`) custody patterns.
- `endless-nft-royalty-payee`: Custom royalty payee setup, royalty updates, and payee transfer patterns.
- `endless-lottery-contract`: Focused lottery-contract skill from requirements to deployable code and test checklist.
- `endless-game-contract-architecture`: Layered mini-game contract architecture with multi-module design by complexity.
  - Includes 6-file skeleton: `endless-game-contract-architecture/sources-6-file-skeleton/`
  - Includes friend/entry audit checklist: `endless-game-contract-architecture/friend-entry-audit-checklist.md`
- `endless-rust-sdk-contract-integration`: Rust SDK integration skill (input Move source or ABI, output runnable Rust client with accurate mapping for Auth, sponsorship, and multisig).

## How Teammates Should Use

- Describe tasks directly in Cursor, preferably with trigger phrases:
  - "Implement sponsored gas entry points"
  - "Implement controlled token minting with Endless token Auth pattern"
  - "Create an NFT collection with custom royalty payee"
  - "Implement randomized red-packet distribution with safe remaining bounds"
- For cross-topic tasks, explicitly name multiple skills in one request:
  - "Please implement this with `endless-contract-integration` + `endless-token-auth-minting`"
- During code review, ask directly:
  - "Check sponsored, account activation, and module structure compliance with `endless-contract-integration`"
- Example-boundary rule:
  - For prediction/order contracts, do not retrieve lucky-box/red-packet examples unless the requirement explicitly includes randomized packet distribution semantics.

## Quick Validation (Recommended)

- Create a sample module that includes:
  - At least one `entry sponsored fun ...`
  - At least one transfer/distribution path with account activation protection
  - Boundary correction for random amount distribution (if randomness is used)
  - Controlled Auth-based minting (if token minting is used)
- Ask the agent to explain why each rule exists and show the corresponding code snippet.
- Run compile before delivery: `endless move compile --package-dir <your_package_dir>`.
- Reject output if it contains known syntax mismatch patterns such as `let mut`.
- Reject output if time-critical logic depends on caller-provided timestamps.
- Reject output if pooled user funds are held directly by an operator wallet instead of escrow/vault capability custody.

## Recommended Usage for Lottery Contracts

- To quickly produce a deployable lottery contract, combine:
  - `endless-contract-integration`
  - `endless-lottery-contract`
  - `endless-randomized-distribution`
- If lottery prizes are custom tokens/NFTs, also add:
  - `endless-token-auth-minting` or `endless-nft-royalty-payee`

## Recommended Usage for Mini-Game Contracts

- To avoid overloading a single file with logic, use:
  - `endless-contract-integration`
  - `endless-game-contract-architecture`
- Add this when randomness or raffle logic is needed:
  - `endless-randomized-distribution`
- Typical request example:
  - "Design an L2-structured mini-game contract with `endless-game-contract-architecture`, and output 3-4 Move files."

## Team Prompt Templates (Copy and Use)

### Developer Role Template

```text
You are now an Endless Move contract development assistant. Follow these skills strictly and do not omit security checks:
1) endless-contract-integration
2) endless-lottery-contract
3) endless-randomized-distribution

Task: Implement a deployable lottery contract.
Mandatory requirements:
- Use `entry sponsored fun` for user join/claim entry points.
- Use randomness and enforce distributable boundary correction.
- Prevent duplicate participation and duplicate claims.
- Apply account activation protection before prize distribution.
- Keep module structure order as: use -> const/error -> resource -> event -> entry -> internal -> view -> test.
- Output complete Move code + minimal runnable tests (success, unauthorized, duplicate claim, boundary cases).

Finally provide a "Pre-deployment Checklist" and "Optional Optimizations".
```

### Production Contract Template (Security + Operability)

```text
You are now an Endless Move contract development assistant. Follow these skills strictly:
1) endless-contract-integration
2) endless-game-contract-architecture

Task: Implement a production-ready contract.
Mandatory constraints:
- Use on-chain timestamp for all time-window checks; never accept caller-provided `now`.
- Use escrow/vault capability custody for pooled funds; do not hold pools in operator wallet.
- Support admin + operator-list governance (add/remove operator).
- Emit events for create/join/cancel/settle/config updates.
- Provide view functions for config, status, and participant/order snapshots.
- Output compile-pass code and minimal tests for success/auth failure/duplicate action/time boundary/settlement boundary.
```

### Audit Role Template

```text
You are now an Endless Move contract audit assistant. Audit strictly with these skills:
1) endless-contract-integration
2) endless-lottery-contract
3) endless-randomized-distribution

Audit target: current lottery/red-packet/blind-box contract.
Output requirements:
- Severity groups: Critical / High / Medium / Low
- For each issue: description, trigger condition, impact scope, fix recommendation
- Mandatory checks: sponsored keyword, random boundary correction, duplicate-claim prevention, account activation protection, privilege isolation, event traceability, minimal friend allowlist, minimal entry/public surface
- Also output an "Interface Exposure Matrix": list each entry / public / public(friend) / fun and whether exposure is necessary
- Provide final verdict: "Production-ready" / "Conditionally ready" / "Not recommended"

If no issues are found, still list residual risks and testing gaps.
```

### Integrator Role Template

```text
You are now an Endless-chain contract integration advisor. Use these skills to produce integration steps and sample transaction parameters:
1) endless-contract-integration
2) endless-lottery-contract

I need to integrate a lottery contract. Please output:
- Entry function guide (which are sponsored, which are admin-only)
- Parameter table for each entry (type, required, sample value)
- Call sequence (create -> join -> draw -> claim)
- Common failure codes and troubleshooting
- Frontend vs backend validation responsibilities
- A final end-to-end integration checklist

Output for an engineering team; avoid vague descriptions.
```

### Mini-Game Developer Template (Multi-Module)

```text
You are now an Endless Move game-contract development assistant. Follow these skills strictly:
1) endless-contract-integration
2) endless-game-contract-architecture
3) endless-randomized-distribution (if raffle/randomness exists)

Task: Implement a deployable mini-game contract. Do not put all methods in one Move file.
First choose architecture level (L1/L2/L3) based on complexity, then output matching multi-module code.

Mandatory requirements:
- Explain module split rationale and each module responsibility.
- Split at least entry/core/vault layers (for L2 and above).
- Prefer `public(friend)` + `friend` for internal flows; do not expose unnecessary `public fun`.
- Include at least one key user entry as `entry sponsored fun`.
- Apply account activation protection before prize distribution.
- Apply boundary correction for randomized distribution.
- Include minimal test cases and deployment steps.
```
