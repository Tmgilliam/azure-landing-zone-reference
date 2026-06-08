# Azure Landing Zone — Architecture Overview

**Document Owner:** Dr. Tatianna Gilliam  
**Classification:** Reference Architecture  
**Last Updated:** June 2026

---

## Executive Summary

An Azure Landing Zone is the standardized, governed foundation upon which an organization builds and operates cloud workloads. It is not a single resource or template — it is a **design system** that defines how subscriptions are organized, how identity flows, how networks connect, and how policy enforces compliance before a single VM is provisioned.

Organizations that skip this foundation and migrate workloads directly into default subscriptions inherit technical debt at the rate of adoption. Every new team becomes a new exception. Every new subscription becomes a new audit finding. A Landing Zone front-loads governance so scale does not erode control.

This reference architecture targets enterprises migrating significant on-premises estates — modeled on a **1,900-server healthcare manufacturing environment** — to Azure under CAF Govern methodology and WAF Reliability and Security pillars.

---

## What an Azure Landing Zone Is

Microsoft defines a Landing Zone as an environment that follows key design principles across eight design areas: billing and entitlement, identity and access management, resource organization, network topology, security, governance, management, and automation.

In operational terms, a Landing Zone answers four questions before any workload team asks them:

1. **Where does this workload live?** — Subscription placement within a management group hierarchy.
2. **How does it connect?** — Network path through hub-spoke peering, not ad-hoc VNet links.
3. **Who can touch it?** — Entra ID groups mapped to RBAC at scope.
4. **What is it allowed to do?** — Azure Policy inheritance that denies non-compliant resources at creation time.

A Landing Zone is the difference between cloud as a datacenter extension and cloud as a governed platform.

---

## Three-Layer Architecture

This reference architecture organizes the Landing Zone into three interdependent layers. Each layer has distinct ownership, lifecycle, and failure domains.

### 1. Platform Layer

The Platform layer provides shared services consumed by all workloads. It is owned by a central cloud platform team and changes infrequently relative to application deployments.

| Component | Purpose |
|-----------|---------|
| **Connectivity** | Hub VNet, Azure Firewall, VPN/ExpressRoute gateway, DNS, DDoS protection |
| **Identity** | Entra ID integration, privileged access workflows, RBAC role definitions |
| **Management** | Log Analytics, Azure Monitor, Automation accounts, backup policies, update management |

Platform subscriptions deploy first. No application workload enters Azure until connectivity and identity baselines are validated.

### 2. Application Layer (Landing Zones)

Landing Zones are the governed environments where business workloads reside. This reference architecture defines two primary landing zone types:

| Type | Workload Profile | Network Posture |
|------|------------------|-----------------|
| **Corp** | Internal ERP, manufacturing systems, line-of-business apps | Private connectivity, no direct internet ingress |
| **Online** | Customer-facing services, partner integrations | Controlled ingress via Application Gateway or Front Door |

Each landing zone is a subscription (or subscription group) placed under the Landing Zones management group, inheriting platform policies while allowing workload-specific assignments.

### 3. Identity Layer

Identity is not a subscription — it is a **horizontal plane** that spans all layers. Microsoft Entra ID provides:

- Single sign-on and conditional access for human identities
- Managed identities and service principals for workload authentication
- Privileged Identity Management (PIM) for just-in-time elevation
- Group-based RBAC mapping to management group and subscription scopes

The identity layer is the enforcement mechanism for every other design decision. A perfectly designed network topology fails if any developer holds Owner at subscription scope.

---

## CAF Govern Methodology Mapping

The Cloud Adoption Framework **Govern** methodology provides the operating model for Landing Zone design. The following mapping shows how CAF Govern disciplines translate to this architecture.

| CAF Govern Discipline | Landing Zone Implementation |
|-----------------------|----------------------------|
| **Policy & Compliance** | Azure Policy definitions assigned at Root and Platform MG scopes; inheritance to all child subscriptions |
| **Resource Organization** | Management group hierarchy separating Platform, Landing Zones, Sandbox, and Decommissioned |
| **Identity Baseline** | Entra ID as authoritative identity plane; hybrid sync only where legacy apps require it |
| **Network Topology** | Hub-spoke with mandatory peering through connectivity subscription |
| **Security Baseline** | Microsoft Defender for Cloud, diagnostic settings to central Log Analytics, encryption defaults |
| **Cost Management** | Subscription tagging policies, budget alerts at MG scope, showback via resource group tags |

