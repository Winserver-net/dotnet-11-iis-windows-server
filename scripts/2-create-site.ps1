# Creates an IIS site and application pool for an ASP.NET Core app.
# Run in Windows PowerShell as Administrator. Change the three values below.

$SiteName = "MyApp"                  # name for the IIS site and app pool
$HostName = "app.example.com"        # your domain name
$SitePath = "C:\inetpub\$SiteName"   # where the app's files will live

Import-Module WebAdministration

# Folder for the app, with a logs folder for troubleshooting
New-Item -ItemType Directory -Force -Path "$SitePath\logs" | Out-Null

# Application pool: "No Managed Code", always running, no idle shutdown
New-WebAppPool -Name $SiteName | Out-Null
Set-ItemProperty "IIS:\AppPools\$SiteName" -Name managedRuntimeVersion -Value ""
Set-ItemProperty "IIS:\AppPools\$SiteName" -Name startMode -Value "AlwaysRunning"
Set-ItemProperty "IIS:\AppPools\$SiteName" -Name processModel.idleTimeout -Value ([TimeSpan]::Zero)

# Let the app pool read the app and write to the logs folder
icacls $SitePath /grant "IIS AppPool\${SiteName}:(OI)(CI)RX" | Out-Null
icacls "$SitePath\logs" /grant "IIS AppPool\${SiteName}:(OI)(CI)M" | Out-Null

# Site on port 80 for your domain name
New-Website -Name $SiteName -PhysicalPath $SitePath -ApplicationPool $SiteName `
  -Port 80 -HostHeader $HostName | Out-Null

Get-Website -Name $SiteName | Select-Object Name, State, PhysicalPath, Bindings
