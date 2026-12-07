# Installs IIS and the latest .NET Hosting Bundle, then checks the result.
# Run in Windows PowerShell as Administrator.

# 1. Install IIS (Web Server role) with management tools
Install-WindowsFeature -Name Web-Server, Web-WebSockets -IncludeManagementTools

# 2. Download the current .NET Hosting Bundle from Microsoft
$installer = "$env:TEMP\dotnet-hosting-win.exe"
Invoke-WebRequest -Uri "https://dotnet.microsoft.com/permalink/dotnetcore-current-windows-runtime-bundle-installer" `
  -OutFile $installer -UseBasicParsing

# 3. Install it silently (64-bit only)
$p = Start-Process -FilePath $installer -ArgumentList "/install", "/quiet", "/norestart", "OPT_NO_X86=1" -Wait -PassThru
"Hosting Bundle installer exit code: $($p.ExitCode)  (0 = success, 3010 = success, restart needed)"

# 4. Restart IIS so it loads the ASP.NET Core Module
net stop was /y
net start w3svc

# 5. Check what was installed
& "$env:ProgramFiles\dotnet\dotnet.exe" --list-runtimes
Import-Module WebAdministration
Get-WebGlobalModule | Where-Object Name -like "AspNetCoreModule*" | Select-Object Name, Image
