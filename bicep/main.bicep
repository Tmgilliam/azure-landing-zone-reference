// =============================================================================
// main.bicep
// Azure Landing Zone — Orchestration Module
// =============================================================================
// Author: Dr. Tatianna Gilliam
//
// Entry point for subscription-scoped platform deployment. Management groups
// deploy separately at tenant scope via management-groups.bicep.
// =============================================================================

targetScope = 'subscription'

@description('Azure region for platform resources.')
param location string = resourceGroup().location

@description('Hub VNet address prefix (e.g., 10.0.0.0/16).')
param hubAddressPrefix string = '10.0.0.0/16'

@description('Enable Azure Firewall in the hub VNet.')
param deployFirewall bool = true

// -----------------------------------------------------------------------------
// Resource Group — Connectivity
// -----------------------------------------------------------------------------
resource rgConnectivity 'Microsoft.Resources/resourceGroups@2023-07-01' = {
  name: 'rg-platform-connectivity'
  location: location
  tags: {
    environment: 'production'
    workload: 'platform'
    component: 'connectivity'
  }
}

// -----------------------------------------------------------------------------
// Hub VNet Module
// Deploys hub VNet, Azure Firewall, and VPN Gateway in connectivity RG.
// -----------------------------------------------------------------------------
module hubVnet 'hub-vnet.bicep' = {
  name: 'hubVnetDeployment'
  scope: rgConnectivity
  params: {
    location: location
    hubAddressPrefix: hubAddressPrefix
    deployFirewall: deployFirewall
  }
}

// -----------------------------------------------------------------------------
// Resource Group — Management
// -----------------------------------------------------------------------------
resource rgManagement 'Microsoft.Resources/resourceGroups@2023-07-01' = {
  name: 'rg-platform-management'
  location: location
  tags: {
    environment: 'production'
    workload: 'platform'
    component: 'management'
  }
}

// -----------------------------------------------------------------------------
// Log Analytics Workspace — Central monitoring
// All platform and landing zone diagnostics flow here.
// -----------------------------------------------------------------------------
resource logAnalytics 'Microsoft.OperationalInsights/workspaces@2023-09-01' = {
  name: 'law-platform-central'
  location: location
  scope: rgManagement
  properties: {
    sku: {
      name: 'PerGB2018'
    }
    retentionInDays: 365
    features: {
      enableLogAccessUsingOnlyResourcePermissions: true
    }
  }
  tags: {
    environment: 'production'
    workload: 'platform'
    component: 'management'
  }
}

// -----------------------------------------------------------------------------
// Outputs
// -----------------------------------------------------------------------------
output hubVnetId string = hubVnet.outputs.hubVnetId
output hubVnetName string = hubVnet.outputs.hubVnetName
output firewallPrivateIp string = hubVnet.outputs.firewallPrivateIp
output logAnalyticsWorkspaceId string = logAnalytics.id
