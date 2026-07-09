<#
.SYNOPSIS
    Generalized command reference for configuring Windows Server 2025 Server Core as a standalone Hyper-V host.

.DESCRIPTION
    This file contains a generalized version of the commands used in the video:
    "Hyper-V on Windows Server 2025 Server Core — No Domain Required".

    The commands are intentionally kept as a command reference instead of being refactored into
    functions or an automated deployment script. Replace placeholder values before use.

.NOTES
    File Name:  Hyper-V-WindowsServer2025-ServerCore-CommandReference.ps1
    Author:     Darien Hawkins / Darien's Tips
    Created:    2026-07-09
    Version:    1.0
    Platform:   Windows Server 2025 Server Core
    Role:       Hyper-V
    Scope:      Standalone, non-domain-joined Hyper-V host

.REQUIREMENTS
    - Windows Server 2025 Server Core
    - Administrative privileges
    - Hyper-V capable hardware with virtualization enabled
    - Network access or offline installation media, depending on the command
    - Windows Admin Center installer, if using browser-based management
    - Features on Demand ISO, if installing App Compatibility FOD without Internet access

.WARNING
    This is a generalized command reference, not a fully automated script.
    Replace all placeholder values before use.
    Review disk numbers carefully before running New-Volume.
    Review firewall scope carefully before changing Windows Admin Center access.
    Test in a lab before using in production.

.DISCLAIMER
    This content is provided for educational and demonstration purposes.
    Validate all commands, settings, licensing requirements, firewall rules, certificate choices,
    backup procedures, and security requirements for your environment.
#>

# ============================================================================
# Section 1 - Review Network Adapters
# ============================================================================

Get-NetAdapter


# ============================================================================
# Section 2 - Configure Static IP Address and DNS Servers
# Replace placeholder values before running.
# ============================================================================

$intFace = '<NetworkAdapterName>'

New-NetIPAddress `
    -InterfaceAlias $intFace `
    -IPAddress '<HostIPAddress>' `
    -DefaultGateway '<DefaultGatewayIPAddress>' `
    -PrefixLength '<CIDRPrefixLength>'

Set-DnsClientServerAddress `
    -InterfaceAlias $intFace `
    -ServerAddresses '<PrimaryDNSServer>','<SecondaryDNSServer>'


# ============================================================================
# Section 3 - Verify Network Configuration
# ============================================================================

ipconfig /all
Get-NetIPConfiguration -All


# ============================================================================
# Section 4 - Install the Hyper-V Role
# ============================================================================

Install-WindowsFeature -Name Hyper-V -IncludeAllSubFeature -IncludeManagementTools


# ============================================================================
# Section 5 - Rename the Computer and Restart
# Replace placeholder value before running.
# ============================================================================

Rename-Computer -Restart -NewName '<ComputerName>'


# ============================================================================
# Section 6 - Check OS Version, Build Number, and Installed Hotfixes
# ============================================================================

cmd /c ver
Get-HotFix


# ============================================================================
# Section 7 - Download the Windows Admin Center Installer
# Replace placeholder values before running.
# Common source example: https://aka.ms/WACdownload
# ============================================================================

$parameters = @{
    Source      = '<WindowsAdminCenterDownloadUrl>'
    Destination = '<DownloadPath>\WindowsAdminCenter.exe'
}

Start-BitsTransfer @parameters


# ============================================================================
# Section 8 - Verify the Windows Admin Center Installer Code-Signing Signature
# Replace placeholder value before running.
# ============================================================================

Get-AuthenticodeSignature -FilePath '<DownloadPath>\WindowsAdminCenter.exe'


# ============================================================================
# Section 9 - Start the Windows Admin Center Installer
# Replace placeholder value before running.
# ============================================================================

& '<DownloadPath>\WindowsAdminCenter.exe'


# ============================================================================
# Section 10 - Check the Windows Admin Center Firewall Rule and Port Filter
# Replace placeholder value before running.
# Common rule display name example: WacInboundOpenException
# ============================================================================

Get-NetFirewallRule -displayName '<WindowsAdminCenterFirewallRuleDisplayName>' |
Get-NetFirewallPortFilter


