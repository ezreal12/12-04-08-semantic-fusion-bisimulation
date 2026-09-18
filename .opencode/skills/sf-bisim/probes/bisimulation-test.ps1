# .opencode/skills/sf-bisim/probes/bisimulation-test.ps1
# Slash command: /sf-bisim bisimulation-test
# Verifies Thm 5.13 (Stuttering Bisimulation) -- NO vendor copy, uses in-repo lib/probes.

param(
    [int]$N = 10,
    [int]$Runs = 10,
    [int]$Ticks = 30,
    [int]$Seed = 42,
    [string]$Mode = "clean"
)

$ErrorActionPreference = "Stop"

# This file is at: <root>/.opencode/skills/sf-bisim/probes/bisimulation-test.ps1
# Root is 5 levels up: probes -> sf-bisim -> skills -> .opencode -> <root>
$root = Split-Path (Split-Path (Split-Path (Split-Path (Split-Path $PSCommandPath -Parent) -Parent) -Parent) -Parent) -Parent

# Load library (in-repo, no vendor copy)
. (Join-Path $root ".opencode\skills\sf-bisim\probes\_load-lib.ps1")

Write-Output "=== /sf-bisim bisimulation-test (Thm 5.13 Stuttering Bisimulation) ==="
Write-Output ("    N=$N Runs=$Runs Ticks=$Ticks Seed=$Seed Mode=$Mode")
Write-Output ("    root=$root")
Write-Output ""

# Wave 8-fix dir: experiments/sf-bisim-local-verifier/subject/
# (v02-implementation/ is stale -- missing Initialize-Ontology.)
$simDir = Join-Path $root "experiments\sf-bisim-local-verifier\subject"
Push-Location $simDir

try {
    Initialize-Ontology -Extended
    $result = Invoke-BisimulationGame -N $N -Runs $Runs -Ticks $Ticks -Seed $Seed -FailureMode $Mode

    Write-Output ("  totalViolations = " + $result.totalViolations)
    Write-Output ("  bisimHolds      = " + $result.bisimHolds)
    Write-Output ("  perAgent        = [" + ($result.perAgentViolations -join ",") + "]")
    Write-Output ""

    $verdict = if ($result.bisimHolds) { "VERIFIED" } else { "FAIL-HONEST" }
    Write-Output ("VERDICT: " + $verdict + " (snapshot-timing structural fix out of scope for paper 0/250)")
}
finally {
    Pop-Location
}

exit 0
