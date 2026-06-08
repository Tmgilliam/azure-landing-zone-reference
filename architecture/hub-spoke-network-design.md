# Hub-Spoke Network Design

**Document Owner:** Dr. Tatianna Gilliam  
**Classification:** Reference Architecture — Networking

---

## Overview

The connectivity architecture uses a **hub-spoke topology** deployed in the Platform Connectivity subscription. All application landing zones connect through the hub — no spoke-to-spoke peering. Centralized egress inspection via Azure Firewall is mandatory for production workloads.

See [ADR-001](../docs/design-decisions.md) for hub-spoke vs. Virtual WAN rationale.

---

## Hub VNet Design

| Component | Configuration |
|-----------|---------------|
| **Address space** | `10.0.0.0/16` (parameterized) |
| **AzureFirewallSubnet** | `10.0.0.0/26` |
| **GatewaySubnet** | `10.0.0.64/27` |
| **Shared services subnet** | `10.0.1.0/24` (DNS forwarders, jump boxes) |
| **Azure Firewall** | Standard tier; threat intelligence deny |
| **VPN Gateway** | Route-based; site-to-site to on-premises |
| **Private DNS** | Zones linked to hub and all spokes |

---

## Spoke VNet Design

Each landing zone subscription receives a spoke VNet from a Bicep module:

| Parameter | Corp Landing Zone | Online Landing Zone |
|-----------|-------------------|---------------------|
| **Address space** | `/16` per business unit | `/16` per application |
| **Peering** | To hub only | To hub only |
| **UDR default route** | `0.0.0.0/0` → Azure Firewall private IP | Same |
| **NSG default** | Deny inbound from internet | Allow 443 from App Gateway subnet |

---

## On-Premises Connectivity

Four on-premises sites connect via site-to-site VPN to the hub VPN Gateway:

- Corporate datacenter (primary ERP)
- Manufacturing facility A, B, C

BGP is not required for initial migration; static routes via UDRs. BGP adoption is planned for Phase 2 when route table maintenance becomes operational overhead.

---

## DNS Strategy

- **Private DNS zones** hosted in Connectivity subscription
- **Auto-registration** enabled on spoke VNets for `internal.gilliamhealth.com`
- **Azure DNS Private Resolver** deployed in hub for hybrid DNS forwarding to on-premises

---

## Spoke VNet Module

Each landing zone subscription deploys a spoke from the reusable module:

| Module | Scope | Purpose |
|--------|-------|---------|
| [bicep/spoke-vnet.bicep](../bicep/spoke-vnet.bicep) | Landing zone resource group | Spoke VNet, hub peering, UDR to firewall |

```bash
az deployment group create \
  --resource-group rg-lz-corp-erp \
  --template-file bicep/spoke-vnet.bicep \
  --parameters bicep/spoke-vnet.parameters.json
```

Corp spokes receive a single workload subnet. Online spokes add an Application Gateway subnet. All default routes point to the hub Azure Firewall private IP.

## Deployment

| Template | Scope |
|----------|-------|
| [bicep/hub-vnet.bicep](../bicep/hub-vnet.bicep) | Platform Connectivity RG |
| [bicep/spoke-vnet.bicep](../bicep/spoke-vnet.bicep) | Landing Zone RG |
