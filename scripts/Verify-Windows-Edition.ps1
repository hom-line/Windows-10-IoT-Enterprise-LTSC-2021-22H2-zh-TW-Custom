#Requires -Version 5.1
<#
.SYNOPSIS
    Read-only Windows 10 edition, version, build and architecture verification.
.DESCRIPTION
    Checks the custom 22H2 configuration (19045), not an official LTSC 22H2 release.
    Defaults to IoTEnterpriseS (v0.2.0/v0.3.0); use EnterpriseS for legacy v0.1.0.
    UBR and activation are reported separately: edition does not prove activation.
    No system settings, activation, files or packages are changed.
.PARAMETER ExpectedEdition
    IoTEnterpriseS or EnterpriseS.
.PARAMETER ExpectedUBR
    Optional exact update revision. Omit to accept any valid 19045 revision.
.PARAMETER RequireActivated
    Fail unless the queried Windows license status is unambiguously Licensed.
#>
[CmdletBinding()]
param(
    [ValidateSet('IoTEnterpriseS','EnterpriseS')]
    [string]$ExpectedEdition = 'IoTEnterpriseS',
    [ValidateRange(-1,2147483647)]
    [int]$ExpectedUBR = -1,
    [switch]$RequireActivated
)
Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'

function Test-ReferenceEdition {
    param(
        [string]$Edition,
        [string]$Version,
        [string]$Build,
        [string]$Revision,
        [string]$Architecture,
        [string]$ExpectedEdition,
        [int]$ExpectedUBR = -1
    )
    $ubr = 0
    $validRevision = [int]::TryParse($Revision, [ref]$ubr) -and $ubr -ge 0
    $checks = @(
        [pscustomobject]@{ Check='EditionID'; Expected=$ExpectedEdition; Actual=$Edition; Pass=($Edition -eq $ExpectedEdition) }
        [pscustomobject]@{ Check='DisplayVersion'; Expected='22H2'; Actual=$Version; Pass=($Version -eq '22H2') }
        [pscustomobject]@{ Check='Build'; Expected='19045'; Actual=$Build; Pass=($Build -eq '19045') }
        [pscustomobject]@{ Check='UBR'; Expected=$(if($ExpectedUBR -ge 0){[string]$ExpectedUBR}else{'nonnegative integer'}); Actual=$Revision; Pass=($validRevision -and ($ExpectedUBR -lt 0 -or $ubr -eq $ExpectedUBR)) }
        [pscustomobject]@{ Check='Architecture'; Expected='x64'; Actual=$Architecture; Pass=($Architecture -in @('X64','AMD64')) }
    )
    return $checks
}

function Get-ActivationSummary {
    param([int[]]$Statuses)
    if ($null -eq $Statuses -or $Statuses.Count -eq 0) { return 'UNKNOWN' }
    $unique = @($Statuses | Sort-Object -Unique)
    if ($unique.Count -ne 1) { return 'AMBIGUOUS' }
    if ($unique[0] -eq 1) { return 'LICENSED' }
    return "NOT_LICENSED (status $($unique[0]))"
}

try {
    $cv = Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
    $arch = [System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture.ToString()
    $checks = @(Test-ReferenceEdition -Edition ([string]$cv.EditionID) -Version ([string]$cv.DisplayVersion) -Build ([string]$cv.CurrentBuild) -Revision ([string]$cv.UBR) -Architecture $arch -ExpectedEdition $ExpectedEdition -ExpectedUBR $ExpectedUBR)
    $checks | Format-Table -AutoSize

    $activation = 'UNKNOWN'
    try {
        # Windows licensing application only, not Office or other applications.
        $statuses = @(Get-CimInstance -ClassName SoftwareLicensingProduct -Filter "ApplicationID='55c92734-d682-4d71-983e-d6ec3f16059f' AND PartialProductKey IS NOT NULL" -ErrorAction Stop |
            ForEach-Object { [int]$_.LicenseStatus })
        $activation = Get-ActivationSummary -Statuses $statuses
    }
    catch {
        Write-Warning 'Windows activation query unavailable.'
    }

    Write-Host "Activation: $activation (reported separately from EditionID)"
    $failed = @($checks | Where-Object { -not $_.Pass }).Count -gt 0
    if ($RequireActivated -and $activation -ne 'LICENSED') { $failed = $true }
    if ($failed) { Write-Host 'FAIL: reference configuration check.'; exit 1 }
    Write-Host 'PASS: reference edition/configuration checks. This is not proof of licensing rights or ISO acceptance.'
    exit 0
}
catch {
    Write-Error -ErrorAction Continue $_.Exception.Message
    exit 2
}
