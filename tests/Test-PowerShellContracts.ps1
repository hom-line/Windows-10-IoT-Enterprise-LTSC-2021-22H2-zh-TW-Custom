#Requires -Version 5.1
# Non-deployment test harness. Parse production files, execute only selected pure
# functions from their ASTs, never invoke a deployment script or query/alter Appx.
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2.0
$root = Split-Path -Parent $PSScriptRoot
$script:passed = 0
function Assert-True([bool]$Condition, [string]$Name) {
    if (-not $Condition) { throw "FAIL: $Name" }
    $script:passed++
    Write-Host "PASS: $Name"
}
function Assert-Rejected([scriptblock]$Action, [string]$Name) {
    $rejected = $false
    try { & $Action } catch { $rejected = $true }
    Assert-True $rejected $Name
}
$asts = @{}
foreach ($file in Get-ChildItem -LiteralPath (Join-Path $root 'scripts') -Filter '*.ps1' -File) {
    $tokens = $null
    $errors = $null
    $ast = [System.Management.Automation.Language.Parser]::ParseFile($file.FullName, [ref]$tokens, [ref]$errors)
    if ($errors.Count) { $errors | Format-List; throw "Parser failed: $($file.Name)" }
    $asts[$file.Name] = $ast
    Assert-True $true "Parser: $($file.Name)"
}
Assert-True ($asts.Count -eq 3) 'all three production scripts parsed'
function Get-Commands($Ast) {
    @($Ast.FindAll({param($n) $n -is [System.Management.Automation.Language.CommandAst]}, $true) | ForEach-Object { $_.GetCommandName() })
}
foreach ($file in @('Verify-InboxApps.ps1','Verify-Windows-Edition.ps1')) {
    $names = @(Get-Commands $asts[$file])
    Assert-True (@($names | Where-Object { $_ -match '^(Add|Remove|Set|Enable|Disable|Install|Uninstall|Start|Stop|Invoke)-' -and $_ -ne 'Set-StrictMode' }).Count -eq 0) "$file has no package/system mutation commands"
}
$provision = $asts['Provision-InboxApps.ps1']
$adds = @($provision.FindAll({param($n) $n -is [System.Management.Automation.Language.CommandAst] -and $n.GetCommandName() -eq 'Add-AppxProvisionedPackage'}, $true))
Assert-True ($adds.Count -eq 2) 'two expected package-add call sites'
foreach ($add in $adds) {
    $parent = $add.Parent
    $guarded = $false
    while ($null -ne $parent) {
        if ($parent -is [System.Management.Automation.Language.IfStatementAst] -and $parent.ElseClause -and $parent.Clauses[0].Item1.Extent.Text -eq '$PreflightOnly') {
            $guarded = $add.Extent.StartOffset -ge $parent.ElseClause.Extent.StartOffset -and $add.Extent.EndOffset -le $parent.ElseClause.Extent.EndOffset
            if ($guarded) { break }
        }
        $parent = $parent.Parent
    }
    Assert-True $guarded 'package add is exclusively inside non-preflight branch'
}
function Get-PureDefinition($Ast, [string]$Name) {
    $defs = @($Ast.FindAll({param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -eq $Name}, $true))
    if ($defs.Count -ne 1) { throw "Missing or duplicate function: $Name" }
    return [scriptblock]::Create($defs[0].Extent.Text)
}
. (Get-PureDefinition $provision 'Assert-ProvisionRequest')
Assert-ProvisionRequest -Apply $false -Acknowledge $false -PreflightOnly $false -AllowUnsupportedBuild $false
Assert-True $true 'default request allowed (preflight only)'
Assert-ProvisionRequest -Apply $true -Acknowledge $true -PreflightOnly $false -AllowUnsupportedBuild $false
Assert-True $true 'explicit authorized request passes pure gate (no deployment)'
Assert-Rejected { Assert-ProvisionRequest -Apply $true -Acknowledge $false -PreflightOnly $false -AllowUnsupportedBuild $false } 'reject unacknowledged apply'
Assert-Rejected { Assert-ProvisionRequest -Apply $true -Acknowledge $true -PreflightOnly $true -AllowUnsupportedBuild $false } 'reject simultaneous apply and preflight'
Assert-Rejected { Assert-ProvisionRequest -Apply $true -Acknowledge $true -PreflightOnly $false -AllowUnsupportedBuild $true } 'reject unsupported-build apply'
. (Get-PureDefinition $asts['Verify-InboxApps.ps1'] 'Convert-AppxArchitecture')
foreach ($pair in @(@('9','x64'),@('0','x86'),@('12','arm64'),@('11','neutral'),@('AMD64','x64'))) {
    Assert-True ((Convert-AppxArchitecture $pair[0]) -eq $pair[1]) "architecture conversion $($pair[0])"
}
. (Get-PureDefinition $asts['Verify-Windows-Edition.ps1'] 'Test-ReferenceEdition')
. (Get-PureDefinition $asts['Verify-Windows-Edition.ps1'] 'Get-ActivationSummary')
function Test-Case($edition,$version,$build,$ubr,$arch,$expected,$revision,$shouldPass) {
    $checks = @(Test-ReferenceEdition -Edition $edition -Version $version -Build $build -Revision $ubr -Architecture $arch -ExpectedEdition $expected -ExpectedUBR $revision)
    $pass = @($checks | Where-Object { -not $_.Pass }).Count -eq 0
    Assert-True ($checks.Count -eq 5 -and $pass -eq $shouldPass) "edition fixture: $edition/$version/$build/$ubr/$arch expected $shouldPass"
}
Test-Case 'IoTEnterpriseS' '22H2' '19045' '7725' 'X64' 'IoTEnterpriseS' 7725 $true
Test-Case 'EnterpriseS' '22H2' '19045' '7725' 'X64' 'EnterpriseS' 7725 $true
Test-Case 'EnterpriseS' '22H2' '19045' '7725' 'X64' 'IoTEnterpriseS' -1 $false
Test-Case 'IoTEnterpriseS' '21H2' '19044' '7725' 'X64' 'IoTEnterpriseS' -1 $false
Test-Case 'IoTEnterpriseS' '22H2' '19045' '7725' 'Arm64' 'IoTEnterpriseS' -1 $false
Test-Case 'IoTEnterpriseS' '22H2' '19045' '7726' 'X64' 'IoTEnterpriseS' 7725 $false
Test-Case 'IoTEnterpriseS' '22H2' '19045' 'bad' 'X64' 'IoTEnterpriseS' -1 $false
Test-Case 'IoTEnterpriseS' '22H2' '19045' '7726' 'X64' 'IoTEnterpriseS' -1 $true
Assert-True ((Get-ActivationSummary -Statuses @(1)) -eq 'LICENSED') 'licensed fixture'
Assert-True ((Get-ActivationSummary -Statuses @(0)) -eq 'NOT_LICENSED (status 0)') 'unlicensed fixture'
Assert-True ((Get-ActivationSummary -Statuses @(0,1)) -eq 'AMBIGUOUS') 'ambiguous activation fixture'
Assert-True ((Get-ActivationSummary -Statuses @()) -eq 'UNKNOWN') 'missing activation fixture'
Write-Host "NON_DEPLOYMENT_TESTS_PASS=$script:passed"
