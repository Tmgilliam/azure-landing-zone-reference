// =============================================================================
// management-groups.bicep
// Azure Landing Zone — Management Group Hierarchy
// =============================================================================
// Author: Dr. Tatianna Gilliam
// Scope: Tenant (deploy with `az deployment tenant create`)
//
// Deploys the enterprise management group hierarchy for a 1,900-server migration
// scenario. Policy and RBAC assignments are defined in separate templates;
// this module establishes the organizational structure and inheritance chain.
// =============================================================================

targetScope = 'tenant'

// -----------------------------------------------------------------------------
// Parameters
// -----------------------------------------------------------------------------

@description('Display name for the organization root management group.')
param rootDisplayName string = 'Gilliam Health Systems'

@description('Prefix for management group resource names. Use lowercase alphanumeric only.')
@minLength(3)
@maxLength(10)
param namePrefix string = 'mg'

// -----------------------------------------------------------------------------
// Variables — Management Group IDs
// Bicep management group names must be unique within the tenant.
// -----------------------------------------------------------------------------

var mgRootName              = '${namePrefix}-root'
var mgPlatformName          = '${namePrefix}-platform'
var mgPlatformConnectivity  = '${namePrefix}-platform-connectivity'
var mgPlatformIdentity      = '${namePrefix}-platform-identity'
var mgPlatformManagement    = '${namePrefix}-platform-management'
var mgLandingZonesName      = '${namePrefix}-landingzones'
var mgLandingZonesCorp      = '${namePrefix}-landingzones-corp'
var mgLandingZonesOnline    = '${namePrefix}-landingzones-online'
var mgSandboxName           = '${namePrefix}-sandbox'
var mgDecommissionedName    = '${namePrefix}-decommissioned'

// Tenant root is the parent for the organization root MG
var tenantRootId = tenantResourceId('Microsoft.Management/managementGroups', tenant().tenantId)

// -----------------------------------------------------------------------------
// Organization Root Management Group
// Top of the enterprise hierarchy. All org MGs are descendants of this node.
// Governance: Assign org-wide initiatives here (tagging, allowed regions).
// -----------------------------------------------------------------------------
resource mgRoot 'Microsoft.Management/managementGroups@2023-04-01' = {
  name: mgRootName
  scope: tenant()
  properties: {
    displayName: rootDisplayName
    details: {
      parent: {
        id: tenantRootId
      }
    }
  }
}

// -----------------------------------------------------------------------------
// Platform Management Group
// Parent for shared platform services: connectivity, identity, management.
// No application workloads. Platform team owns subscriptions under this tree.
// Governance: Platform-specific policies inherit to all three child MGs.
// -----------------------------------------------------------------------------
resource mgPlatform 'Microsoft.Management/managementGroups@2023-04-01' = {
  name: mgPlatformName
  scope: tenant()
  properties: {
    displayName: 'Platform'
    details: {
      parent: {
        id: mgRoot.id
      }
    }
  }
  dependsOn: [
    mgRoot
  ]
}

// -----------------------------------------------------------------------------
// Platform — Connectivity
// Hosts hub VNet, Azure Firewall, VPN/ExpressRoute gateways, Private DNS.
// Governance: Deny standalone VNets; require diagnostic settings on network resources.
// -----------------------------------------------------------------------------
resource mgPlatformConnectivity 'Microsoft.Management/managementGroups@2023-04-01' = {
  name: mgPlatformConnectivity
  scope: tenant()
  properties: {
    displayName: 'Platform — Connectivity'
    details: {
      parent: {
        id: mgPlatform.id
      }
    }
  }
  dependsOn: [
    mgPlatform
  ]
}

// -----------------------------------------------------------------------------
// Platform — Identity
// Hosts identity infrastructure requiring dedicated subscription scope.
// Governance: Restrict service principal creation; enforce managed identity usage.
// -----------------------------------------------------------------------------
resource mgPlatformIdentity 'Microsoft.Management/managementGroups@2023-04-01' = {
  name: mgPlatformIdentity
  scope: tenant()
  properties: {
    displayName: 'Platform — Identity'
    details: {
      parent: {
        id: mgPlatform.id
      }
    }
  }
  dependsOn: [
    mgPlatform
  ]
}

// -----------------------------------------------------------------------------
// Platform — Management
// Hosts Log Analytics, Azure Monitor, Automation, backup policies.
// Governance: Require workspace association; enforce log retention minimums.
// -----------------------------------------------------------------------------
resource mgPlatformManagement 'Microsoft.Management/managementGroups@2023-04-01' = {
  name: mgPlatformManagement
  scope: tenant()
  properties: {
    displayName: 'Platform — Management'
    details: {
      parent: {
        id: mgPlatform.id
      }
    }
  }
  dependsOn: [
    mgPlatform
  ]
}

