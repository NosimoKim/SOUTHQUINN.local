# SOUTHQUINN.local – Active Directory Home Lab

## Project Overview

This project documents my hands-on experience building, configuring and administering an Active Directory domain environment using Windows Server and Windows 10.

I created a domain-based lab to practise core system administration tasks, manage users and security groups, configure Group Policy, automate administrative tasks with PowerShell, and develop a PowerShell script for helpdesk diagnostics.

**Domain:** `SouthQuinn.local`

## Lab Environment

| Component | Details |
|---|---|
| Domain | SouthQuinn.local |
| Domain Controller | Windows Server |
| Client Machine | Windows 10 Education |
| Domain Controller IP | 192.168.22.132 |
| Client IP | 192.168.22.134 |
| Administration Tools | Active Directory Users and Computers, Group Policy Management, PowerShell and RSAT |

## Project Phases

### Phase 1 – Active Directory Setup and Group Policy

Built the initial domain environment and worked with Active Directory and Group Policy.

Key tasks included:
- Configuring and joining a Windows 10 client to the domain.
- Creating and managing domain users and organisational units.
- Configuring password and account lockout policies.
- Applying Group Policy restrictions and desktop settings.
- Configuring shared folders, drive mapping and file server resource management.
- Creating and configuring a service account.

### Phase 2 – Active Directory Administration Using PowerShell

Used PowerShell to manage Active Directory objects and Group Policy.

Key tasks included:
- Creating organisational units and domain user accounts.
- Organising users into departmental structures.
- Creating Global Security Groups and assigning users.
- Managing and verifying Group Policy Objects.
- Configuring departmental restrictions and wallpaper policies.
- Using PowerShell commands to verify administrative changes.

### Phase 3 – PowerShell Helpdesk Diagnostics Script

Developed `Get-HelpdeskDiagnostics.ps1` to automate the collection of basic helpdesk diagnostic information.

The script collects:
- Computer, user and operating system information.
- Network configuration and DNS information.
- Connectivity checks to important domain services.
- Disk capacity information.
- Windows service status.
- Recent System event log errors.
- A timestamped diagnostic report.

The script is designed for read-only diagnostic checks and does not make configuration changes to the machine.

## Skills Demonstrated

- Windows Server Administration
- Active Directory Domain Services (AD DS)
- User and Group Management
- Organisational Unit Management
- Group Policy Administration
- DNS and Domain Connectivity
- File Sharing and Permissions
- PowerShell Scripting and Automation
- Remote Server Administration Tools (RSAT)
- Helpdesk Troubleshooting and Diagnostics

## Project Documentation

This repository contains the project documentation, configuration work and supporting screenshots from the lab exercises.

## Conclusion

This project gave me practical experience in building and managing an Active Directory domain, administering users and groups, configuring Group Policy, and using PowerShell for administration and helpdesk diagnostics. It also helped me develop my troubleshooting skills and understand how these technologies are used in a real-world IT support and systems administration environment.
