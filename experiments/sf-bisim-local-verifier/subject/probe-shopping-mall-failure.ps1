# probe-shopping-mall-failure.ps1
# Web shopping mall scenario: 6 services as agents, test Prop 5.4 containment
# Agent 0 = Payment, Agent 1 = Shipping, Agent 2 = Product,
# Agent 3 = Inventory, Agent 4 = Notification, Agent 5 = Analytics

$ErrorActionPreference = "Stop"
$root = (Resolve-Path "$PSScriptRoot\..").Path
Set-Location -LiteralPath $root

. (Join-Path $root "subject\lib\SF.ps1")
Initialize-Ontology -Extended

# Phase A: Baseline (all services normal)
Write-Output "=== Phase A: Baseline (all services normal) ==="
$null = & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $root "subject\run.ps1") -Seed 42 -N 6 -Runs 10 -Ticks 30 -FailureMode clean -CommProb 1.0 2>&1
$baselineOut = Get-Content ".\subject\output.txt" -Encoding UTF8
$baselineHold = ($baselineOut | Select-String -Pattern '^global_hold_total\s*=\s*(\d+)').Matches.Groups[1].Value
Write-Output ("  baseline global_hold_total = " + $baselineHold + " (expected: 10)")

# Phase B: Payment service failure (Agent 0 only)
Write-Output ""
Write-Output "=== Phase B: Payment service failure ==="
$null = & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $root "subject\run.ps1") -Seed 42 -N 6 -Runs 10 -Ticks 30 -FailureMode failure -FailureAgent 0 -CommProb 0.95 2>&1
$failureOut = Get-Content ".\subject\output.txt" -Encoding UTF8
$failureHold = ($failureOut | Select-String -Pattern '^global_hold_total\s*=\s*(\d+)').Matches.Groups[1].Value
$perAgentHolds = ($failureOut | Select-String -Pattern '^per_agent_global_holds\s*=\s*(.+)').Matches.Groups[1].Value
Write-Output ("  failure global_hold_total = " + $failureHold)
Write-Output ("  per_agent_holds = " + $perAgentHolds)

# Verdict
Write-Output ""
Write-Output "=== Prop 5.4 Containment Check ==="
$holds = $perAgentHolds -split ','
$containmentOK = $true
for ($i = 1; $i -lt 6; $i++) {
    if ([int]$holds[$i] -ne 10) {
        $containmentOK = $false
        break
    }
}

if ($containmentOK) {
    Write-Output "[PASS] Payment failure did NOT cascade to other services"
} else {
    Write-Output "[FAIL] Payment failure CASCADED to other services"
    Write-Output "  Result: cascade detected even with 7-predicate extended lattice"
}

# Phase C: Message loss (30% loss)
Write-Output ""
Write-Output "=== Phase C: Message loss (comm_prob=0.7) ==="
$null = & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $root "subject\run.ps1") -Seed 42 -N 6 -Runs 10 -Ticks 30 -FailureMode clean -CommProb 0.7 2>&1
$lossOut = Get-Content ".\subject\output.txt" -Encoding UTF8
$convergenceSum = ($lossOut | Select-String -Pattern '^convergence_tick_sum\s*=\s*(\d+)').Matches.Groups[1].Value
$convergenceCnt = ($lossOut | Select-String -Pattern '^convergence_tick_count\s*=\s*(\d+)').Matches.Groups[1].Value
Write-Output ("  convergence_tick_sum = " + $convergenceSum)
Write-Output ("  convergence_tick_count = " + $convergenceCnt)
Write-Output "  Interpretation: Did services recover consistency despite 30% message loss?"

exit 0
