# Azure Landing Zone — Reference Architecture

**Author:** Dr. Tatianna Gilliam, DBA  
**Credentials:** Azure Solutions Architect Expert (AZ-305) · Azure Administrator Associate (AZ-104) · Azure AI Engineer Associate (AI-102)

---

## Overview

This repository documents an enterprise-grade **Azure Landing Zone** reference architecture aligned with the [Microsoft Cloud Adoption Framework (CAF)](https://learn.microsoft.com/azure/cloud-adoption-framework/) and [Azure Well-Architected Framework (WAF)](https://learn.microsoft.com/azure/well-architected/). It is designed as portfolio proof for **VP Cloud Architect** and **Solutions Architect** roles — not as a tutorial, but as production-oriented design documentation and deployable infrastructure-as-code.

An Azure Landing Zone is the governed foundation every workload inherits: management group hierarchy, identity integration, network topology, policy guardrails, and operational tooling. Without it, cloud adoption at scale produces inconsistent security posture, uncontrolled spend, and operational debt that compounds with every new subscription.

This project bridges deep operational experience — 10+ years in enterprise ERP and healthcare manufacturing operations, including a full Scanco/Sage 100 WMS implementation in 2024 — with enterprise Azure architecture capability. The design reflects how platforms are actually operated, not how they look in a slide deck.

---

## What This Project Covers

| Area | Scope |
|------|-------|
| **Governance** | Management group hierarchy with policy inheritance |
| **Networking** | Hub-spoke topology with VNet peering and centralized egress |
| **Identity** | Microsoft Entra ID integration and RBAC design |
| **Policy** | Azure Policy assignments for governance guardrails |
| **IaC** | Bicep templates for repeatable, auditable deployment |
| **CAF** | Govern and Manage methodology alignment |
| **WAF** | Reliability and Security pillar alignment |

---

## Repository Structure

```
azure-landing-zone-reference/
├── architecture/          # Design documentation
├── bicep/                 # Infrastructure-as-code templates
├── docs/                  # ADRs, CAF/WAF alignment, security baseline
├── diagrams/              # Architecture visuals
└── portfolio/             # Case study, interview prep, resume content
```

---

## Architecture Highlights

### Management Group Hierarchy

A five-tier hierarchy — Root, Platform (Connectivity / Identity / Management), Landing Zones (Corp / Online), Sandbox, and Decommissioned — ensures policy inheritance flows predictably and governance drift is contained at scale.

### Hub-Spoke Network Design

Centralized connectivity through a hub VNet provides shared services (firewall, DNS, VPN/ExpressRoute gateway) while application spokes maintain isolation and controlled peering paths.

### Identity and Governance

Microsoft Entra ID serves as the identity plane. RBAC assignments and Azure Policy enforce least-privilege access and compliance guardrails without relying on manual controls that fail under migration velocity.

---

## Getting Started

### Prerequisites

- Azure subscription with **Owner** or **User Access Administrator** at tenant root
- Permissions to create management groups and assign policies
- [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli) 2.50+ or [Bicep CLI](https://learn.microsoft.com/azure/azure-resource-manager/bicep/install)
- PowerShell 7+ or Bash

### Deploy Management Groups

Copy the example parameters file and set your organization name:

```bash
cp bicep/management-groups.parameters.example.json bicep/management-groups.parameters.json
# Edit rootDisplayName and namePrefix for your tenant
```

```bash
az login
az deployment tenant create \
  --name landing-zone-mg-deploy \
  --location eastus2 \
  --template-file bicep/management-groups.bicep \
  --parameters bicep/management-groups.parameters.json
```

> `management-groups.parameters.json` is gitignored. Only the `.example.json` file is committed.

### Deploy Full Platform (when ready)

```bash
az deployment sub create \
  --name landing-zone-platform \
  --location eastus \
  --template-file bicep/main.bicep
```

> **Note:** Management group deployment requires tenant-level permissions. Review `architecture/management-group-hierarchy.md` before deploying to production tenants.

---

## Design Philosophy

1. **Platform before workloads** — Connectivity, identity, and management foundations deploy before any application landing zone.
2. **Policy over procedure** — Governance guardrails are enforced by Azure Policy, not runbooks that depend on human compliance.
3. **Operational reality** — Design decisions account for migration velocity, ERP integration constraints, and the teams that must operate the platform daily.
4. **Scale by structure** — The same hierarchy that supports a pilot supports 1,900 servers; the difference is subscription count, not architecture.

---

## Related Documentation

- [Landing Zone Overview](architecture/landing-zone-overview.md)
- [Management Group Hierarchy](architecture/management-group-hierarchy.md)
- [Hub-Spoke Network Design](architecture/hub-spoke-network-design.md)
- [Identity & Governance Design](architecture/identity-governance-design.md)
- [Architecture Decision Records](docs/design-decisions.md)
- [CAF Alignment](docs/caf-alignment.md)
- [WAF Alignment](docs/waf-alignment.md)
- [Security Baseline](docs/security-baseline.md)

---

## Portfolio Use

| Asset | Location |
|-------|----------|
| Case study narrative | [portfolio/case-study.md](portfolio/case-study.md) |
| Interview talk track | [portfolio/interview-talk-track.md](portfolio/interview-talk-track.md) |
| Resume bullets | [portfolio/resume-bullets.md](portfolio/resume-bullets.md) |

---

## Portfolio PR Demo

A sample feature branch (`feature/spoke-vnet-module`) demonstrates enterprise PR workflow with CI validation. See [portfolio/pr-demo-workflow.md](portfolio/pr-demo-workflow.md).

```powershell
.\scripts\create-demo-pr.ps1
```

## Publish to GitHub

After installing GitHub CLI and authenticating:

```powershell
gh auth login
.\scripts\publish-to-github.ps1
```

This creates `github.com/Tmgilliam/azure-landing-zone-reference` and pushes `main`. Update the repo URL in `portfolio/linkedin-snippet.md` if your GitHub username differs.

## CI Validation

A GitHub Actions workflow (`.github/workflows/bicep-validate.yml`) builds and lints all Bicep templates on push and pull request. No Azure credentials are required — validation is compile-time only.

## Local Development

1. Install [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli) and the [Bicep extension for VS Code](https://marketplace.visualstudio.com/items?itemName=ms-azuretools.vscode-bicep)
2. Copy `.vscode/settings.json.example` to `.vscode/settings.json`
3. Run `az bicep build --file bicep/management-groups.bicep` to validate templates locally

## License and Disclaimer

This is a reference architecture for portfolio and educational purposes. Adapt naming conventions, policy definitions, and network address spaces to your organization's requirements before production deployment. Dr. Gilliam retains authorship; use with attribution in portfolio contexts.

---

*Part of the [Master Tech Portfolio (MTP)](https://github.com/Tmgilliam/bblos) monorepo — also published as a standalone repository for portfolio visibility.*
