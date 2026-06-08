# Architecture Decision Records

**Document Owner:** Dr. Tatianna Gilliam  
**Project:** Azure Landing Zone — Reference Architecture  
**Format:** ADR (Architecture Decision Record)

---

## ADR-001: Hub-Spoke vs. Azure Virtual WAN

| Field | Value |
|-------|-------|
| **Status** | Accepted |
| **Date** | June 2026 |
| **Decision Makers** | Cloud Architecture, Network Engineering, Security |

### Context

The enterprise is migrating 1,900 on-premises servers to Azure, concentrated in two primary regions (East US 2 and Central US). On-premises connectivity exists via site-to-site VPN from three manufacturing facilities and one corporate datacenter. Application teams require predictable network paths for ERP integration (Sage 100, Scanco WMS) and manufacturing floor systems.

Two network topologies were evaluated:

- **Hub-spoke** with centralized hub VNet, Azure Firewall, and VNet peering to application spokes
- **Azure Virtual WAN** with managed hub, secured hub (Azure Firewall integrated), and branch/site connectivity

### Decision

**Hub-spoke topology** for initial deployment and migration waves. Virtual WAN remains the documented upgrade path if the organization expands to five or more regions with dynamic branch connectivity requirements.

### Rationale

| Factor | Hub-Spoke | Virtual WAN |
|--------|-----------|-------------|
| **Routing control** | Explicit UDRs; platform team owns every path | Microsoft-managed routing; less granular control |
| **Cost predictability** | Firewall and gateway costs are line-item visible | VWAN hub units + data processing charges scale opaquely |
| **Team familiarity** | Network team understands peering and UDRs | Requires VWAN-specific operational training |
| **Migration fit** | Spokes map 1:1 to application domains | Better for greenfield global mesh, not lift-and-shift waves |
| **Firewall inspection** | Azure Firewall in hub; all egress inspected | Secured hub option available but adds VWAN complexity |

For a healthcare manufacturing enterprise with concentrated geography and legacy ERP systems that depend on stable IP addressing and predictable latency, hub-spoke provides the operational transparency the platform team needs during a high-velocity migration.

### Consequences

- **Positive:** Platform team can troubleshoot connectivity without VWAN-specific tooling. Spoke templates are repeatable per application domain.
- **Positive:** Hub VNet sizing and firewall rules are auditable and version-controlled in Bicep.
- **Negative:** Multi-region expansion requires explicit hub-spoke design per region; not auto-meshed.
- **Negative:** Peering limits (500 per VNet) must be monitored as subscription count grows beyond 30.
- **Mitigation:** Document Virtual WAN migration trigger criteria: five or more regions, 20 or more branch sites, or requirement for any-to-any transitive routing without manual UDR management.

### Business Impact

Manufacturing downtime from network misconfiguration is measured in production hours, not IT tickets. Hub-spoke gives the operations team — the same team that managed on-premises ERP connectivity — a model they can understand and validate before cutover.

---

## ADR-002: Policy-Driven Governance vs. Manual Controls

| Field | Value |
|-------|-------|
| **Status** | Accepted |
| **Date** | June 2026 |
| **Decision Makers** | Cloud Architecture, Security, Compliance |

### Context

At 1,900 servers and 30+ subscriptions, manual governance (runbooks, approval emails, quarterly access reviews without enforcement) cannot keep pace with migration velocity. The organization has experienced governance drift in prior cloud experiments: untagged resources, public IPs on internal workloads, and standing Owner assignments that were never revoked.

### Decision

**Azure Policy as the primary governance enforcement mechanism.** Manual controls (change advisory board, approval workflows) supplement policy for exceptions — they do not replace it.

### Rationale

- **Deny policies** prevent non-compliant resource creation at the ARM layer. A developer cannot accidentally deploy a public-facing storage account in a Corp landing zone — the API rejects it.
- **Audit policies** surface drift without blocking, enabling gradual remediation during migration waves.
- **Inheritance via management groups** means a new subscription is governed the moment it is placed in the hierarchy — no per-subscription configuration required.
- **Compliance dashboard** in Azure Policy provides continuous audit evidence, reducing quarterly scramble for compliance reports.

Manual controls fail because they depend on human compliance at the moment of provisioning. During a migration factory moving 50 servers per week, humans skip steps. Policy does not.

