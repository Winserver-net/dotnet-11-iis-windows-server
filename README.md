# Host a .NET 11 App on IIS (Windows Server) with PowerShell

PowerShell scripts to install IIS and the .NET Hosting Bundle, create an IIS site for an ASP.NET Core app, deploy updates without locked-file errors, check the app's health, and add HTTPS.

Full step-by-step guide: **[How to Host a .NET 11 App on IIS with PowerShell](https://www.winserver.net/blog/host-dotnet-11-iis-windows-server/)**

## What's in this repository

| Script | What it does | Changes your server? |
|---|---|---|
| `1-install-iis-hosting-bundle.ps1` | Installs IIS and the latest .NET Hosting Bundle (64-bit), restarts IIS and lists the installed runtimes and ASP.NET Core Module | Yes |
| `2-create-site.ps1` | Creates the IIS site and application pool (No Managed Code, always running, no idle timeout), folder permissions and a logs folder | Yes |
| `3-deploy.ps1` | Deploys a new version with `app_offline.htm`, so files aren't locked, then brings the app back online | Yes |
| `4-check.ps1` | Health check: runtimes, ASP.NET Core Module, site and pool state, a test request and recent module errors | No |
| `5-add-https.ps1` | Opens ports 80/443 and adds an HTTPS binding (SNI) using a certificate already on the server | Yes |

## Requirements

- **Windows Server 2016 or later** with administrator access
- An ASP.NET Core app targeting **.NET 11** (`<TargetFramework>net11.0</TargetFramework>`)
- A domain name pointing to the server (for the site binding and HTTPS)

## Quick start

Click **Code → Download ZIP** and extract it. Open **Windows PowerShell as Administrator** in the `scripts` folder:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force
.\1-install-iis-hosting-bundle.ps1
```

**Publish your app** (on your PC or the server) and copy the output to `C:\deploy\publish`:

```powershell
dotnet publish -c Release -o .\publish
```

**Edit the values at the top of scripts 2–5** (`$SiteName`, `$HostName`, paths) to match your app and domain, then:

```powershell
.\2-create-site.ps1
.\3-deploy.ps1
.\4-check.ps1
.\5-add-https.ps1     # after a certificate for your domain is installed
```

## Deploying updates

Publish the new version to `C:\deploy\publish`, then run `.\3-deploy.ps1`. It puts `app_offline.htm` in the site folder, which makes the ASP.NET Core Module stop the app and release its files, copies the new files, then removes the offline page.

**Warning:** `robocopy /MIR` makes the site folder an exact copy of the publish folder, so files that exist only on the server (except the `logs` folder) are deleted. Keep uploads and data outside the site folder.

## HTTPS certificates

`5-add-https.ps1` uses a certificate that's already in **Local Computer → Personal** (`Cert:\LocalMachine\My`). It matches your domain name exactly or through a wildcard certificate, and picks the one that expires last. For a free certificate, a Let's Encrypt client for IIS such as win-acme can request and renew it for you.

## Troubleshooting

| Error | Likely cause | Fix |
|---|---|---|
| **HTTP 500.19** | The .NET Hosting Bundle isn't installed, so IIS doesn't understand `web.config` | Run `1-install-iis-hosting-bundle.ps1` again |
| **HTTP 500.30** | The app failed to start | Run the app directly to see the error: `cd C:\inetpub\MyApp; dotnet .\MyApp.dll` |
| **HTTP 500.31** | The required .NET runtime version isn't installed | Check `dotnet --list-runtimes` and install the matching Hosting Bundle |
| **HTTP 503** | The application pool is stopped | `Start-WebAppPool -Name MyApp`, then check `4-check.ps1` for the reason |
| Files locked during deployment | The app is still running | Use `3-deploy.ps1`, which takes the app offline first |
| "No valid certificate" (script 5) | No certificate for your domain in the store | Install one first (see above) |

`4-check.ps1` also shows the latest **ASP.NET Core Module** events from the Application log, which usually explain startup errors.

## License

[MIT](LICENSE). Provided as-is, without warranty. Test on a non-production server first.

---

Maintained by [Winserver](https://www.winserver.net/), Windows VPS hosting in Osaka, Japan. More scripts: [github.com/Winserver-net](https://github.com/Winserver-net)