// -----------------------------------------------------------------------------
// Landing Zones Management Group
// Parent for application workload subscriptions (Corp and Online).
// Governance: Encryption and backup policies assigned here apply to all workloads.
// -----------------------------------------------------------------------------
resource mgLandingZones 'Microsoft.Management/managementGroups@2023-04-01' = {
  name: mgLandingZonesName
  scope: tenant()
  properties: {
    displayName: 'Landing Zones'
    details: {
      parent: {
        id: mgRoot.id
      }
    }
  }
  dependsOn: [
    mgRoot
  ]
}

// -----------------------------------------------------------------------------
// Landing Zones — Corp
// Internal workloads: ERP, WMS, manufacturing systems, internal APIs.
// Governance: Deny public IP; require private endpoints for PaaS services.
// Target: ~1,400 of 1,900 servers in migration scenario.
// -----------------------------------------------------------------------------
resource mgLandingZonesCorp 'Microsoft.Management/managementGroups@2023-04-01' = {
  name: mgLandingZonesCorp
  scope: tenant()
  properties: {
    displayName: 'Landing Zones — Corp'
    details: {
      parent: {
        id: mgLandingZones.id
      }
    }
  }
  dependsOn: [
    mgLandingZones
  ]
}

// -----------------------------------------------------------------------------
// Landing Zones — Online
// External-facing workloads: customer portals, partner APIs, e-commerce.
// Governance: Allow controlled public ingress; require WAF and DDoS protection.
// Target: ~500 of 1,900 servers in migration scenario.
// -----------------------------------------------------------------------------
resource mgLandingZonesOnline 'Microsoft.Management/managementGroups@2023-04-01' = {
  name: mgLandingZonesOnline
  scope: tenant()
  properties: {
    displayName: 'Landing Zones — Online'
    details: {
      parent: {
        id: mgLandingZones.id
      }
    }
  }
  dependsOn: [
    mgLandingZones
  ]
}

// -----------------------------------------------------------------------------
// Sandbox Management Group
// Experimentation subscriptions. Intentionally NOT under Platform or Landing Zones
// to reduce policy inheritance — only Root-level guardrails apply.
// Governance: Budget caps, SKU restrictions, deny production peering.
// -----------------------------------------------------------------------------
resource mgSandbox 'Microsoft.Management/managementGroups@2023-04-01' = {
  name: mgSandboxName
  scope: tenant()
  properties: {
    displayName: 'Sandbox'
    details: {
      parent: {
        id: mgRoot.id
      }
    }
  }
  dependsOn: [
    mgRoot
  ]
}

// -----------------------------------------------------------------------------
// Decommissioned Management Group
// Retired subscriptions from completed migrations or decommissioned systems.
// Governance: Deny-all resource creation (applied via policy-assignments.bicep).
// Prevents zombie subscriptions and uncontrolled cost accumulation.
// -----------------------------------------------------------------------------
resource mgDecommissioned 'Microsoft.Management/managementGroups@2023-04-01' = {
  name: mgDecommissionedName
  scope: tenant()
  properties: {
    displayName: 'Decommissioned'
    details: {
      parent: {
        id: mgRoot.id
      }
    }
  }
  dependsOn: [
    mgRoot
  ]
}

// -----------------------------------------------------------------------------
// Outputs — Reference in policy-assignments.bicep and main.bicep
// -----------------------------------------------------------------------------

@description('Resource ID of the organization root management group.')
output mgRootId string = mgRoot.id

@description('Resource ID of the Platform management group.')
output mgPlatformId string = mgPlatform.id

@description('Resource ID of the Platform Connectivity management group.')
output mgPlatformConnectivityId string = mgPlatformConnectivity.id

@description('Resource ID of the Platform Identity management group.')
output mgPlatformIdentityId string = mgPlatformIdentity.id

@description('Resource ID of the Platform Management management group.')
output mgPlatformManagementId string = mgPlatformManagement.id

@description('Resource ID of the Landing Zones management group.')
output mgLandingZonesId string = mgLandingZones.id

@description('Resource ID of the Corp landing zone management group.')
output mgLandingZonesCorpId string = mgLandingZonesCorp.id

@description('Resource ID of the Online landing zone management group.')
output mgLandingZonesOnlineId string = mgLandingZonesOnline.id

@description('Resource ID of the Sandbox management group.')
output mgSandboxId string = mgSandbox.id

@description('Resource ID of the Decommissioned management group.')
output mgDecommissionedId string = mgDecommissioned.id

@description('Map of all management group names to resource IDs.')
output managementGroupIds object = {
  root: mgRoot.id
  platform: mgPlatform.id
  platformConnectivity: mgPlatformConnectivity.id
  platformIdentity: mgPlatformIdentity.id
  platformManagement: mgPlatformManagement.id
  landingZones: mgLandingZones.id
  landingZonesCorp: mgLandingZonesCorp.id
  landingZonesOnline: mgLandingZonesOnline.id
  sandbox: mgSandbox.id
  decommissioned: mgDecommissioned.id
}
