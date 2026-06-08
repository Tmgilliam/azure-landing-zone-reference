# Management Group Hierarchy

**Document Owner:** Dr. Tatianna Gilliam  
**Scenario:** Enterprise migration of 1,900 on-premises servers to Azure  
**Classification:** Reference Architecture — Governance

---

## Purpose

Management groups provide hierarchical organization for subscriptions and enable **policy and RBAC inheritance** across the estate. Without a deliberate hierarchy, each subscription becomes an island — governance is applied per-subscription, exceptions multiply, and audit scope grows linearly with every new workload.

This document defines the management group structure for a healthcare manufacturing enterprise migrating 1,900 servers. The hierarchy separates platform operations from application ownership, isolates experimentation, and provides a controlled path for resource retirement.

---

## Hierarchy Overview

```
Tenant Root Group
└── MG-Root (Organization Root)
    ├── MG-Platform
    │   ├── MG-Platform-Connectivity
    │   ├── MG-Platform-Identity
    │   └── MG-Platform-Management
    ├── MG-LandingZones
    │   ├── MG-LandingZones-Corp
    │   └── MG-LandingZones-Online
    ├── MG-Sandbox
    └── MG-Decommissioned
```

---

## Management Group Definitions

### Tenant Root Group

The tenant root management group is the top of the Azure AD tenant hierarchy. All custom management groups are descendants of this node. Azure Policy assignments at tenant root affect every subscription in the tenant — use sparingly.

**Governance role:** Global guardrails only. Assignments here should be universally applicable: require tagging, deny public IP creation on production scopes, enforce allowed locations.

### MG-Root (Organization Root)

The organization root management group sits directly under the tenant root and represents the enterprise boundary. All organizational management groups are children of MG-Root.

| Attribute | Value |
|-----------|-------|
| **Display Name** | Gilliam Health Systems (parameterized in Bicep) |
| **Subscriptions** | None directly — child MGs hold subscriptions |
| **Ownership** | Cloud Center of Excellence (CCoE) / Cloud Architecture |

**Policy inheritance:** MG-Root receives tenant root policies and assigns organization-wide initiatives: Microsoft Cloud Security Benchmark, resource tagging enforcement, and allowed Azure regions.

**Why this level exists:** Separates tenant-wide defaults from organization-specific governance. If the enterprise operates multiple business units under one tenant, MG-Root is the boundary for corporate policy without affecting partner or acquisition tenants.

---

### MG-Platform

Platform management groups host shared services consumed by all landing zones. No application workloads reside here.

| Child MG | Subscription Purpose | Example Resources |
|----------|---------------------|-------------------|
| **MG-Platform-Connectivity** | Hub VNet, firewall, gateways, DNS | Azure Firewall, VPN Gateway, Private DNS zones |
| **MG-Platform-Identity** | Identity infrastructure (if dedicated sub required) | Entra Domain Services, managed identity governance |
| **MG-Platform-Management** | Monitoring, automation, backup | Log Analytics, Azure Monitor, Automation Account |

**Policy inheritance:** Platform MGs inherit MG-Root policies and add platform-specific assignments:

- **Connectivity:** Require diagnostic settings on network resources; deny creation of standalone VNets (force spoke template).
- **Identity:** Enforce managed identity usage; restrict service principal creation without approval tag.
- **Management:** Require Log Analytics workspace association; enforce retention policies.

**RBAC model:** Platform team holds Contributor at respective platform MG scopes. Application teams have **Reader** at platform scopes — they can see shared services but cannot modify them.

**Why three platform children:** Separates blast radius. A misconfigured policy on Connectivity does not block Management subscription deployments. Billing and access reviews are scoped to the service domain.

---

### MG-LandingZones

Landing zone management groups contain application workload subscriptions. Two child groups reflect different security and connectivity postures.

#### MG-LandingZones-Corp

Internal-facing workloads: ERP systems (Sage 100, Scanco WMS), manufacturing execution, internal APIs, data warehouses.

| Attribute | Value |
|-----------|-------|
| **Network posture** | Hub-spoke peering only; no direct internet ingress |
| **Typical subscriptions** | 8–15 (by business unit or application domain) |
| **Server count (target)** | ~1,400 of 1,900 |

**Policy inheritance:** Corp inherits Platform and Root policies, plus:

- Deny public IP on NICs
- Require private endpoints for PaaS services
- Enforce encryption at rest (storage, SQL)
- Require backup tag on all compute resources

#### MG-LandingZones-Online

External-facing workloads: customer portals, partner integrations, e-commerce, public APIs.

| Attribute | Value |
|-----------|-------|
| **Network posture** | Ingress via Application Gateway / Front Door; egress through hub firewall |
| **Typical subscriptions** | 3–6 |
| **Server count (target)** | ~500 of 1,900 |

**Policy inheritance:** Online inherits Corp baseline with modifications:

- Allow public IP on specific tagged resources (ingress controllers)
- Require WAF on Application Gateway
- Enforce DDoS Protection Standard on VNets

**Why Corp and Online are siblings:** Different risk profiles require different policy sets. Placing them under a shared Landing Zones parent ensures both inherit platform guardrails while allowing posture-specific assignments without cross-contamination.

---

### MG-Sandbox

Experimentation and learning subscriptions. Developers, architects, and vendors test new services here without risking production governance.

| Attribute | Value |
|-----------|-------|
| **Subscription limit** | 2–4 active at any time |
| **Budget cap** | Enforced via Azure Budgets at MG scope |
| **Lifetime** | 90-day auto-expiry policy (tag-based) |

**Policy inheritance:** Sandbox inherits Root policies only — **not** full Platform or Landing Zone initiatives. Additional sandbox-specific policies:

