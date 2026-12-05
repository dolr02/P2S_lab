param devVnetName string = 'vnet-dev-eus-01'
param tstVnetName string = 'vnet-tst-eus-01'

resource devVnet 'Microsoft.Network/virtualNetworks@2023-09-01' existing = {
  name: devVnetName
}

resource tstVnet 'Microsoft.Network/virtualNetworks@2023-09-01' existing = {
  name: tstVnetName
}

resource devToTst 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-09-01' = {
  parent: devVnet
  name: 'dev-to-tst'
  properties: {
    remoteVirtualNetwork: {
      id: tstVnet.id
    }
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: true
    allowGatewayTransit: true
  }
}

resource tstToDev 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-09-01' = {
  parent: tstVnet
  name: 'tst-to-dev'
  properties: {
    remoteVirtualNetwork: {
      id: devVnet.id
    }
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: true
    useRemoteGateways: true
  }
  dependsOn: [
    devToTst
  ]
}
