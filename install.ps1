$ErrorActionPreference = 'Stop'

# Windows deprecated VBScript, start hidden via PowerShell instead
$Launcher = "$env:ALLUSERSPROFILE\BingWallpaper.ps1"
$Legacy = "$env:ALLUSERSPROFILE\BingWallpaper.vbs"
$LauncherContent = @'
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor 3072
(New-Object Net.WebClient).DownloadString('https://cdn.jsdelivr.net/gh/star2000/BingWallpaper@master/wallup.ps1') | iex
'@

Set-Content -Path $Launcher -Value $LauncherContent -Encoding ASCII

if ($Host.Version.Major -ge 3) {
    Register-ScheduledTask BingWallpaper star2000 (
        New-ScheduledTaskAction powershell.exe "-NoProfile -NonInteractive -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$Launcher`""
    ) (
        New-ScheduledTaskTrigger -Daily -At 0:0z
    ) (
        New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -RunOnlyIfNetworkAvailable -StartWhenAvailable
    ) -Force | Out-Null
}
else {
    $Xml = "$env:TMP\BingWallpaper.xml"
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor 3072;
    (New-Object Net.WebClient).DownloadFile('https://cdn.jsdelivr.net/gh/star2000/BingWallpaper@master/BingWallpaper.xml', $Xml)
    schtasks /Create /XML $Xml /TN '\star2000\BingWallpaper' /F
    Remove-Item $Xml -Force
}

# Remove the legacy VBScript launcher
if (Test-Path $Legacy) {
    Remove-Item $Legacy -Force -ErrorAction SilentlyContinue
}

schtasks /Run /TN '\star2000\BingWallpaper'
