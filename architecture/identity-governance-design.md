# Identity & Governance Design

**Document Owner:** Dr. Tatianna Gilliam  
**Classification:** Reference Architecture — Identity

---

## Identity Plane

Microsoft Entra ID is the authoritative identity plane for all Azure resources. Hybrid sync (Entra Connect) supports legacy ERP authentication during migration; new workloads use Entra ID exclusively.

---

## RBAC Model

| Principle | Implementation |
|-----------|----------------|
| **Least privilege** | No standing Owner; PIM activation required |
| **Group-based access** | Entra ID security groups mapped to RBAC at MG scope |
| **Separation of duties** | Platform team ≠ Landing zone application owners |
| **Auditability** | PIM activation logs to Log Analytics; 90-day access reviews |

### Role Assignments

| Group | Scope | Role | Activation |
|-------|-------|------|------------|
| `grp-platform-admins` | MG-Platform | Contributor | PIM — 8 hours |
| `grp-lz-corp-owners` | MG-LandingZones-Corp | Owner | PIM — 4 hours |
| `grp-lz-online-owners` | MG-LandingZones-Online | Owner | PIM — 4 hours |
| `grp-sandbox-users` | MG-Sandbox | Contributor | Standing (budget-capped) |
| `grp-security-readers` | MG-Root | Security Reader | Standing |
| `grp-cloud-architects` | MG-Root | Reader | Standing |

---

## Conditional Access

Baseline policies applied at Entra ID tenant level:

1. Require MFA for all Azure management portal access
2. Require compliant or hybrid-joined device for Contributor+ roles
3. Block legacy authentication protocols
4. Require MFA for PIM role activation

---

## Azure Policy Governance

Policy assignments are layered by management group scope. See [management-group-hierarchy.md](management-group-hierarchy.md) for inheritance logic.

| Template | Scope |
|----------|-------|
| [bicep/policy-assignments.bicep](../bicep/policy-assignments.bicep) | MG-Root — org-wide guardrails |
| [bicep/policy-assignments-corp.bicep](../bicep/policy-assignments-corp.bicep) | MG-LandingZones-Corp — internal workload posture |

### Initiative Assignments by Scope

| Scope | Initiative | Effect |
|-------|-----------|--------|
| MG-Root | `Microsoft cloud security benchmark` | Audit → Deny (phased) |
| MG-Root | `Enforce tagging` | Deny |
| MG-LandingZones-Corp | `Deny public IP on NICs` | Deny |
| MG-LandingZones-Corp | `Require private endpoints` | Audit |
| MG-Sandbox | `Allowed VM SKUs` | Deny |
| MG-Decommissioned | `Deny all resource creation` | Deny |

---

## Exception Process

1. Application owner submits exemption request with business justification
2. Cloud architect reviews against risk criteria
3. Exemption granted with 90-day expiry and `exemption-approved` tag
4. Monthly review by CCoE; expired exemptions auto-removed
