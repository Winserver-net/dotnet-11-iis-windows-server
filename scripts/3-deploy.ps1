# Deploys a new version of the app with no locked-file errors.
# Run in Windows PowerShell as Administrator.

$Source   = "C:\deploy\publish"      # folder with your new "dotnet publish" output
$SitePath = "C:\inetpub\MyApp"       # the IIS site folder

# 1. Take the app offline: the ASP.NET Core Module stops the app and releases its files
Set-Content -Path "$SitePath\app_offline.htm" -Value "<h1>Updating. Back in a moment.</h1>"
Start-Sleep -Seconds 5

# 2. Copy the new files. Keeps the logs folder and the offline page.
robocopy $Source $SitePath /MIR /XD "$SitePath\logs" /XF app_offline.htm /R:2 /W:2 /NFL /NDL

# 3. Bring the app back online
Remove-Item "$SitePath\app_offline.htm"
"Deployed. Robocopy exit code $LASTEXITCODE (0-7 = OK, 8 or higher = errors)."