### Consequences

- **Positive:** Governance scales linearly with subscriptions, not with headcount.
- **Positive:** Audit evidence is continuous, not point-in-time.
- **Negative:** Policy authoring requires upfront investment; poorly written policies block legitimate deployments.
- **Negative:** Exception process must be formalized — policy exemptions with expiry dates and documented justification.
- **Mitigation:** Deploy policies in `audit` effect first during pilot; switch to `deny` after validation. Maintain exemption registry reviewed monthly by CCoE.

### Business Impact

Healthcare manufacturing operates under regulatory scrutiny. Policy-driven governance converts compliance from a periodic audit event into an architectural property — reducing risk exposure and audit remediation cost.

---

## ADR-003: Microsoft Entra ID as Identity Plane vs. Hybrid Active Directory

| Field | Value |
|-------|-------|
| **Status** | Accepted |
| **Date** | June 2026 |
| **Decision Makers** | Cloud Architecture, Identity Engineering, Application Owners |

### Context

The enterprise operates on-premises Active Directory integrated with Sage 100, Scanco WMS, and manufacturing floor systems. All human identities exist in AD today. Azure adoption requires an identity strategy that supports migration transition without perpetuating AD dependency for cloud-native workloads.

### Decision

**Microsoft Entra ID as the authoritative identity plane for Azure.** Hybrid identity (Entra Connect sync) supports transition for legacy applications requiring AD authentication. New cloud-native workloads use Entra ID exclusively — no AD dependency.

### Rationale

| Factor | Entra ID Primary | AD Primary (hybrid forever) |
|--------|------------------|----------------------------|
| **Conditional Access** | Native; enforces MFA, device compliance, location | Requires AD FS or additional infrastructure |
| **PIM** | Native just-in-time elevation for Azure RBAC | No equivalent for ARM-level access |
| **Managed identities** | First-class; no credential rotation | Not applicable to AD |
| **Microsoft roadmap** | All new identity features are Entra-first | AD is in maintenance mode for cloud |
| **Operational cost** | No AD DS VMs in Azure for identity | Requires DCs or Entra Domain Services |

Hybrid sync is a bridge, not a destination. Applications that require AD authentication (legacy ERP during transition) sync identities to Entra ID. Applications deployed natively in Azure use Entra ID groups for RBAC, managed identities for service-to-service auth, and Conditional Access for human access.

### Consequences

- **Positive:** PIM and Conditional Access enforce zero-standing-privilege for cloud operations.
- **Positive:** Managed identities eliminate credential sprawl for application services.
- **Negative:** Legacy ERP may require extended hybrid sync during migration — not an immediate cutover.
- **Negative:** Application teams must update auth patterns for cloud-native deployments.
- **Mitigation:** Maintain hybrid sync for Corp landing zone during migration waves. Set target date for Entra ID-only on new deployments. Document AD dependency inventory per application.

### Business Impact

Identity is the highest-value attack surface. Entra ID as the identity plane reduces credential theft risk and aligns access governance with the same PIM workflows auditors expect in regulated industries.

---

## ADR-004: Bicep vs. Terraform for Infrastructure-as-Code

| Field | Value |
|-------|-------|
| **Status** | Accepted |
| **Date** | June 2026 |
| **Decision Makers** | Cloud Architecture, Platform Engineering |

### Context

The platform team needs IaC for management group deployment (tenant scope), policy assignments, hub VNet provisioning, and repeatable spoke templates. The organization is Azure-only — no multi-cloud requirement.

### Decision

**Bicep** as the IaC standard for all Azure Landing Zone components.

### Rationale

| Factor | Bicep | Terraform |
|--------|-------|-----------|
| **ARM integration** | Native; no state file abstraction | Provider-based; state management required |
| **Tenant-scope deployment** | Supported (`targetScope = 'tenant'`) | Supported but less common in examples |
| **Day-zero support** | New Azure features available at launch | Provider lag for new resource types |
| **State management** | ARM is the source of truth | Remote state backend required (storage account, locking) |
| **Team learning curve** | Lower for Azure-focused teams | Higher; HCL + provider ecosystem |
| **Module registry** | AVM (Azure Verified Modules) | Terraform Registry (multi-cloud) |

