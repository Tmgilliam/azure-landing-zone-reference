# CAF Alignment

**Document Owner:** Dr. Tatianna Gilliam  
**Framework:** [Microsoft Cloud Adoption Framework](https://learn.microsoft.com/azure/cloud-adoption-framework/)

---

## Govern Methodology Mapping

| CAF Govern Discipline | Implementation | Evidence |
|-----------------------|----------------|----------|
| **Policy & Compliance** | Azure Policy initiatives at MG scope; exemption registry | `bicep/policy-assignments.bicep` |
| **Resource Organization** | Five-tier management group hierarchy | `bicep/management-groups.bicep` |
| **Identity Baseline** | Entra ID primary; PIM; Conditional Access | `architecture/identity-governance-design.md` |
| **Network Topology** | Hub-spoke with centralized egress | `architecture/hub-spoke-network-design.md` |
| **Security Baseline** | MCSB initiative; Defender for Cloud | `docs/security-baseline.md` |
| **Cost Management** | Tagging policies; budget alerts at Sandbox MG | Policy assignments |

## Ready Methodology Mapping

| CAF Ready Area | Landing Zone Design Area | Status |
|----------------|--------------------------|--------|
| Azure AD / Entra ID | Identity | Designed |
| Management Groups | Resource Organization | Deployable (Bicep) |
| Azure Policy | Governance | Deployable (Bicep) |
| Networking | Network Topology | Designed |
| Logging & Monitoring | Management | Deployable (Bicep) |

## Adoption Phases

1. **Define Strategy** — Business case for 1,900-server migration; CAF Govern as operating model
2. **Ready** — Platform landing zone deployment (this reference architecture)
3. **Adopt** — Migration waves into Corp/Online landing zones
4. **Govern** — Continuous policy compliance; exemption management
5. **Manage** — Central monitoring, backup, patch management via Platform Management subscription
