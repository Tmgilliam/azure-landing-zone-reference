# WAF Alignment

**Document Owner:** Dr. Tatianna Gilliam  
**Framework:** [Azure Well-Architected Framework](https://learn.microsoft.com/azure/well-architected/)

---

## Reliability Pillar

| Design Principle | Implementation |
|------------------|----------------|
| **Simplify operations** | Hub-spoke with centralized shared services; single connectivity model |
| **Ensure resiliency** | Zone-redundant VPN Gateway; Azure Firewall Standard with threat intel |
| **Test with chaos** | Sandbox MG for failure injection without production impact |
| **Monitoring** | Central Log Analytics workspace; diagnostic settings policy on all resources |
| **Backup** | Azure Backup policies assigned at Landing Zones MG scope |

## Security Pillar

| Design Principle | Implementation |
|------------------|----------------|
| **Plan security readiness** | Platform deploys before workloads; security baseline inherited |
| **Design to protect applications** | Corp/Online separation; deny public IP on Corp NICs |
| **Design to protect data** | Encryption at rest policies; private endpoints for PaaS |
| **Design to protect infrastructure** | Azure Firewall egress inspection; NSGs on all subnets |
| **Design for security operations** | Defender for Cloud; PIM for privileged access; audit logs to LAW |

## Cost Optimization (Secondary)

| Design Principle | Implementation |
|------------------|----------------|
| **Plan for cost** | Tagging policies for showback; Sandbox budget caps |
| **Optimize usage** | Allowed VM SKU policy in Sandbox; right-sizing reviews |

## Operational Excellence (Secondary)

| Design Principle | Implementation |
|------------------|----------------|
| **Ensure standard deployments** | Bicep templates for all platform and spoke resources |
| **Instrument for observability** | Diagnostic settings to central Log Analytics |
| **Automate operations** | Azure Automation in Management subscription |

## Performance Efficiency

Not a primary driver for this migration scenario. Hub-spoke in two regions provides adequate latency for ERP workloads. Performance review triggers at 500+ concurrent users per spoke.
