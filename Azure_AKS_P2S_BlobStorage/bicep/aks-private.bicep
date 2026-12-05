param location string = resourceGroup().location
param clusterName string = 'aks-tst-eus-01'
param kubernetesVersion string = '1.37.1'
param nodeSize string = 'Standard_D4s_v4'

resource tstVnet 'Microsoft.Network/virtualNetworks@2023-09-01' existing = {
  name: 'vnet-tst-eus-01'
}

resource nodeSubnet 'Microsoft.Network/virtualNetworks/subnets@2023-09-01' existing = {
  parent: tstVnet
  name: 'snet-tst-eus-01'
}

resource aksIdentity 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' = {
  name: 'id-${clusterName}'
  location: location
}

// AKS uses this identity to manage networking in the existing TST VNet.
var networkContributorId = subscriptionResourceId(
  'Microsoft.Authorization/roleDefinitions',
  '4d97b98b-1d4f-4787-a291-c67834d212e7'
)

resource aksNetworkAccess 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  scope: tstVnet
  name: guid(tstVnet.id, aksIdentity.id, networkContributorId)
  properties: {
    principalId: aksIdentity.properties.principalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: networkContributorId
  }
}

resource aks 'Microsoft.ContainerService/managedClusters@2025-03-01' = {
  name: clusterName
  location: location
  identity: {
    type: 'UserAssigned'
    userAssignedIdentities: {
      '${aksIdentity.id}': {}
    }
  }
  sku: {
    name: 'Base'
    tier: 'Free'
  }
  properties: {
    dnsPrefix: clusterName
    kubernetesVersion: kubernetesVersion
    enableRBAC: true

    apiServerAccessProfile: {
      enablePrivateCluster: true
      privateDNSZone: 'system'
      enablePrivateClusterPublicFQDN: false
    }

    agentPoolProfiles: [
      {
        name: 'system'
        mode: 'System'
        type: 'VirtualMachineScaleSets'
        osType: 'Linux'
        osSKU: 'Ubuntu'
        count: 2
        vmSize: nodeSize
        vnetSubnetID: nodeSubnet.id
      }
    ]

    networkProfile: {
      networkPlugin: 'azure'
      networkPluginMode: 'overlay'
      podCidr: '10.244.0.0/16'
      serviceCidr: '10.200.0.0/16'
      dnsServiceIP: '10.200.0.10'
      loadBalancerSku: 'standard'
      outboundType: 'loadBalancer'
    }

    oidcIssuerProfile: {
      enabled: true
    }
    securityProfile: {
      workloadIdentity: {
        enabled: true
      }
    }
  }
  dependsOn: [
    aksNetworkAccess
  ]
}
