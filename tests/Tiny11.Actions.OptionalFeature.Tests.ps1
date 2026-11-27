Import-Module "$PSScriptRoot/Tiny11.TestHelpers.psm1" -Force
Import-Tiny11Module -Name 'Tiny11.Actions.OptionalFeature'

Describe "Invoke-OptionalFeatureAction" {
    BeforeEach {
        Mock -CommandName 'Invoke-DismDisableFeature' -ModuleName 'Tiny11.Actions.OptionalFeature' -MockWith { }
    }
    It "disables the named feature" {
        Invoke-OptionalFeatureAction -Action @{ type='optional-feature'; op='disable'; featureName='TelnetClient' } -ScratchDir 'C:\s'
        Should -Invoke -CommandName 'Invoke-DismDisableFeature' -ModuleName 'Tiny11.Actions.OptionalFeature' -Times 1 -ParameterFilter {
            $FeatureName -eq 'TelnetClient' -and $ScratchDir -eq 'C:\s'
        }
    }
    It "defaults to 'disable' when op is absent" {
        Invoke-OptionalFeatureAction -Action @{ type='optional-feature'; featureName='TFTP' } -ScratchDir 'C:\s'
        Should -Invoke -CommandName 'Invoke-DismDisableFeature' -ModuleName 'Tiny11.Actions.OptionalFeature' -Times 1
    }
    It "throws on empty featureName (no dism call)" {
        { Invoke-OptionalFeatureAction -Action @{ type='optional-feature'; op='disable'; featureName='' } -ScratchDir 'C:\s' } | Should -Throw -ExpectedMessage "*non-empty 'featureName'*"
        Should -Invoke -CommandName 'Invoke-DismDisableFeature' -ModuleName 'Tiny11.Actions.OptionalFeature' -Times 0
    }
    It "throws on whitespace-only featureName (no dism call)" {
        { Invoke-OptionalFeatureAction -Action @{ type='optional-feature'; op='disable'; featureName='   ' } -ScratchDir 'C:\s' } | Should -Throw -ExpectedMessage "*non-empty 'featureName'*"
        Should -Invoke -CommandName 'Invoke-DismDisableFeature' -ModuleName 'Tiny11.Actions.OptionalFeature' -Times 0
    }
    It "throws on an invalid op (no dism call)" {
        { Invoke-OptionalFeatureAction -Action @{ type='optional-feature'; op='enable'; featureName='TelnetClient' } -ScratchDir 'C:\s' } | Should -Throw -ExpectedMessage "*Invalid optional-feature op*"
        Should -Invoke -CommandName 'Invoke-DismDisableFeature' -ModuleName 'Tiny11.Actions.OptionalFeature' -Times 0
    }
}
