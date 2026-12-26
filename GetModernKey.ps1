# Requires -Version 5.1
# #######################################################################################
# Windows Product Key and License Information Utility
# Version 2.0
# #######################################################################################
# MIT License
#
# Copyright (c) 2018 Bernard Avenatti
# https://www.linkedin.com/in/avenatti/
#
# Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the "Software"), to deal
# in the Software without restriction, including without limitation the rights
# to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
# copies of the Software, and to permit persons to whom the Software is
# furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in all
# copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
# AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
# OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
# SOFTWARE.
# #######################################################################################
#
# CHANGELOG
# 2026.12.26 - Version 2.0
#              Introduced native PowerShell implementation.
#              Added firmware-embedded OEM product key retrieval.
#              Added Windows activation and licensing information.
#              Added product key masking.
#              Added structured JSON output.
#              Added exception handling.
# 2018       - Original VBScript implementation.
#
# #######################################################################################
#
# COMPATIBILITY
#
# Target Client Operating Systems:
#   - Windows 10
#   - Windows 11
#
# Target Server Operating Systems:
#   - Windows Server 2016
#   - Windows Server 2019
#   - Windows Server 2022
#   - Windows Server 2025
#
# PowerShell Requirements:
#   - Windows PowerShell 5.1 or later
#   - PowerShell 7.x on Windows
#
# Known Limitations:
#   - Digital licenses may not have a recoverable product key.
#   - Firmware-embedded OEM keys may not be present.
#   - Windows licensing interfaces may return only a partial product key.
#   - Firmware keys may differ from the currently installed license.
#   - Some licensing information may require elevated privileges.
#   - Compatibility has not been independently validated on all target systems.
#
# #######################################################################################

[CmdletBinding()]
param(
    [switch]$ShowKey,
    [switch]$OEMOnly,
    [switch]$ActivationOnly,
    [switch]$Json,
    [switch]$Version,
    [switch]$Help
)

$ScriptVersion = "2.0"

# #######################################################################################
# Display Help
# #######################################################################################

function Show-Help {
    @"
Windows Product Key and License Information Utility
Version $ScriptVersion

Usage:
    .\Get-WindowsProductKey.ps1 [OPTIONS]

Options:
    -ShowKey          Display the complete firmware OEM key, if available.
    -OEMOnly          Display firmware OEM licensing information only.
    -ActivationOnly   Display Windows activation information only.
    -Json             Return structured JSON output.
    -Version          Display the script version.
    -Help             Display this help message.

Examples:
    .\Get-WindowsProductKey.ps1
    .\Get-WindowsProductKey.ps1 -ShowKey
    .\Get-WindowsProductKey.ps1 -OEMOnly
    .\Get-WindowsProductKey.ps1 -ActivationOnly
    .\Get-WindowsProductKey.ps1 -Json
"@
}

# #######################################################################################
# Product Key Masking
# #######################################################################################

function Protect-ProductKey {
    param(
        [string]$ProductKey
    )

    if ([string]::IsNullOrWhiteSpace($ProductKey)) {
        return "Not available"
    }

    if ($ShowKey) {
        return $ProductKey
    }

    if ($ProductKey.Length -ge 5) {
        $LastFive = $ProductKey.Substring(
            $ProductKey.Length - 5
        )

        return "XXXXX-XXXXX-XXXXX-XXXXX-$LastFive"
    }

    return "XXXXX"
}

# #######################################################################################
# License Status Translation
# #######################################################################################

function Convert-LicenseStatus {
    param(
        [int]$Status
    )

    switch ($Status) {
        0 { return "Unlicensed" }
        1 { return "Licensed" }
        2 { return "Initial Grace Period" }
        3 { return "Additional Grace Period" }
        4 { return "Non-Genuine Grace Period" }
        5 { return "Notification" }
        6 { return "Extended Grace Period" }
        default { return "Unknown" }
    }
}

# #######################################################################################
# Retrieve Operating System Information
# #######################################################################################

