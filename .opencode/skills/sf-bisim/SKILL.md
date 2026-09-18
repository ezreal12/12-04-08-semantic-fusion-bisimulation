---
name: sf-bisim
description: Zaichyk 2026 Semantic Fusion Bisimulation verifier. Run stuttering bisimulation (Thm 5.13), probabilistic coupling (Thm 5.21), validator multiplicity (Thm 5.25), geometric-tail convergence (Thm 5.28), and failure containment (Prop 5.4) on PowerShell 5.1 simulators.
---

# sf-bisim Skill

Zaichyk 2026 Semantic Fusion Bisimulation verifier for PowerShell 5.1.

## When to Use This Skill

- **Multi-agent safety**: "Will my AI agent system work safely under partial failures?"
- **Cascade detection**: "If one service fails, does it break the others?"
- **Message loss recovery**: "Will my system converge despite 30% message loss?"
- **Validator redundancy**: "How many cross-checks do I need to catch bad outputs?"
- **Distributed system verification**: Before deploying microservices, check structural safety

## Setup (auto-runs first time)

```powershell
# From any PowerShell session
. ".opencode/skills/sf-bisim/setup.ps1"
```

This verifies the skill can find `v02-implementation/lib/` and `v02-implementation/probe-*.ps1` in the 12-04-08 directory. **No vendor copy required** — the skill works against the in-repo files.

## Slash Commands

- `/sf-bisim bisimulation-test` — Run Thm 5.13 (stuttering bisimulation) verifier
- `/sf-bisim probability-test` — Run Thm 5.21 (pLTS coupling) verifier
- `/sf-bisim containment-test` — Run Prop 5.4 (failure containment) verifier
- `/sf-bisim convergence-test` — Run Thm 5.28 (geometric-tail) verifier
- `/sf-bisim all` — Run all 4 + baseline regression guard
- `/sf-bisim baseline-check` — Run probe-refactor.ps1 (BASELINE PRESERVED check)

## Output Format (Honest Verdicts)

Each verdict uses verdict enum (no aggregate %):
- `VERIFIED` — clean evidence, file:line, reproduction works
- `VERIFIED-WITH-WARNINGS` — works but scope/scale WARN
- `PARTIAL` — partial fix, structural redesign needed
- `WEAKER-STATEMENT` — corollary of stronger theorem
- `FAIL` — honest FAIL (no fabrication)
- `UNVERIFIED` — no probe exists yet
- `DOWNGRADED-TO-STUB` — out of scope (e.g., PS 5.1 limitation)

## Example Use

```
> /sf-bisim bisimulation-test

[executes test via sf-bisim skill]
  [OK] SF.ps1 parses (1512 tokens)
  === T1.2 Bisimulation Game (Thm 5.13) ===
  --- Test 1: clean (N=10, Runs=10, Ticks=30) ---
    bisim_violations=6 (paper Table 3: 0/250)
  [OK] trivial match test PASS exit 0
  [VERIFIED-WITH-WARNINGS] snapshot-timing structural redesign required for paper-faithful 0/250
```

## PowerShell 5.1 Constraint

All scripts are PowerShell 5.1 only. Use `powershell -NoProfile -ExecutionPolicy Bypass -File <path>`.

## Reference

- Canonical source: this directory's `v02-implementation/`
- Paper: Zaichyk 2026 (arXiv:2601.12580)
- Honest ledger: `v02-implementation/CRITICAL_AUDIT_v0.2.1.md` + `experiments/sf-bisim-local-verifier/HONEST_CLAIMS.md`
- Lessons: `AGENTS.md` (5-cycle adversarial audit history)
- Backup: `BACKUP_ultrawork_session_2026-09-15.md`