# ============================================================================
# Section 11 - Check the Windows Admin Center Firewall Address Filter
# Replace placeholder value before running.
# ============================================================================

Get-NetFirewallRule -displayName '<WindowsAdminCenterFirewallRuleDisplayName>' |
Get-NetFirewallAddressFilter


# ============================================================================
# Section 12 - Limit Windows Admin Center Firewall Access
# Replace placeholder values before running.
# Common RemoteAddress example: LocalSubnet
# ============================================================================

Set-NetFirewallRule -displayName '<WindowsAdminCenterFirewallRuleDisplayName>' -RemoteAddress '<RemoteAddressScope>'


# ============================================================================
# Section 13 - Check the Windows Admin Center Firewall Address Filter Again
# Replace placeholder value before running.
# ============================================================================

Get-NetFirewallRule -displayName '<WindowsAdminCenterFirewallRuleDisplayName>' |
Get-NetFirewallAddressFilter


# ============================================================================
# Section 14 - Start and Verify the Windows Admin Center Service
# Replace placeholder value before running.
# Common service name example: windowsadmincenter
# ============================================================================

Start-Service -Name '<WindowsAdminCenterServiceName>' ; `
Get-Service '<WindowsAdminCenterServiceName>'


# ============================================================================
# Section 15 - Create Hyper-V Storage Folders
# Replace placeholder values before running.
# ============================================================================

New-Item -Type Directory -Path '<ISOFolderPath>'
New-Item -Type Directory -Path '<VMConfigurationFolderPath>'
New-Item -Type Directory -Path '<VirtualDiskFolderPath>'


# ============================================================================
# Section 16 - List and Identify Disks
# ============================================================================

Get-Disk


# ============================================================================
# Section 17 - Create ReFS Volumes Mounted to Folders
# Replace placeholder values before running.
# Verify disk numbers before running New-Volume.
# ============================================================================

$NewVolume1Params = @{
    DiskNumber   = '<DiskNumberForVMConfigurationFiles>'
    FriendlyName = '<VMConfigurationVolumeFriendlyName>'
    FileSystem   = '<FileSystem>'
    AccessPath   = '<VMConfigurationMountFolderPath>'
}

$NewVolume2Params = @{
    DiskNumber   = '<DiskNumberForVHDXFiles>'
    FriendlyName = '<VHDXVolumeFriendlyName>'
    FileSystem   = '<FileSystem>'
    AccessPath   = '<VHDXMountFolderPath>'
}

$NewVolume3Params = @{
    DiskNumber   = '<DiskNumberForISOFiles>'
    FriendlyName = '<ISOVolumeFriendlyName>'
    FileSystem   = '<FileSystem>'
    AccessPath   = '<ISOMountFolderPath>'
}

New-Volume @NewVolume1Params
New-Volume @NewVolume2Params
New-Volume @NewVolume3Params


# ============================================================================
# Section 18 - Install Server Core App Compatibility FOD from Windows Update
# ============================================================================

Add-WindowsCapability -Online -Name ServerCore.AppCompatibility~~~~0.0.1.0


# ============================================================================
# Section 19 - Install Server Core App Compatibility FOD from Offline Source
# Replace placeholder value before running.
# ============================================================================

$AppCompatibilityFodParams = @{
    Online      = $true
    Name        = 'ServerCore.AppCompatibility~~~~0.0.1.0'
    LimitAccess = $true
    Source      = '<FeaturesOnDemandSourcePath>'
}

Add-WindowsCapability @AppCompatibilityFodParams


# ============================================================================
# Section 20 - Open Local Hyper-V Manager
# Requires Server Core App Compatibility FOD.
# ============================================================================

virtmgmt.msc


# ============================================================================
# Section 21 - Open Disk Management
# Requires Server Core App Compatibility FOD.
# ============================================================================

diskmgmt.msc


# ============================================================================
# Section 22 - Open Network Connections
# Requires Server Core App Compatibility FOD in this workflow/lab.
# ============================================================================

ncpa.cpl


# ============================================================================
# Section 23 - Review Network Adapter Details
# ============================================================================

Get-NetAdapter
