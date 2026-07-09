# Hyper-V on Windows Server 2025 Server Core — No Domain Required

## Overview

This repository contains a generalized command reference for building a lightweight, standalone, non-domain-joined Hyper-V host using Windows Server 2025 Server Core.

The goal is to keep the Hyper-V host lean while still providing practical management options through PowerShell, Windows Admin Center, and the optional Server Core Application Compatibility Feature on Demand.

This is not a fully automated deployment script. It is a command reference based on the video workflow. Review each section, replace the placeholder values, and run only the commands that apply to your environment.

## Files

| File | Description |
|---|---|
| `Hyper-V-WindowsServer2025-ServerCore-CommandReference.ps1` | Generalized PowerShell command reference for configuring Windows Server 2025 Server Core as a standalone Hyper-V host. |
| `README.md` | Documentation, usage notes, requirements, and safety reminders. |

## Scenario

Use this reference when you want to build a Hyper-V host that is:

- Lightweight
- Self-contained
- Standalone
- Non-domain-joined
- Based on Windows Server 2025 Server Core
- Manageable remotely with Windows Admin Center
- Optionally manageable locally with Hyper-V Manager and other GUI tools after installing the Application Compatibility Feature on Demand

## Requirements

- Windows Server 2025 Server Core
- Hardware virtualization support enabled in firmware
- Administrative privileges
- Network connectivity for updates and downloads, or access to offline installation media
- Windows Admin Center installer, if using browser-based management
- Features on Demand ISO, if installing the Server Core Application Compatibility Feature without Internet access
- Careful validation of disk numbers, network adapter names, IP addresses, DNS servers, firewall scope, and storage paths before running commands

## Important Notes

- Replace all placeholder values such as `<NetworkAdapterName>`, `<HostIPAddress>`, `<ComputerName>`, and `<DiskNumberForVHDXFiles>` before running a command.
- Do not run the entire file blindly. Some commands are informational, some are interactive, and some change system configuration.
- `Rename-Computer -Restart` restarts the server.
- `New-Volume` can initialize, partition, and format disks. Verify disk numbers before using it.
- `Set-NetFirewallRule` changes Windows Admin Center firewall access. Confirm your management subnet before limiting access.
- `Add-WindowsCapability -Online` means the currently running operating system is being serviced. It does not necessarily mean the system has Internet access.
- `-LimitAccess` prevents contacting Windows Update and requires a valid local source path.

## Command Reference Flow

The included PowerShell file is organized into these sections:

1. Review network adapters
2. Configure static IP and DNS settings
3. Verify network configuration
4. Install the Hyper-V role
5. Rename the server and restart
6. Check OS build and installed hotfixes
7. Download and verify Windows Admin Center
8. Install Windows Admin Center
9. Review and limit Windows Admin Center firewall access
10. Start and verify the Windows Admin Center service
11. Create Hyper-V storage folders
12. Identify disks
13. Create ReFS volumes mounted to folders
14. Install Server Core Application Compatibility Feature on Demand
15. Open local management tools such as Hyper-V Manager, Disk Management, and Network Connections

## Usage

Open an elevated PowerShell session on Windows Server 2025 Server Core, review the command reference, replace placeholders, and run commands section by section.

Example placeholder replacement:

```powershell
$intFace = 'Ethernet'

New-NetIPAddress `
    -InterfaceAlias $intFace `
    -IPAddress '192.168.10.25' `
    -DefaultGateway '192.168.10.1' `
    -PrefixLength 24

Set-DnsClientServerAddress `
    -InterfaceAlias $intFace `
    -ServerAddresses '192.168.10.10','192.168.10.11'
```

## Windows Admin Center Notes

Windows Admin Center can provide browser-based management for a standalone Server Core Hyper-V host. After installation, verify the service is running and review the inbound firewall rule. In a lab, `RemoteAddress Any` may be acceptable temporarily, but a tighter scope such as `LocalSubnet` or a specific management subnet is usually better.

## Storage Notes

The command reference uses mounted folders instead of drive letters for Hyper-V storage paths. This can make the host layout easier to understand and keep related storage paths organized.

Example layout:

```text
C:\ISO\
C:\HV\Configuration-Files\
C:\HV\Virtual-Disks\
```

ReFS is commonly used for Hyper-V storage because it is designed for resilient storage scenarios and includes features that can benefit virtual hard disk operations. Validate your storage design, backup process, and operational requirements before standardizing on any file system.

## Server Core App Compatibility FOD Notes

The Application Compatibility Feature on Demand adds useful local management tools to Server Core. In this workflow, it is used to open tools such as:

```text
virtmgmt.msc
diskmgmt.msc
ncpa.cpl
```

This can be helpful when local or RDP-based administration is needed, but the primary management path for a lean Server Core host should still be planned intentionally.

## Disclaimer

This content is for educational and lab demonstration purposes. Test all commands in a safe environment before using them in production. Review Microsoft documentation, licensing requirements, security policies, certificate requirements, firewall rules, and backup procedures for your own environment.
