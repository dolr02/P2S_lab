param(
    [string]$RootCertPath = (Join-Path $HOME 'p2s-root.cer'),
    [switch]$Deploy
)

$ErrorActionPreference = 'Stop'
$rg = 'rg-p2s-lab'
$name = 'vpngw-dev-eus-01'
$pool = '172.16.201.0/24'
$rootName = 'P2SRootCert'

if ((Get-AzContext).Subscription.Id -ne 'a48d08c6-0e09-428b-a68f-ae160e9abf86') {
    throw 'Select the lab subscription in Azure PowerShell first.'
}
$path = (Resolve-Path -LiteralPath $RootCertPath).Path
if ([System.Security.Cryptography.X509Certificates.X509Certificate2]::GetCertContentType($path) -ne 'Cert') {
    throw 'Supply the exported public X.509 root certificate (.cer).'
}
$cert = [System.Security.Cryptography.X509Certificates.X509Certificate2]::new($path)
$now = Get-Date
if ($cert.Subject -ne "CN=$rootName" -or $cert.Issuer -ne $cert.Subject -or
    $now -lt $cert.NotBefore -or $now -gt $cert.NotAfter) {
    throw 'Expected a currently valid, self-issued CN=P2SRootCert certificate.'
}
$data = [Convert]::ToBase64String($cert.RawData)

function Test-LabP2S($config) {
    (($config.VpnClientAddressPool.AddressPrefixes -join ',') -eq $pool) -and
    (($config.VpnClientProtocols -join ',') -eq 'IkeV2') -and
    (($config.VpnAuthenticationTypes -join ',') -eq 'Certificate') -and
    ($config.VpnClientRootCertificates.Count -eq 1) -and
    ($config.VpnClientRootCertificates[0].Name -eq $rootName) -and
    (($config.VpnClientRootCertificates[0].PublicCertData -replace '\s','') -ceq $data)
}

$gateway = Get-AzVirtualNetworkGateway -ResourceGroupName $rg -Name $name
if ($gateway.ProvisioningState -ne 'Succeeded' -or $gateway.Sku.Name -ne 'VpnGw1AZ' -or
    $gateway.VpnType -ne 'RouteBased') {
    throw 'Expected a ready RouteBased VpnGw1AZ gateway.'
}
Write-Host "$name | $pool | IKEv2 | $rootName | thumbprint $($cert.Thumbprint)"
if (Test-LabP2S $gateway.VpnClientConfiguration) {
    Write-Host 'The requested P2S configuration is already active.'
    return
}
if ($null -ne $gateway.VpnClientConfiguration) {
    throw 'Found a different P2S configuration. Review it before replacing it.'
}

$root = New-AzVpnClientRootCertificate -Name $rootName -PublicCertData $data
$settings = @{
    VirtualNetworkGateway     = $gateway
    VpnClientAddressPool      = @($pool)
    VpnClientProtocol         = @('IkeV2')
    VpnAuthenticationType     = @('Certificate')
    VpnClientRootCertificates = @($root)
}

Set-AzVirtualNetworkGateway @settings -WhatIf
if ($Deploy) {
    Set-AzVirtualNetworkGateway @settings -Confirm:$false | Out-Null
    $result = Get-AzVirtualNetworkGateway -ResourceGroupName $rg -Name $name
    if ($result.ProvisioningState -ne 'Succeeded' -or !(Test-LabP2S $result.VpnClientConfiguration)) {
        throw 'Azure did not confirm the requested P2S configuration.'
    }
    Write-Output 'Succeeded'
}