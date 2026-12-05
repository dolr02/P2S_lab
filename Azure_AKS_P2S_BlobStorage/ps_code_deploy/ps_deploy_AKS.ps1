param(
    [switch]$Deploy
)

$ErrorActionPreference = 'Stop'
$templateFile = Join-Path $PSScriptRoot '../bicep/aks-private.bicep'

if (-not (Test-Path -LiteralPath $templateFile -PathType Leaf)) {
    throw "Bicep šablona nebyla nalezena: $templateFile"
}

$deploymentArgs = @(
    '--resource-group', 'rg-p2s-lab'
    '--name', 'p2s-aks-private'
    '--template-file', $templateFile
)

az deployment group what-if @deploymentArgs
if ($LASTEXITCODE -ne 0) {
    throw "Kontrola what-if selhala (kód $LASTEXITCODE)."
}

if ($Deploy) {
    az deployment group create @deploymentArgs --query properties.provisioningState -o tsv
    if ($LASTEXITCODE -ne 0) {
        throw "Nasazení AKS selhalo (kód $LASTEXITCODE)."
    }
}