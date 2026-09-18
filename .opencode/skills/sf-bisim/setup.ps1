# .opencode/skills/sf-bisim/setup.ps1
# Idempotent setup: verifies the skill can find its dependencies in this repo.
# NO vendor copy. The skill uses lib/ and probes/ directly from this directory.

$ErrorActionPreference = "Stop"
$ErrorActionPreference = "SilentlyContinue"

# Determine this skill's root (12-04-08-semantic-fusion-bisimulation/)
$skillRoot = Split-Path (Split-Path $PSCommandPath -Parent) -Parent
$skillRoot = Split-Path (Split-Path $skillRoot -Parent) -Parent  # up 3 from probes/

# Verify required components exist (in-repo, no vendor copy)
$libDir = Join-Path $skillRoot "v02-implementation\subject\lib"
$probesDir = Join-Path $skillRoot "v02-implementation\subject"

$required = @{
    "lib dir" = $libDir
    "SF.ps1" = (Join-Path $libDir "SF.ps1")
    "Subsystems.ps1" = (Join-Path $libDir "Subsystems.ps1")
    "Algorithm1.ps1" = (Join-Path $libDir "Algorithm1.ps1")
    "BisimulationGame.ps1" = (Join-Path $libDir "BisimulationGame.ps1")
    "PCTLStub.ps1" = (Join-Path $libDir "PCTLStub.ps1")
    "run.ps1" = (Join-Path $probesDir "run.ps1")
    "probe-refactor.ps1" = (Join-Path $probesDir "probe-refactor.ps1")
}

$missing = @()
foreach ($k in $required.Keys) {
    if (-not (Test-Path $required[$k])) {
        $missing += "$k : $($required[$k])"
    }
}

if ($missing.Count -gt 0) {
    Write-Output "[FAIL] Missing dependencies:"
    foreach ($m in $missing) {
        Write-Output "  $m"
    }
    Write-Output ""
    Write-Output "Skill expects 12-04-08-semantic-fusion-bisimulation/ to contain v02-implementation/"
    Write-Output "(with subject/lib/ and subject/probe-*.ps1)."
    exit 1
}

# Emit load script content (caller can . () it)
$probeCount = (Get-ChildItem $probesDir -Filter "probe-*.ps1" | Measure-Object).Count
$libCount = (Get-ChildItem $libDir -Filter "*.ps1" | Measure-Object).Count

Write-Output ("[OK] sf-bisim skill verified (no vendor copy).")
Write-Output ("  lib root:    {0}  ({1} files)" -f $libDir, $libCount)
Write-Output ("  probe root:  {0}  ({1} probes)" -f $probesDir, $probeCount)
Write-Output ("  skill root:  {0}" -f $skillRoot)
Write-Output ""
Write-Output "To load in your session:"
Write-Output ("  . '{0}'" -f (Join-Path $skillRoot ".opencode\skills\sf-bisim\probes\_load-lib.ps1"))
exit 0
