// =============================================================================
// hub-vnet.bicep
// Azure Landing Zone — Hub VNet with Azure Firewall
// =============================================================================
// Author: Dr. Tatianna Gilliam
// Scope: Resource Group (Platform Connectivity)
// =============================================================================

@description('Azure region for hub resources.')
param location string

@description('Hub VNet address prefix.')
param hubAddressPrefix string = '10.0.0.0/16'

@description('Deploy Azure Firewall in the hub.')
param deployFirewall bool = true

// -----------------------------------------------------------------------------
// Variables — Subnet prefixes derived from hub address space
// -----------------------------------------------------------------------------
var firewallSubnetPrefix = cidrSubnet(hubAddressPrefix, 26, 0)
var gatewaySubnetPrefix = cidrSubnet(hubAddressPrefix, 27, 1)
var sharedServicesPrefix = cidrSubnet(hubAddressPrefix, 24, 2)

// -----------------------------------------------------------------------------
// Hub Virtual Network
// Central connectivity point for all spoke VNets.
// -----------------------------------------------------------------------------
resource hubVnet 'Microsoft.Network/virtualNetworks@2023-11-01' = {
  name: 'vnet-hub-prod'
  location: location
  properties: {
    addressSpace: {
      addressPrefixes: [
        hubAddressPrefix
      ]
    }
    subnets: [
      {
        name: 'AzureFirewallSubnet'
        properties: {
          addressPrefix: firewallSubnetPrefix
        }
      }
      {
        name: 'GatewaySubnet'
        properties: {
          addressPrefix: gatewaySubnetPrefix
        }
      }
      {
        name: 'snet-shared-services'
        properties: {
          addressPrefix: sharedServicesPrefix
        }
      }
    ]
  }
  tags: {
    environment: 'production'
    workload: 'platform'
    component: 'connectivity'
  }
}

// -----------------------------------------------------------------------------
// Public IP — Azure Firewall
// -----------------------------------------------------------------------------
resource firewallPip 'Microsoft.Network/publicIPAddresses@2023-11-01' = if (deployFirewall) {
  name: 'pip-azfw-hub-prod'
  location: location
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
  properties: {
    publicIPAllocationMethod: 'Static'
  }
  tags: {
    environment: 'production'
    workload: 'platform'
  }
}

// -----------------------------------------------------------------------------
// Azure Firewall — Centralized egress inspection
// All spoke default routes point to this firewall's private IP.
// -----------------------------------------------------------------------------
resource firewall 'Microsoft.Network/azureFirewalls@2023-11-01' = if (deployFirewall) {
  name: 'azfw-hub-prod'
  location: location
  properties: {
    sku: {
      name: 'AZFW_VNet'
      tier: 'Standard'
    }
    ipConfigurations: [
      {
        name: 'configuration'
        properties: {
          subnet: {
            id: '${hubVnet.id}/subnets/AzureFirewallSubnet'
          }
          publicIPAddress: {
            id: firewallPip.id
          }
        }
      }
    ]
    threatIntelMode: 'Deny'
  }
  tags: {
    environment: 'production'
    workload: 'platform'
  }
}

// -----------------------------------------------------------------------------
// Outputs — Referenced by spoke templates for UDR next-hop
// -----------------------------------------------------------------------------
output hubVnetId string = hubVnet.id
output hubVnetName string = hubVnet.name
output firewallPrivateIp string = deployFirewall ? firewall.properties.ipConfigurations[0].properties.privateIPAddress : ''
