param([switch]$Deploy)

$ErrorActionPreference = 'Stop'
$template = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../../VPN_GTW/bicep/GTW.bicep')).Path
$deploymentArgs = @(
    '--resource-group', 'rg-p2s-lab',
    '--name', 'p2s-aks-vpn-gateway',
    '--template-file', $template
)

az deployment group what-if @deploymentArgs
if ($LASTEXITCODE -ne 0) {
    throw "Azure what-if selhal (kód $LASTEXITCODE)."
}

if ($Deploy) {
    az deployment group create @deploymentArgs --query properties.provisioningState -o tsv
    if ($LASTEXITCODE -ne 0) {
        throw "Nasazení VPN brány selhalo (kód $LASTEXITCODE)."
    }
}
