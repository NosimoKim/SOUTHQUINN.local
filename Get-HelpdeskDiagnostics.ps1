$ReportFolder = "C:\Users\Administrator\Desktop\HelpdeskScript\Reports"
New-Item -Path $ReportFolder -ItemType Directory -Force | Out-Null 
$Timestamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
$ReportPath = Join-Path $ReportFolder "HelpdeskReport_$Timestamp.txt"
Start-Transcript -Path $ReportPath -Append | Out-Null


#SouthQuinn.local - Helpdesk Diagnostics
#Section 1 : Computer and User Information 
Write-Host "`n==== COMPUTER AND USER INFORMATION ====" -ForegroundColor Cyan
$ComputerInfo = Get-CimInstance Win32_ComputerSystem
$OperatingSystem = Get-CimInstance Win32_OperatingSystem
Write-Host "Computer Name : $($ComputerInfo.Name)"
Write-Host "Current User : $env:USERDOMAIN\$env:USERNAME"
Write-Host "Domain : $($ComputerInfo.Domain)"
Write-Host "Domain Joined : $($ComputerInfo.PartOfDomain)"
Write-Host "Operating System : $($OperatingSystem.Caption)"
Write-Host "OS Version : $($OperatingSystem.Version)"
Write-Host "Last Boot : $($OperatingSystem.LastBootUpTime)"

#Section 2: Network Configuration
Write-Host "`n ==== NETWORK CONFIGURATION ====" -ForegroundColor Cyan
$NetworkInfo = Get-NetIPConfiguration |
 Where-Object { $_.IPv4Address -ne $null}
foreach ($Network in $NetworkInfo) {
Write-Host "Interface : $($Network.InterfaceAlias)"
Write-Host "IPv4 Address : $($Network.IPv4Address.IPAddress -join ',')"
Write-Host "Gateway : $($Network.IPv4DefaultGateway.NextHop)"
Write-Host "DNS Servers : $($Network.DNSServer.ServerAddresses -join ',')"
}

#Section 3: DNS Diagnostics
Write-Host "`n==== DNS DIAGNOSTICS ====" -ForegroundColor Cyan

$DNSServer = "192.168.22.132"

$DNSNames = @(
"SouthQuinn.local",
"WIN-2ALUPB5HKAR.SouthQuinn.local"
)

foreach ($Name in $DNSNames) {
Write-Host "`nTesting DNS: $Name"
try {
$DNSResult = Resolve-DnsName -Name $Name -Server $DNSServer -ErrorAction Stop 

$DNSResult |
Select-Object Name, Type, IPAddress |
Format-Table -AutoSize |
Out-Host
}

catch {
Write-Host "DNS lookup failed: $($_.Exception.Message)" -ForegroundColor Red
}
}

#Section 4: Domain Controller Connectivity 
Write-Host "`n==== DOMAIN CONTROLLER CONNECTIVITY ====" -ForegroundColor Cyan
$DomainController = "192.168.22.132" 
$Ports = @(
@{ Name = "DNS";Port = 53}, 
@{ Name = "Kerberos"; Port = 88},
@{ Name = "LDAP"; Port = 389},
@{ Name = "SMB" ; Port = 445}
)
foreach ($Service in $Ports) {
$Result = Test-NetConnection -ComputerName $DomainController `
-Port $Service.Port -WarningAction SilentlyContinue
   if ($Result.TcpTestSucceeded) {
   Write-Host "$($Service.Name) (Port $($Service.Port)) : PASS" -ForegroundColor Green
   }
   else {
   Write-Host "$($Service.Name) (Port $($Service.Port)) : FAIL" -ForegroundColor Red
   }
   }

   #Section 5 : Disk Space Diagnostics
   Write-Host "`n==== DISK SPACE DIAGNOSTICS ====" -ForegroundColor Cyan
   $Disks = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3"
   foreach ($Disk in $Disks) {
   $FreeGB = [math]::Round($Disk.FreeSpace / 1GB, 2)
   $TotalGB = [math]::Round($Disk.Size /1GB, 2)
   $FreePercent = [math]::Round((([double]$Disk.FreeSpace /[double]$Disk.Size) * 100), 2)

   Write-Host "`nDrive: $($Disk.DeviceID)"
   Write-Host "Total Space : $TotalGB GB"
   Write-Host "Free Space : $FreeGB GB"
   Write-Host "Free Space Percentage: $FreePercent%"

   if ($FreePercent -lt 10) {
   Write-Host "WARNING: Low disk space!" -ForegroundColor Red
   }
   else {
   Write-Host "Disk space looks healthy." -ForegroundColor Green
   }
   }
   
   #Section 6: Windows Services Diagnostics

   Write-Host "`n==== WINDOWS SERVICES DIAGNOSTICS ====" -ForegroundColor Cyan

   $Services = @(
   "Dnscache",
   "NetLogon",
   "LanmanWorkstation",
   "Dhcp"
   )

   foreach ($ServiceName in $Services) {
   $Service = Get-Service -Name $ServiceName -ErrorAction SilentlyContinue
if ($null -eq $Service) {
    Write-Host "$ServiceName : NOT FOUND" -ForegroundColor Yellow
}
elseif ($Service.Status -eq "Running") {
    Write-Host "$ServiceName : RUNNING" -ForegroundColor Green
}
else {
    Write-Host "$ServiceName : $($Service.Status)" -ForegroundColor Yellow
}
}

#Section 7: Recent System Errors
Write-Host "`n==== RECENT SYSTEM ERRORS ====" -ForegroundColor Cyan
$StartTime = (Get-Date).AddHours(-24)
try {
$Events = Get-WinEvent -FilterHashtable @{
LogName = "System"
Level = 2
StartTime = $StartTime
} -MaxEvents 15 -ErrorAction Stop

foreach ($Event in $Events) {
Write-Host "`nEvent ID : $($Event.Id)" -ForegroundColor Yellow
Write-Host "Date: $($Event.TimeCreated)"
Write-Host "Source: $($Event.ProviderName)"
Write-Host "Message: $($Event.Message)"
}

}
catch { 
if ($_.Exception.Message -like "*No events were found*" ){
  Write-Host "No system errors found in the last 24 hours." -ForegroundColor Green
 }
else {
Write-Host "Unable to retrieve system errors: $($_.Exception.Message)" -ForegroundColor Red
}
}


#Last Section: Save the diagnostic Information in a text file

Write-Host "`nDiagnostic report generated: $(Get-Date)"
Write-Host "Computer : $env:COMPUTERNAME"
Write-Host "User : $env:USERDOMAIN\$env:USERNAME"

Stop-Transcript | Out-Null 