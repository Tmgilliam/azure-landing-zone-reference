# create-all-prs.ps1
# Creates both portfolio demo PRs: spoke VNet module + Corp policy guardrails.

$ErrorActionPreference = "Stop"
$ProjectRoot = Split-Path -Parent $PSScriptRoot
Set-Location $ProjectRoot

$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")

gh auth status
if ($LASTEXITCODE -ne 0) {
    Write-Host "Run: gh auth login"
    exit 1
}

function New-DemoPr {
    param(
        [string]$Branch,
        [string]$Title,
        [string]$Body
    )

    git checkout $Branch
    git push -u origin $Branch

    $existing = gh pr list --head $Branch --json number -q '.[0].number' 2>$null
    if ($existing) {
        $url = gh pr view $existing --json url -q .url
        Write-Host "PR exists for ${Branch}: $url"
        return
    }

    gh pr create --title $Title --body $Body --base main
}

Write-Host "=== PR 1: Spoke VNet Module ==="
New-DemoPr -Branch "feature/spoke-vnet-module" -Title "Add reusable spoke VNet Bicep module" -Body @"
## Summary
Adds a production-oriented spoke VNet module for Corp and Online landing zones.

## Architecture Impact
- Hub-spoke networking: reusable spoke module with hub peering and firewall UDR
- Bicep IaC: deployable per landing zone subscription

## Business Impact
Reduces per-subscription network setup to a single Bicep deployment for 1,900-server migration scale.
"@

Write-Host ""
Write-Host "=== PR 2: Corp Policy Guardrails ==="
New-DemoPr -Branch "feature/policy-corp-guardrails" -Title "Add Corp landing zone policy guardrails" -Body @"
## Summary
Adds Corp-specific Azure Policy assignments: deny public IP on NICs, storage network restriction, SQL vulnerability assessment.

## Architecture Impact
- Azure Policy: Corp landing zone governance layer
- Aligns with internal-only ERP and healthcare data posture

## Business Impact
Enforces Corp security baseline at management group scope — new subscriptions inherit compliance automatically during migration waves.
"@

Write-Host ""
Write-Host "Open PRs:"
gh pr list
