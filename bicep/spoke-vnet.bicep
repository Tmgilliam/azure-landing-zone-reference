// =============================================================================
// spoke-vnet.bicep
// Azure Landing Zone — Application Spoke VNet Module
// =============================================================================
// Author: Dr. Tatianna Gilliam
// Scope: Resource Group (Landing Zone subscription)
//
// Deploys a spoke VNet with hub peering and default route to Azure Firewall.
// Consumed by Corp and Online landing zone subscriptions.
// =============================================================================

@description('Azure region for spoke resources.')
param location string

@description('Spoke VNet address prefix (e.g., 10.1.0.0/16).')
param spokeAddressPrefix string

@description('Resource ID of the hub VNet to peer with.')
param hubVnetId string

@description('Name of the hub VNet (required for peering resource name).')
param hubVnetName string

@description('Azure Firewall private IP in the hub — next hop for default route.')
param firewallPrivateIp string

@description('Landing zone type determines naming and tagging.')
@allowed([
  'corp'
  'online'
])
param landingZoneType string = 'corp'

@description('Workload name suffix for resource naming (e.g., erp, portal).')
param workloadName string = 'app'

// -----------------------------------------------------------------------------
// Variables
// -----------------------------------------------------------------------------
var spokeVnetName = 'vnet-spoke-${landingZoneType}-${workloadName}'
var peeringToHubName = 'peer-${spokeVnetName}-to-${hubVnetName}'
var peeringFromHubName = 'peer-${hubVnetName}-to-${spokeVnetName}'
var routeTableName = 'rt-spoke-${landingZoneType}-${workloadName}'

var workloadSubnetPrefix = cidrSubnet(spokeAddressPrefix, 24, 0)
var appGatewaySubnetPrefix = cidrSubnet(spokeAddressPrefix, 24, 1)

// -----------------------------------------------------------------------------
// Spoke Virtual Network
// -----------------------------------------------------------------------------
resource spokeVnet 'Microsoft.Network/virtualNetworks@2023-11-01' = {
  name: spokeVnetName
  location: location
  properties: {
    addressSpace: {
      addressPrefixes: [
        spokeAddressPrefix
      ]
    }
    subnets: landingZoneType == 'online' ? [
      {
        name: 'snet-workloads'
        properties: {
          addressPrefix: workloadSubnetPrefix
        }
      }
      {
        name: 'snet-appgateway'
        properties: {
          addressPrefix: appGatewaySubnetPrefix
        }
      }
    ] : [
      {
        name: 'snet-workloads'
        properties: {
          addressPrefix: workloadSubnetPrefix
        }
      }
    ]
  }
  tags: {
    environment: 'production'
    landingZone: landingZoneType
    workload: workloadName
  }
}

// -----------------------------------------------------------------------------
// Peering — Spoke to Hub
// Allows forwarded traffic for hub inspection and on-premises reachability.
// -----------------------------------------------------------------------------
resource peeringSpokeToHub 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-11-01' = {
  parent: spokeVnet
  name: peeringToHubName
  properties: {
    remoteVirtualNetwork: {
      id: hubVnetId
    }
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: true
    allowGatewayTransit: false
    useRemoteGateways: false
  }
}

// -----------------------------------------------------------------------------
// Route Table — Force egress through hub Azure Firewall
// -----------------------------------------------------------------------------
resource routeTable 'Microsoft.Network/routeTables@2023-11-01' = {
  name: routeTableName
  location: location
  properties: {
    disableBgpRoutePropagation: false
    routes: [
      {
        name: 'default-to-firewall'
        properties: {
          addressPrefix: '0.0.0.0/0'
          nextHopType: 'VirtualAppliance'
          nextHopIpAddress: firewallPrivateIp
        }
      }
    ]
  }
  tags: {
    environment: 'production'
    landingZone: landingZoneType
    workload: workloadName
  }
}

// -----------------------------------------------------------------------------
// Associate route table with workload subnet
// -----------------------------------------------------------------------------
resource subnetRouteAssociation 'Microsoft.Network/virtualNetworks/subnets@2023-11-01' = {
  parent: spokeVnet
  name: 'snet-workloads'
  properties: {
    addressPrefix: workloadSubnetPrefix
    routeTable: {
      id: routeTable.id
    }
  }
  dependsOn: [
    peeringSpokeToHub
  ]
}

// -----------------------------------------------------------------------------
// Outputs — Used by workload deployment pipelines
// -----------------------------------------------------------------------------
output spokeVnetId string = spokeVnet.id
output spokeVnetName string = spokeVnet.name
output workloadSubnetId string = '${spokeVnet.id}/subnets/snet-workloads'
