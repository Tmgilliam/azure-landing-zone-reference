# publish-to-github.ps1
# Run after: gh auth login
# Creates public GitHub repo and pushes main branch.

param(
    [string]$RepoName = "azure-landing-zone-reference",
    [string]$Description = "Enterprise Azure Landing Zone reference architecture — CAF/WAF aligned. Portfolio project by Dr. Tatianna Gilliam.",
    [ValidateSet("public", "private")]
    [string]$Visibility = "public"
)

$ErrorActionPreference = "Stop"
$ProjectRoot = Split-Path -Parent $PSScriptRoot

Set-Location $ProjectRoot

Write-Host "Checking GitHub authentication..."
gh auth status
if ($LASTEXITCODE -ne 0) {
    Write-Host "Run: gh auth login"
    exit 1
}

Write-Host "Creating GitHub repository: $RepoName ($Visibility)..."
gh repo create $RepoName `
    --$Visibility `
    --description $Description `
    --source . `
    --remote origin `
    --push

if ($LASTEXITCODE -eq 0) {
    $url = gh repo view --json url -q .url
    Write-Host ""
    Write-Host "Published successfully: $url"
    Write-Host ""
    Write-Host "Next steps:"
    Write-Host "  1. Add topics in GitHub repo Settings"
    Write-Host "  2. Update portfolio/linkedin-snippet.md with repo URL"
    Write-Host "  3. Pin repo on LinkedIn Featured section"
}
