# create-demo-pr.ps1
# Creates and opens the sample spoke-vnet-module PR for portfolio demonstration.
# Prerequisites: gh auth login, standalone repo published to GitHub.

$ErrorActionPreference = "Stop"
$ProjectRoot = Split-Path -Parent $PSScriptRoot
Set-Location $ProjectRoot

Write-Host "Checking GitHub authentication..."
gh auth status
if ($LASTEXITCODE -ne 0) {
    Write-Host "Run: gh auth login"
    exit 1
}

$branch = "feature/spoke-vnet-module"
$currentBranch = git branch --show-current

if ($currentBranch -ne $branch) {
    Write-Host "Checking out $branch..."
    git checkout $branch
}

Write-Host "Pushing branch to origin..."
git push -u origin $branch

$existingPr = gh pr list --head $branch --json number -q '.[0].number' 2>$null
if ($existingPr) {
    $url = gh pr view $existingPr --json url -q .url
    Write-Host "PR already exists: $url"
    exit 0
}

Write-Host "Creating pull request..."
gh pr create `
    --title "Add reusable spoke VNet Bicep module" `
    --body @"
## Summary
Adds a production-oriented spoke VNet module for Corp and Online landing zones. Supports the migration factory pattern — each application domain receives a pre-governed spoke with hub peering and centralized egress via Azure Firewall.

## Architecture Impact
- Hub-spoke networking: new reusable spoke module
- Bicep IaC: deployable per landing zone subscription

## Business Impact
Reduces per-subscription network setup from manual portal configuration to a single Bicep deployment. Required for 1,900-server migration at 30+ subscription scale.

## Test Plan
- [x] Bicep build validates locally
- [x] CI workflow runs on PR
"@ `
    --base main

if ($LASTEXITCODE -eq 0) {
    gh pr view --web
}
