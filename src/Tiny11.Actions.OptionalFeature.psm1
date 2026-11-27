Set-StrictMode -Version Latest

# Absolute path to the OS (inbox) dism.exe -- resolved here, not via PATH, per the
# Local-Dependencies-Only rule (dism.exe is an OS-intrinsic servicing tool that can't be
# vendored; pinning the System32 path also blocks a PATH-hijacked dism.exe). Mirrors
# $script:Tiny11DismExe in Tiny11.Actions.ProvisionedAppx.psm1.
$script:Tiny11OptFeatDismExe = Join-Path $env:SystemRoot 'System32\dism.exe'

function Invoke-DismDisableFeature {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$ScratchDir, [Parameter(Mandatory)][string]$FeatureName)
    & $script:Tiny11OptFeatDismExe '/English' "/image:$ScratchDir" '/Disable-Feature' "/FeatureName:$FeatureName" '/NoRestart' | Out-Null
    # DISM returns 3010 ("restart required to complete the operation") on a
    # successful offline disable too -- expected, since nothing actually reboots
    # against an unmounted/offline image. Only a non-{0,3010} exit code is real.
    if ($LASTEXITCODE -ne 0 -and $LASTEXITCODE -ne 3010) {
        throw "dism /Disable-Feature failed for $FeatureName (exit $LASTEXITCODE)"
    }
}

function Invoke-OptionalFeatureAction {
    [CmdletBinding()]
    param([Parameter(Mandatory)] $Action, [Parameter(Mandatory)][string]$ScratchDir)

    # Same empty/blank guard as the catalog-load-time check in Tiny11.Catalog.psm1 --
    # defense in depth for any action object constructed outside Get-Tiny11Catalog
    # (tests, future callers).
    if ([string]::IsNullOrWhiteSpace($Action.featureName)) {
        throw "optional-feature action requires a non-empty 'featureName'"
    }
    $op = if ($Action.PSObject.Properties.Name -contains 'op') { $Action.op } else { 'disable' }
    if ($op -ne 'disable') { throw "Invalid optional-feature op: $op (only 'disable' is supported)" }

    Invoke-DismDisableFeature -ScratchDir $ScratchDir -FeatureName $Action.featureName
}

function Get-Tiny11OptionalFeatureOnlineCommand {
    [CmdletBinding()]
    param([Parameter(Mandatory)] $Action)

    if ([string]::IsNullOrWhiteSpace($Action.featureName)) {
        throw "optional-feature action requires a non-empty 'featureName'"
    }
    $op = if ($Action.PSObject.Properties.Name -contains 'op') { $Action.op } else { 'disable' }
    if ($op -ne 'disable') { throw "Invalid optional-feature op: $op (only 'disable' is supported)" }

    ,([pscustomobject]@{
        Kind        = 'Disable-OptionalFeatureOnline'
        Args        = [ordered]@{ FeatureName = $Action.featureName }
        Description = "Disable Windows optional feature '$($Action.featureName)'"
    })
}

Export-ModuleMember -Function Invoke-OptionalFeatureAction, Invoke-DismDisableFeature, Get-Tiny11OptionalFeatureOnlineCommand
