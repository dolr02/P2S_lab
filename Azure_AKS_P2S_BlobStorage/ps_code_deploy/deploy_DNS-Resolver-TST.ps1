param(
    [switch]$Deploy
)

$ErrorActionPreference = 'Stop'
$template = Join-Path $PSScriptRoot '../bicep/dns-resolver-tst.bicep'

if (-not (Test-Path -LiteralPath $template -PathType Leaf)) {
    throw "Bicep šablona nebyla nalezena: $template"
}

$deploymentArgs = @(
    '--resource-group', 'rg-p2s-lab'
    '--name', 'p2s-aks-dns-resolver-tst'
    '--template-file', $template
)

az deployment group what-if @deploymentArgs
if ($LASTEXITCODE -ne 0) {
    throw "What-if selhal (kód $LASTEXITCODE)."
}

if ($Deploy) {
    az deployment group create @deploymentArgs --query properties.provisioningState -o tsv
    if ($LASTEXITCODE -ne 0) {
        throw "Nasazení DNS resolveru selhalo (kód $LASTEXITCODE)."
    }
}