# Security Baseline

**Document Owner:** Dr. Tatianna Gilliam  
**Classification:** Reference Architecture — Security

---

## Baseline Controls

### Identity & Access

- Microsoft Entra ID as primary identity plane
- MFA required for all management portal access (Conditional Access)
- PIM for Owner and Contributor at Landing Zone scopes
- No standing Owner assignments in production
- Managed identities for service-to-service authentication
- Quarterly access reviews via Entra ID Access Reviews

### Network Security

- Hub-spoke topology with mandatory hub peering
- Azure Firewall Standard for centralized egress inspection
- No direct spoke-to-spoke peering
- Corp landing zones: deny public IP on NICs (Azure Policy)
- Online landing zones: WAF on Application Gateway; DDoS Protection Standard
- Private endpoints for PaaS services in Corp landing zones

### Data Protection

- Encryption at rest enforced via Azure Policy (storage, SQL, disks)
- TLS 1.2 minimum for all service endpoints
- Customer-managed keys (CMK) for sensitive data stores (healthcare PHI)
- Backup encryption enabled; 365-day retention in Log Analytics

### Threat Protection

- Microsoft Defender for Cloud enabled at MG-Root scope
- Defender for Servers Plan 2 on all production VMs
- Threat intelligence deny mode on Azure Firewall
- Security alerts routed to SOC via Log Analytics action groups

### Governance & Compliance

- Microsoft Cloud Security Benchmark initiative assigned at MG-Root
- Policy exemptions require documented justification and 90-day expiry
- Diagnostic settings required on all resources (audit → deny phased)
- Resource tagging enforced for cost allocation and audit scope

### Decommissioned Controls

- Deny-all resource creation policy on Decommissioned MG
- Deny role assignment changes on decommissioned subscriptions
- 30–90 day resource deletion window before subscription cancellation

---

## Compliance Alignment

This baseline supports alignment with:

- HIPAA Security Rule (healthcare manufacturing context)
- SOC 2 Type II control mapping (via MCSB initiative)
- NIST CSF Identify, Protect, Detect functions

Formal compliance certification requires organizational process evidence beyond technical controls. This baseline provides the technical foundation.
