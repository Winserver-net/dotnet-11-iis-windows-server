# Adds an HTTPS binding to the IIS site, using a certificate already in the
# server's certificate store, and opens ports 80 and 443 in Windows Firewall.
# Run in Windows PowerShell as Administrator. Change the two values below.
#
# No certificate yet? Get a free Let's Encrypt certificate for IIS with a tool
# such as win-acme, or import one from your certificate provider into
# Local Computer > Personal (Cert:\LocalMachine\My).

$SiteName = "MyApp"                  # the IIS site from 2-create-site.ps1
$HostName = "app.example.com"        # your domain name

Import-Module WebAdministration

# 1. Firewall: allow HTTP and HTTPS
if (-not (Get-NetFirewallRule -DisplayName "IIS HTTP/HTTPS" -ErrorAction SilentlyContinue)) {
    New-NetFirewallRule -DisplayName "IIS HTTP/HTTPS" -Direction Inbound -Protocol TCP -LocalPort 80, 443 -Action Allow | Out-Null
}

# 2. Find a valid certificate for the domain (exact name or wildcard), newest expiry first
$cert = Get-ChildItem Cert:\LocalMachine\My |
    Where-Object { $_.HasPrivateKey -and $_.NotAfter -gt (Get-Date) -and
                   ($_.DnsNameList.Unicode | Where-Object { $HostName -like $_ }) } |
    Sort-Object NotAfter -Descending | Select-Object -First 1
if (-not $cert) {
    throw "No valid certificate for $HostName in Cert:\LocalMachine\My. Install one first (see the note at the top)."
}
"Using certificate: $($cert.Subject), expires $($cert.NotAfter.ToString('yyyy-MM-dd'))"

# 3. HTTPS binding with SNI (lets several sites share port 443)
if (-not (Get-WebBinding -Name $SiteName -Protocol https -HostHeader $HostName)) {
    New-WebBinding -Name $SiteName -Protocol https -Port 443 -HostHeader $HostName -SslFlags 1
}
(Get-WebBinding -Name $SiteName -Protocol https -HostHeader $HostName).AddSslCertificate($cert.Thumbprint, "My")

Get-WebBinding -Name $SiteName | Select-Object protocol, bindingInformation, sslFlags

# 4. Test (works once your domain's DNS points to this server)
try {
    $r = Invoke-WebRequest -Uri "https://$HostName/" -UseBasicParsing -TimeoutSec 30
    "HTTPS OK: HTTP $($r.StatusCode)"
} catch {
    "HTTPS test failed: $($_.Exception.Message)"
}
