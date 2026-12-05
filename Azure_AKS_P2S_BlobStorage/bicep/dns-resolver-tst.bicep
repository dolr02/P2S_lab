param location string = resourceGroup().location

resource tstVnet 'Microsoft.Network/virtualNetworks@2024-01-01' existing = {
  name: 'vnet-tst-eus-01'
}

resource dnsSubnet 'Microsoft.Network/virtualNetworks/subnets@2024-01-01' = {
  parent: tstVnet
  name: 'snet-dns-resolver'
  properties: {
    addressPrefix: '10.1.2.0/28'
    delegations: [
      {
        name: 'dns-resolver-delegation'
        properties: {
          serviceName: 'Microsoft.Network/dnsResolvers'
        }
      }
    ]
  }
}

resource resolver 'Microsoft.Network/dnsResolvers@2022-07-01' = {
  name: 'dnspr-tst-eus-01'
  location: location
  properties: {
    virtualNetwork: {
      id: tstVnet.id
    }
  }
}

resource inbound 'Microsoft.Network/dnsResolvers/inboundEndpoints@2022-07-01' = {
  parent: resolver
  name: 'inbound-tst'
  location: location
  properties: {
    ipConfigurations: [
      {
        privateIpAllocationMethod: 'Static'
        privateIpAddress: '10.1.2.4'
        subnet: {
          id: dnsSubnet.id
        }
      }
    ]
  }
}