CAF Govern is not a deployment checklist — it is the **governance operating rhythm**. Policy assignments are the technical enforcement; the Govern methodology defines who reviews exceptions, how drift is detected, and when the hierarchy itself changes.

---

## Key Design Decisions

These decisions reflect enterprise trade-offs, not textbook defaults. Full rationale is documented in [design-decisions.md](../docs/design-decisions.md).

### Decision 1: Hub-Spoke Over Virtual WAN

For a 1,900-server migration with predictable regional concentration and existing on-premises connectivity requirements, hub-spoke provides explicit control over routing, firewall inspection, and cost visibility. Virtual WAN is the right choice at multi-region global scale; hub-spoke is the right choice when operational teams need to understand every packet path.

### Decision 2: Policy-Driven Governance

Manual governance fails at migration velocity. When ten teams are provisioning resources weekly, runbook-based compliance produces audit findings faster than remediation. Azure Policy denies non-compliant resources at creation — the control is architectural, not procedural.

### Decision 3: Entra ID as Primary Identity Plane

Healthcare manufacturing environments carry legacy AD dependencies, but new Azure workloads authenticate through Entra ID. Hybrid identity supports transition; Entra ID owns the future state. This reduces long-term operational complexity and aligns with Microsoft's identity roadmap.

### Decision 4: Phased Platform-First Deployment

Platform landing zones (Connectivity, Identity, Management) deploy before any application subscription is provisioned. This sequencing prevents the most common enterprise failure mode: workloads deployed into default subscriptions that must be retrofitted into governance.

### Decision 5: Bicep for Infrastructure-as-Code

Bicep provides native Azure Resource Manager integration, tenant-scope deployment for management groups, and lower abstraction overhead than Terraform for Azure-only estates. The platform team maintains templates; workload teams consume modules.

---

## Scaling Path: Pilot to Enterprise

This architecture scales by **adding subscriptions and policy assignments**, not by redesigning the hierarchy.

| Phase | Scope | Subscriptions | Servers (approx.) |
|-------|-------|---------------|-------------------|
| **Pilot** | Single region, Corp landing zone | 4–6 (Platform + 1 LZ) | 50–100 |
| **Foundation** | Platform complete, two landing zone types | 8–12 | 200–400 |
| **Migration Wave** | Parallel workload migrations, sandbox active | 15–25 | 800–1,500 |
| **Enterprise** | Full hierarchy, decommissioned MG in use | 30+ | 1,900+ |

### Pilot Phase

Deploy management group hierarchy and platform subscriptions. Migrate one non-production workload (e.g., dev/test ERP instance) into Corp landing zone. Validate policy inheritance, hub-spoke connectivity, and RBAC assignments.

### Foundation Phase

Add Online landing zone. Deploy central monitoring and backup policies. Establish PIM workflows for platform team. Document exception process for policy exemptions.

### Migration Wave Phase

Application teams receive pre-governed subscriptions. Migration factory pattern: assess → migrate → validate → cutover. Sandbox MG absorbs experimentation without polluting production governance.

### Enterprise Phase

Decommissioned MG receives subscriptions from retired on-premises systems. Policy inheritance ensures decommissioned subscriptions cannot provision new compute. Cost allocation via tags flows to business units.

---

## Architecture Diagram

See [diagrams/landing-zone-architecture.png](../diagrams/landing-zone-architecture.png) for the visual representation of management group hierarchy, hub-spoke topology, and identity plane integration.

---

## Related Documents

- [Management Group Hierarchy](management-group-hierarchy.md)
- [Hub-Spoke Network Design](hub-spoke-network-design.md)
- [Identity & Governance Design](identity-governance-design.md)
- [Design Decisions (ADR)](../docs/design-decisions.md)
