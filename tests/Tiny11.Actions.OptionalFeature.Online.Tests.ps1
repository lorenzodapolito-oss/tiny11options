Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

BeforeAll {
    $script:srcDir = Join-Path $PSScriptRoot '..' 'src'
    Import-Module (Join-Path $script:srcDir 'Tiny11.Actions.OptionalFeature.psm1') -Force -DisableNameChecking
}

Describe 'Get-Tiny11OptionalFeatureOnlineCommand' {
    It 'emits Disable-OptionalFeatureOnline with featureName' {
        $action = [pscustomobject]@{ type='optional-feature'; op='disable'; featureName='Microsoft-Hyper-V-All' }
        $cmds = @(Get-Tiny11OptionalFeatureOnlineCommand -Action $action)
        $cmds.Count              | Should -Be 1
        $cmds[0].Kind            | Should -Be 'Disable-OptionalFeatureOnline'
        $cmds[0].Args.FeatureName | Should -Be 'Microsoft-Hyper-V-All'
    }

    It 'description references the feature name' {
        $action = [pscustomobject]@{ type='optional-feature'; op='disable'; featureName='TelnetClient' }
        $cmds = @(Get-Tiny11OptionalFeatureOnlineCommand -Action $action)
        $cmds[0].Description | Should -Match 'TelnetClient'
    }

    It 'defaults to disable when op is absent' {
        $action = [pscustomobject]@{ type='optional-feature'; featureName='TFTP' }
        { Get-Tiny11OptionalFeatureOnlineCommand -Action $action } | Should -Not -Throw
    }

    It 'throws on empty featureName' {
        $emptyAction = [pscustomobject]@{ type='optional-feature'; op='disable'; featureName='' }
        { Get-Tiny11OptionalFeatureOnlineCommand -Action $emptyAction } | Should -Throw -ExpectedMessage "*non-empty 'featureName'*"
    }

    It 'throws on whitespace-only featureName' {
        $wsAction = [pscustomobject]@{ type='optional-feature'; op='disable'; featureName='   ' }
        { Get-Tiny11OptionalFeatureOnlineCommand -Action $wsAction } | Should -Throw -ExpectedMessage "*non-empty 'featureName'*"
    }

    It 'throws on an invalid op' {
        $badOp = [pscustomobject]@{ type='optional-feature'; op='enable'; featureName='TelnetClient' }
        { Get-Tiny11OptionalFeatureOnlineCommand -Action $badOp } | Should -Throw -ExpectedMessage "*Invalid optional-feature op*"
    }
}
