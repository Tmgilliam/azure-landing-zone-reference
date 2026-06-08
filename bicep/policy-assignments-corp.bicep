// =============================================================================
// policy-assignments-corp.bicep
// Azure Landing Zone — Corp Landing Zone Policy Assignments
// =============================================================================
// Author: Dr. Tatianna Gilliam
// Scope: Management Group (MG-LandingZones-Corp)
//
// Corp-specific governance guardrails for internal ERP and manufacturing workloads.
// Deploy after management-groups.bicep and root policy-assignments.bicep.
// =============================================================================

targetScope = 'managementGroup'

@description('Corp landing zone management group name (e.g., mg-landingzones-corp).')
param corpManagementGroupId string

// -----------------------------------------------------------------------------
// Built-in Policy — Network interfaces should not have public IPs
// Corp ERP and WMS workloads must not expose public endpoints.
// -----------------------------------------------------------------------------
resource denyPublicIp 'Microsoft.Authorization/policyAssignments@2023-04-01' = {
  name: 'assign-corp-deny-public-ip'
  scope: managementGroup(corpManagementGroupId)
  properties: {
    displayName: 'Corp — Deny public IP on network interfaces'
    description: 'Prevents public IP assignment on NICs in Corp landing zones. Aligns with internal-only ERP posture.'
    policyDefinitionId: tenantResourceId('Microsoft.Authorization/policyDefinitions', '83a86a26-fd1f-447c-b59d-51d311889249')
    enforcementMode: 'Default'
  }
}

// -----------------------------------------------------------------------------
// Built-in Policy — Storage accounts should restrict network access
// Forces private network access for storage in Corp landing zones.
// -----------------------------------------------------------------------------
resource storageNetworkRestriction 'Microsoft.Authorization/policyAssignments@2023-04-01' = {
  name: 'assign-corp-storage-network'
  scope: managementGroup(corpManagementGroupId)
  properties: {
    displayName: 'Corp — Storage accounts restricted to private networks'
    description: 'Requires default network deny on storage accounts. Exceptions via private endpoint policy.'
    policyDefinitionId: tenantResourceId('Microsoft.Authorization/policyDefinitions', '34c877ad-507e-4c82-993e-345239a8adef')
    enforcementMode: 'Default'
  }
}

// -----------------------------------------------------------------------------
// Built-in Policy — SQL databases should have vulnerability assessment
// Healthcare manufacturing data requires continuous SQL vulnerability scanning.
// -----------------------------------------------------------------------------
resource sqlVulnerabilityAssessment 'Microsoft.Authorization/policyAssignments@2023-04-01' = {
  name: 'assign-corp-sql-va'
  scope: managementGroup(corpManagementGroupId)
  properties: {
    displayName: 'Corp — SQL vulnerability assessment enabled'
    description: 'Enforces vulnerability assessment configuration on SQL databases.'
    policyDefinitionId: tenantResourceId('Microsoft.Authorization/policyDefinitions', '1b8a035c-a57b-4098-ad72-9d5f7c4e0c5a')
    enforcementMode: 'Default'
  }
}

// -----------------------------------------------------------------------------
// Outputs
// -----------------------------------------------------------------------------
output denyPublicIpAssignmentId string = denyPublicIp.id
output storageNetworkAssignmentId string = storageNetworkRestriction.id
output sqlVaAssignmentId string = sqlVulnerabilityAssessment.id
