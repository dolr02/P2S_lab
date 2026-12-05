param(
    [switch]$Deploy
)

$ErrorActionPreference = 'Stop'
$template = Join-Path $PSScriptRoot '../bicep/peering-dev-tst.bicep'

if (-not (Test-Path -LiteralPath $template -PathType Leaf)) {
    throw "Bicep šablona nebyla nalezena: $template"
}

$deploymentArgs = @(
    '--resource-group', 'rg-p2s-lab'
    '--name', 'p2s-aks-peering-dev-tst'
    '--template-file', $template
)

az deployment group what-if @deploymentArgs
if ($LASTEXITCODE -ne 0) {
    throw "What-if selhal (kód $LASTEXITCODE). Nasazení bylo zastaveno."
}

if ($Deploy) {
    az deployment group create @deploymentArgs --query properties.provisioningState -o tsv
    if ($LASTEXITCODE -ne 0) {
        throw "Nasazení peeringu selhalo (kód $LASTEXITCODE)."
    }
}