function Get-OperatingSystemInformation {

    $OS = Get-CimInstance `
        -ClassName Win32_OperatingSystem `
        -ErrorAction Stop

    return [PSCustomObject]@{
        OperatingSystem = $OS.Caption
        Version         = $OS.Version
        BuildNumber     = $OS.BuildNumber
        Architecture    = $OS.OSArchitecture
    }
}

# #######################################################################################
# Retrieve Firmware OEM Product Key
# #######################################################################################

function Get-OEMLicenseInformation {

    try {
        $Service = Get-CimInstance `
            -ClassName SoftwareLicensingService `
            -ErrorAction Stop

        $OEMKey = $Service.OA3xOriginalProductKey

        return [PSCustomObject]@{
            OEMKeyPresent = -not (
                [string]::IsNullOrWhiteSpace($OEMKey)
            )

            OEMProductKey = Protect-ProductKey $OEMKey

            OEMDescription = $Service.OA3xOriginalProductKeyDescription
        }
    }
    catch {
        Write-Warning "Unable to retrieve firmware OEM information."

        return [PSCustomObject]@{
            OEMKeyPresent  = $null
            OEMProductKey  = "Unavailable"
            OEMDescription = "Query failed"
        }
    }
}

# #######################################################################################
# Retrieve Windows Activation Information
# #######################################################################################

function Get-ActivationInformation {

    # Windows licensing application identifier.
    $WindowsApplicationID = "55c92734-d682-4d71-983e-d6ec3f16059f"

    try {
        $Licenses = @(
            Get-CimInstance `
                -ClassName SoftwareLicensingProduct `
                -Filter "ApplicationID='$WindowsApplicationID'" `
                -ErrorAction Stop |
            Where-Object {
                $_.PartialProductKey
            }
        )

        if ($Licenses.Count -eq 0) {
            Write-Warning "No installed Windows product key records found."
            return
        }

        foreach ($License in $Licenses) {

            [PSCustomObject]@{
                ProductName       = $License.Name
                Description       = $License.Description
                LicenseStatus     = Convert-LicenseStatus `
                                        $License.LicenseStatus
                LicenseChannel    = $License.ProductKeyChannel
                PartialProductKey = $License.PartialProductKey
                GracePeriod       = $License.GracePeriodRemaining
            }
        }
    }
    catch {
        Write-Warning "Unable to retrieve Windows activation information."
    }
}

# #######################################################################################
# Display Results
# #######################################################################################

function Show-Results {
    param(
        [object]$Results
    )

    if ($Json) {
        $Results | ConvertTo-Json -Depth 5
    }
    else {
        $Results | Format-List
    }
}

# #######################################################################################
# Main
# #######################################################################################

if ($Help) {
    Show-Help
    return
}

if ($Version) {
    Write-Output $ScriptVersion
    return
}

if ($env:OS -ne "Windows_NT") {
    Write-Error "This utility requires Microsoft Windows."
    return
}

if ($OEMOnly -and $ActivationOnly) {
    Write-Error "OEMOnly and ActivationOnly cannot be combined."
    return
}

try {
    if ($OEMOnly) {
        Show-Results (Get-OEMLicenseInformation)
        return
    }

    if ($ActivationOnly) {
        Show-Results @(Get-ActivationInformation)
        return
    }

    $OS = Get-OperatingSystemInformation
    $OEM = Get-OEMLicenseInformation
    $Activation = @(Get-ActivationInformation)

    if ($Json) {

        $Results = [PSCustomObject]@{
            UtilityVersion = $ScriptVersion
            OperatingSystem = $OS
            OEMLicense = $OEM
            Activation = $Activation
        }

        Show-Results $Results
    }
    else {

        Write-Host ""
        Write-Host "======================================================"
        Write-Host " Windows Product Key and License Information"
        Write-Host " Version $ScriptVersion"
        Write-Host "======================================================"

        Write-Host "`nOperating System Information" -ForegroundColor Cyan
        Show-Results $OS

        Write-Host "`nFirmware OEM License" -ForegroundColor Cyan
        Show-Results $OEM

        Write-Host "`nWindows Activation Information" -ForegroundColor Cyan
        Show-Results $Activation
    }
}
catch {
    Write-Error "Unable to retrieve licensing information: $_"
}
