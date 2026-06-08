// =============================================================================
// policy-assignments.bicep
// Azure Landing Zone — Policy Assignments
// =============================================================================
// Author: Dr. Tatianna Gilliam
// Scope: Tenant or Management Group (deploy after management-groups.bicep)
//
// Assigns governance initiatives to management group scopes. Deploy in audit
// mode during pilot; switch to deny after validation.
// =============================================================================

targetScope = 'managementGroup'

@description('Target management group ID for assignment (e.g., mg-root).')
param targetManagementGroupId string

@description('Policy effect for tagging initiative: Audit or Deny.')
@allowed([
  'Audit'
  'Deny'
])
param taggingEffect string = 'Audit'

// -----------------------------------------------------------------------------
// Built-in Initiative — Microsoft Cloud Security Benchmark
// Assigned at organization root. Start with default audit effects.
// -----------------------------------------------------------------------------
resource mcsbAssignment 'Microsoft.Authorization/policyAssignments@2023-04-01' = {
  name: 'assign-mcsb-root'
  scope: managementGroup(targetManagementGroupId)
  properties: {
    displayName: 'Microsoft Cloud Security Benchmark'
    description: 'Applies Microsoft cloud security benchmark initiative to all descendant subscriptions.'
    policyDefinitionId: tenantResourceId('Microsoft.Authorization/policySetDefinitions', '1f3afdf9-d0c9-4c3d-847f-89da613e70a8')
    enforcementMode: 'Default'
  }
}

// -----------------------------------------------------------------------------
// Built-in Policy — Require a tag on resources
// Enforces cost allocation and showback tagging discipline.
// -----------------------------------------------------------------------------
resource requireTagAssignment 'Microsoft.Authorization/policyAssignments@2023-04-01' = {
  name: 'assign-require-tag-costcenter'
  scope: managementGroup(targetManagementGroupId)
  properties: {
    displayName: 'Require costCenter tag on resources'
    description: 'Enforces costCenter tag for showback and chargeback reporting.'
    policyDefinitionId: tenantResourceId('Microsoft.Authorization/policyDefinitions', '871b6b14-10aa-478d-b590-9457ab7a7f18')
    enforcementMode: 'Default'
    parameters: {
      tagName: {
        value: 'costCenter'
      }
    }
  }
}

// -----------------------------------------------------------------------------
// Built-in Policy — Allowed locations
// Restricts resource deployment to approved Azure regions.
// -----------------------------------------------------------------------------
resource allowedLocationsAssignment 'Microsoft.Authorization/policyAssignments@2023-04-01' = {
  name: 'assign-allowed-locations'
  scope: managementGroup(targetManagementGroupId)
  properties: {
    displayName: 'Allowed locations — East US 2, Central US'
    description: 'Restricts resource deployment to approved regions for data residency compliance.'
    policyDefinitionId: tenantResourceId('Microsoft.Authorization/policyDefinitions', 'e56962a6-4747-49cd-b67b-bf8b01975c4c')
    enforcementMode: 'Default'
    parameters: {
      listOfAllowedLocations: {
        value: [
          'eastus2'
          'centralus'
        ]
      }
    }
  }
}

// -----------------------------------------------------------------------------
// Outputs
// -----------------------------------------------------------------------------
output mcsbAssignmentId string = mcsbAssignment.id
output requireTagAssignmentId string = requireTagAssignment.id
output allowedLocationsAssignmentId string = allowedLocationsAssignment.id