- Deny creation of ExpressRoute circuits
- Deny peering to production hub VNet
- Restrict VM SKUs to cost-effective sizes
- Require `environment=sandbox` tag

**Why Sandbox is not under Landing Zones:** Inheritance is intentionally reduced. If Sandbox inherited Corp policies (deny public IP, require private endpoints), experimentation becomes impractical. Isolating Sandbox at the Root child level provides freedom without governance escape — Root policies still apply.

---

### MG-Decommissioned

Retired subscriptions from completed migrations or decommissioned on-premises systems. Resources are wound down; subscriptions are not deleted immediately (retention, legal hold, audit).

**Policy inheritance:** Decommissioned inherits Root policies plus restrictive overrides:

- Deny all resource creation (`denyAll` custom policy)
- Deny role assignment changes
- Allow only deletion operations

**Lifecycle:** Subscription moves to Decommissioned MG → resources deleted over 30–90 days → subscription cancelled. This prevents "zombie subscriptions" that accumulate cost and access sprawl.

**Why this matters at 1,900 servers:** Migration is not just provisioning — it is retirement. Without a Decommissioned MG, teams forget to clean up pilot subscriptions, test environments, and migrated-then-replaced resources. At scale, zombie subscriptions represent measurable cost and audit risk.

---

## Policy Inheritance Logic

Azure Policy evaluates assignments from the management group hierarchy downward. A policy assigned at MG-Root applies to all descendant subscriptions unless explicitly excluded.

```
Tenant Root
  └── Policy: Allowed locations (global)
      └── MG-Root
          └── Policy: Tagging initiative (org-wide)
              └── MG-Platform
                  └── Policy: Diagnostic settings (platform)
                      └── MG-Platform-Connectivity
                          └── Policy: No standalone VNets
                              └── [Connectivity Subscription] ✓ all inherited
              └── MG-LandingZones
                  └── Policy: Encryption at rest
                      └── MG-LandingZones-Corp
                          └── Policy: Deny public IP
                              └── [Corp ERP Subscription] ✓ all inherited
              └── MG-Sandbox
                  └── Policy: Budget alerts, SKU restrictions
                      └── [Sandbox Subscription] ✓ Root + Sandbox only
```

### Inheritance Rules Applied in This Architecture

1. **Broadest scope, fewest policies** — Tenant root and MG-Root carry only universal guardrails.
2. **Platform policies do not flow to Sandbox** — Sandbox is a direct child of MG-Root, not MG-Platform.
3. **Landing zone policies are additive** — Corp and Online add posture-specific policies on top of inherited platform and root policies.
4. **Decommissioned uses deny-all overrides** — Explicit policy to block creation, layered on inherited policies.
5. **Exemptions require approval** — Policy exemptions at Corp/Online scope require CCoE approval with documented justification and expiry date.

---

## RBAC Inheritance Alignment

RBAC role assignments at management group scope inherit to all child subscriptions. This architecture maps Entra ID groups to scopes:

| Entra ID Group | Scope | Role |
|----------------|-------|------|
| `grp-platform-connectivity-admins` | MG-Platform-Connectivity | Contributor |
| `grp-platform-management-admins` | MG-Platform-Management | Contributor |
| `grp-landingzone-corp-owners` | MG-LandingZones-Corp | Owner (with PIM) |
| `grp-landingzone-online-owners` | MG-LandingZones-Online | Owner (with PIM) |
| `grp-sandbox-contributors` | MG-Sandbox | Contributor |
| `grp-cloud-architects` | MG-Root | Reader (all scopes) |
| `grp-security-auditors` | MG-Root | Security Reader |

PIM is required for Owner and Contributor at Landing Zone scopes. Standing Owner assignments are not permitted.

---

## Why This Structure Reduces Governance Drift

| Risk Without Hierarchy | How This Structure Mitigates |
|------------------------|------------------------------|
| Per-subscription policy assignment | Policies assigned once at MG scope; new subscriptions inherit automatically |
| Inconsistent network topology | Platform Connectivity MG enforces hub-spoke; standalone VNets denied |
| Sandbox pollution of production | Sandbox isolated from Platform/Landing Zone inheritance chain |
| Orphaned resources post-migration | Decommissioned MG with deny-all prevents new resources; forces cleanup |
| Access sprawl | RBAC at MG scope with PIM; group-based, not individual assignments |
| Audit scope explosion | Auditors review MG-level assignments, not per-subscription configurations |

At 1,900 servers across 30+ subscriptions, manual governance does not scale. This hierarchy makes compliance the default state for every new subscription — the architecture does the enforcement; teams focus on workloads.

---

## Subscription Placement Guidelines

| Workload Type | Target MG | Example |
|---------------|-----------|---------|
| Hub VNet, firewall, VPN | MG-Platform-Connectivity | `sub-platform-connectivity-prod` |
| Log Analytics, monitoring | MG-Platform-Management | `sub-platform-management-prod` |
| ERP, WMS, internal apps | MG-LandingZones-Corp | `sub-lz-corp-erp-prod` |
| Customer portal, APIs | MG-LandingZones-Online | `sub-lz-online-portal-prod` |
| POC, training, vendor test | MG-Sandbox | `sub-sandbox-dev-001` |
| Retired pilot, replaced system | MG-Decommissioned | `sub-decom-legacy-wms` |

---

## Deployment

Management group hierarchy is deployed via Bicep at tenant scope. See [bicep/management-groups.bicep](../bicep/management-groups.bicep) and deployment instructions in [README.md](../README.md).

---

## Related Documents

- [Landing Zone Overview](landing-zone-overview.md)
- [Identity & Governance Design](identity-governance-design.md)
- [Design Decisions — Policy-Driven Governance](../docs/design-decisions.md)