For an Azure-only enterprise where the platform team owns the templates and workload teams consume modules, Bicep eliminates state file management overhead and provides same-day support for new Azure resource types. Terraform remains the right choice for multi-cloud or teams with existing Terraform expertise — neither applies here.

### Consequences

- **Positive:** No remote state backend to secure and maintain.
- **Positive:** `az bicep decompile` enables import of existing resources.
- **Negative:** No multi-cloud portability (not a requirement).
- **Negative:** Smaller community module ecosystem than Terraform (mitigated by AVM).
- **Mitigation:** Adopt Azure Verified Modules where available. Maintain internal module library for spoke templates.

### Business Impact

IaC reduces deployment time from days to minutes and eliminates configuration drift. Bicep lowers the operational overhead of maintaining the IaC platform itself — the team spends time on architecture, not state file troubleshooting.

---

## ADR-005: Phased Migration Sequencing — Platform Before Workloads

| Field | Value |
|-------|-------|
| **Status** | Accepted |
| **Date** | June 2026 |
| **Decision Makers** | Cloud Architecture, Program Management, Application Owners |

### Context

Enterprise migration programs face pressure to show progress quickly. Application owners request subscriptions immediately. Without enforced sequencing, workloads deploy into default subscriptions and must be retrofitted into governance — a pattern that has failed in prior cloud initiatives.

### Decision

**Platform Landing Zone deploys completely before any application workload subscription is provisioned.** Sequencing is non-negotiable.

### Deployment Sequence

| Phase | Scope | Gate Criteria |
|-------|-------|---------------|
| **Phase 0** | Management group hierarchy | Hierarchy deployed; RBAC assigned; verified in portal |
| **Phase 1** | Platform — Connectivity | Hub VNet, firewall, VPN gateway operational; DNS zones configured |
| **Phase 2** | Platform — Identity | Entra ID integration validated; PIM configured; Conditional Access baselines |
| **Phase 3** | Platform — Management | Log Analytics, monitoring, backup policies deployed; diagnostic settings flowing |
| **Phase 4** | Policy assignments | Root, Platform, and Landing Zone policies deployed in audit mode |
| **Phase 5** | Pilot workload | Single non-prod workload migrated to Corp landing zone; policies switched to deny |
| **Phase 6** | Migration waves | Application subscriptions provisioned from templates; parallel migrations begin |

### Rationale

- **Retrofit is more expensive than upfront design.** Moving a subscription between management groups, re-peering VNets, and re-assigning policies on live workloads introduces outage risk.
- **Platform services are dependencies.** Application teams cannot connect to a hub that does not exist, authenticate through PIM that is not configured, or send logs to a workspace that is not provisioned.
- **Governance before velocity.** The first 50 servers set the pattern. If they deploy ungoverned, the remaining 1,850 inherit the exception.

### Consequences

- **Positive:** Every workload inherits a validated, operational platform from day one.
- **Positive:** Migration factory operates against repeatable templates — no per-team customization of governance.
- **Negative:** 4–6 week platform deployment before first workload migration. Requires executive sponsorship to resist early workload pressure.
- **Negative:** Application teams perceive delay — must be communicated as risk reduction, not bureaucracy.
- **Mitigation:** Deploy Sandbox MG early (Phase 1) so application teams can experiment in governed isolation while platform completes.

### Business Impact

A 1,900-server migration is a multi-year program. Six weeks of platform investment prevents six months of remediation. The sequencing decision is the single highest-leverage architectural choice in the program — it determines whether governance compounds or erodes.

---

## Decision Log

| ADR | Title | Status |
|-----|-------|--------|
| ADR-001 | Hub-Spoke vs. Virtual WAN | Accepted |
| ADR-002 | Policy-Driven Governance | Accepted |
| ADR-003 | Entra ID as Identity Plane | Accepted |
| ADR-004 | Bicep vs. Terraform | Accepted |
| ADR-005 | Platform-First Sequencing | Accepted |

---

## Related Documents

- [Landing Zone Overview](../architecture/landing-zone-overview.md)
- [Management Group Hierarchy](../architecture/management-group-hierarchy.md)
- [CAF Alignment](caf-alignment.md)
- [WAF Alignment](waf-alignment.md)
