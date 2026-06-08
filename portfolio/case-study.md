# Case Study — Azure Landing Zone Reference Architecture

**Author:** Dr. Tatianna Gilliam, DBA  
**Role Target:** VP Cloud Architect / Solutions Architect

---

## Situation

Gilliam Health Systems, a healthcare manufacturing enterprise, operates 1,900 on-premises servers supporting ERP (Sage 100), warehouse management (Scanco WMS), and manufacturing execution systems across four facilities. Leadership mandates Azure adoption within 24 months. Prior cloud experiments produced ungoverned subscriptions, standing privileged access, and audit findings that required a quarter of remediation before production workloads could proceed.

The cloud program requires an architecture that supports migration velocity without sacrificing governance — and must be operable by teams with deep ERP and manufacturing experience, not just cloud-native specialists.

## Task

Design an enterprise Azure Landing Zone reference architecture that:

- Establishes governance before the first workload migrates
- Scales from pilot (50 servers) to full migration (1,900 servers) without redesign
- Aligns with Microsoft CAF Govern methodology and WAF Security/Reliability pillars
- Provides deployable infrastructure-as-code for repeatable platform provisioning
- Accounts for operational reality in regulated manufacturing environments

## Action

- **Defined management group hierarchy** with five tiers: Platform (Connectivity, Identity, Management), Landing Zones (Corp, Online), Sandbox, and Decommissioned — each with distinct policy inheritance logic
- **Selected hub-spoke networking** over Virtual WAN for operational transparency during lift-and-shift migration; documented VWAN migration trigger criteria
- **Established Entra ID as identity plane** with PIM, Conditional Access, and group-based RBAC at management group scope
- **Implemented policy-driven governance** via Azure Policy deny-at-creation guardrails, replacing manual runbook compliance
- **Authored Bicep templates** for tenant-scope management group deployment, policy assignments, and hub VNet provisioning
- **Enforced platform-first sequencing** — connectivity, identity, and management deploy before any application subscription is provisioned
- **Designed Corp/Online separation** reflecting different security postures for internal ERP vs. external-facing applications

## Result

- Governance is inherited by default for every new subscription placed in the hierarchy — no per-subscription configuration
- Platform deployment sequencing reduces retrofit risk that has failed prior cloud initiatives
- Architecture scales structurally from pilot to 1,900 servers (30+ subscriptions) without redesign
- Decommissioned management group provides governed retirement path for migrated on-premises systems
- Portfolio demonstrates enterprise architecture capability grounded in 10+ years of ERP and manufacturing operations experience

## Artifacts

| Artifact | Location |
|----------|----------|
| Architecture overview | `architecture/landing-zone-overview.md` |
| Management group design | `architecture/management-group-hierarchy.md` |
| Bicep templates | `bicep/` |
| Architecture decision records | `docs/design-decisions.md` |
| Architecture diagram | `diagrams/landing-zone-architecture.png` |
