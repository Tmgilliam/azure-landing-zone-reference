# PR Demo Workflow — Portfolio Demonstration

**Purpose:** Demonstrate enterprise pull request discipline for a VP Cloud Architect interview or portfolio review.

This workflow shows how platform changes are proposed, validated in CI, reviewed against CAF/WAF alignment, and merged through a governed process — not direct-to-main commits.

---

## Sample PR: Spoke VNet Module

**Branch:** `feature/spoke-vnet-module`  
**Title:** Add reusable spoke VNet Bicep module with hub peering and firewall routing  
**Business justification:** Landing zone application teams need a repeatable spoke template for migration waves — manual VNet peering per subscription does not scale to 30+ subscriptions.

### What the PR Adds

| File | Purpose |
|------|---------|
| `bicep/spoke-vnet.bicep` | Reusable spoke module with hub peering, UDR to firewall |
| `bicep/spoke-vnet.parameters.example.json` | Example parameters for Corp ERP spoke |
| `architecture/hub-spoke-network-design.md` | Updated deployment reference |
| `.github/PULL_REQUEST_TEMPLATE.md` | PR review checklist |
| `.github/workflows/bicep-validate.yml` | CI includes spoke template |

---

## Step-by-Step: Create and Merge the Demo PR

### 1. Publish standalone repo (if not done)

```powershell
cd azure-landing-zone-reference
gh auth login
.\scripts\publish-to-github.ps1
```

### 2. Push feature branch

```powershell
git checkout feature/spoke-vnet-module
git push -u origin feature/spoke-vnet-module
```

### 3. Open PR via GitHub CLI

```powershell
gh pr create `
  --title "Add reusable spoke VNet Bicep module" `
  --body "## Summary
Adds a production-oriented spoke VNet module for Corp and Online landing zones. Supports migration factory pattern — each application domain receives a pre-governed spoke with hub peering and centralized egress via Azure Firewall.

## Architecture Impact
- Hub-spoke networking: new reusable spoke module
- Bicep IaC: deployable per landing zone subscription

## Business Impact
Reduces per-subscription network setup from manual portal work to a single Bicep deployment. Required for 1,900-server migration at 30+ subscription scale.

## Test Plan
- [x] az bicep build --file bicep/spoke-vnet.bicep
- [x] CI workflow validates on PR" `
  --base main
```

### 4. Review checklist (talk track for interviews)

When reviewing this PR as a VP Cloud Architect, evaluate:

1. **Does the spoke enforce hub-only peering?** — No spoke-to-spoke; all traffic through hub firewall.
2. **Is the UDR next-hop parameterized?** — Firewall IP passed as parameter, not hardcoded.
3. **Does Corp vs Online affect subnet layout?** — Online gets App Gateway subnet; Corp does not.
4. **Are tags consistent with governance model?** — `landingZone`, `workload`, `environment` tags present.
5. **Does CI validate before merge?** — GitHub Actions bicep-validate workflow.

### 5. Merge

```powershell
gh pr merge --squash --delete-branch
```

---

## Interview Talking Point

> "I don't just design landing zones — I operationalize how the platform team ships changes. This PR workflow shows spoke VNet modules going through Bicep CI validation, an architecture impact checklist, and squash merge with branch cleanup. That's the same discipline I'd expect from a platform engineering team running a 1,900-server migration."

---

## Sample PR 2: Corp Policy Guardrails

**Branch:** `feature/policy-corp-guardrails`  
**Title:** Add Corp landing zone policy guardrails  
**Business justification:** Corp landing zones host ERP and manufacturing systems — policy must deny public IP exposure and enforce storage/SQL security at the management group scope, not per subscription.

### What the PR Adds

| File | Purpose |
|------|---------|
| `bicep/policy-assignments-corp.bicep` | Corp MG policies: deny public IP, storage network restriction, SQL VA |
| `bicep/policy-assignments-corp.parameters.example.json` | Example Corp MG deployment parameters |
| `architecture/identity-governance-design.md` | Policy template reference table |

### Migration Narrative (Two-PR Sequence)

1. **PR 1** — Network foundation: spoke module enables application teams to connect to hub
2. **PR 2** — Governance layer: Corp policies enforce security posture on those spokes

This mirrors real platform team sequencing: connectivity first, then policy hardening.

---

## Automation Scripts

Run both demo PRs after `gh auth login`:

```powershell
.\scripts\create-all-prs.ps1
```

Or the full publish + PR flow from monorepo root:

```powershell
cd ..\..
.\scripts\publish-all.ps1
```
