# .opencode/skills/sf-bisim/probes/_load-lib.ps1
# Load sf-bisim library functions from this repo's v02-implementation/subject/lib/
# No vendor copy. Idempotent.

$ErrorActionPreference = "Stop"

# This file is at: <root>/.opencode/skills/sf-bisim/probes/_load-lib.ps1
# Root is 5 levels up: probes -> sf-bisim -> skills -> .opencode -> <root>
$root = Split-Path (Split-Path (Split-Path (Split-Path (Split-Path $PSCommandPath -Parent) -Parent) -Parent) -Parent) -Parent

# Wave 8-fix lib: experiments/sf-bisim-local-verifier/subject/lib/
# (v02-implementation/subject/lib/ is stale -- pre-Wave 8 sync, missing Initialize-Ontology.)
$libDir = Join-Path $root "experiments\sf-bisim-local-verifier\subject\lib"
if (-not (Test-Path $libDir)) {
    Write-Output ("[FAIL] lib dir not found: $libDir")
    exit 1
}

# Dot-source library files in order (SF.ps1 defines helpers, others depend on it)
. (Join-Path $libDir "SF.ps1")
. (Join-Path $libDir "Subsystems.ps1")
. (Join-Path $libDir "Algorithm1.ps1")
. (Join-Path $libDir "BisimulationGame.ps1")
# PCTLStub.ps1 NOT loaded: it has top-level side effects (writes output_pctl.txt)
# that conflict with probe CWD. Load it explicitly only when needed.
# . (Join-Path $libDir "PCTLStub.ps1")
Write-Output "[OK] sf-bisim loaded: Get-AllowedKey, Get-SliceProjection, Invoke-Algorithm1Loop, Invoke-BisimulationGame, etc."
