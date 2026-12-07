# Health check for an ASP.NET Core app on IIS. Changes nothing.
# Run in Windows PowerShell as Administrator.

$SiteName = "MyApp"
$HostName = "app.example.com"

Import-Module WebAdministration

"--- Installed ASP.NET Core runtimes ---"
& "$env:ProgramFiles\dotnet\dotnet.exe" --list-runtimes | Select-String "AspNetCore"

"--- ASP.NET Core Module ---"
$ancm = Get-WebGlobalModule | Where-Object Name -eq "AspNetCoreModuleV2"
if ($ancm) { "Installed" } else { "MISSING: install or repair the .NET Hosting Bundle" }

"--- Site and app pool ---"
Get-Website -Name $SiteName | Select-Object Name, State, PhysicalPath
Get-WebAppPoolState -Name $SiteName

"--- Test request from the server ---"
try {
  $r = Invoke-WebRequest -Uri "http://localhost/" -Headers @{ Host = $HostName } -UseBasicParsing -TimeoutSec 30
  "HTTP $($r.StatusCode): the app is responding"
} catch {
  "Request failed: $($_.Exception.Message)"
}

"--- Latest ASP.NET Core Module events ---"
Get-WinEvent -FilterHashtable @{ LogName = "Application"; ProviderName = "IIS AspNetCore Module V2" } `
  -MaxEvents 5 -ErrorAction SilentlyContinue |
  Format-List TimeCreated, LevelDisplayName, Message
