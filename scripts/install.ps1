# Installs HPilot to Program Files, where only administrators can change it.
# HPilot starts elevated at logon, so it must not live in a user-writable folder.
$ErrorActionPreference = 'Stop'
$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole('Administrator')
if (-not $admin) {
    Start-Process powershell -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
    return
}

# Next to the script in a release archive, or in the build folder of a clone.
$source = @($PSScriptRoot, (Join-Path $PSScriptRoot '..\target\release')) |
    Where-Object { Test-Path (Join-Path $_ 'hpilot.exe') } | Select-Object -First 1
if (-not $source) { throw 'hpilot.exe not found. Build it first: cargo build --release' }

# The signed driver behind most sensors. HPilot also runs without it.
if (-not (Test-Path (Join-Path $env:ProgramFiles 'PawnIO'))) {
    Write-Host 'Installing the PawnIO sensor driver...'
    winget install --id namazso.PawnIO -e --silent --source winget --accept-package-agreements --accept-source-agreements
    if ($LASTEXITCODE) { Write-Warning 'PawnIO was not installed. You can add it later from the HPilot settings.' }
}

$target = Join-Path $env:ProgramFiles 'HPilot'
$running = Get-Process hpilot -ErrorAction SilentlyContinue
if ($running) {
    $running | Stop-Process -Force
    $running | Wait-Process -Timeout 10 -ErrorAction SilentlyContinue
}
New-Item -ItemType Directory -Force $target | Out-Null
Copy-Item (Join-Path $source 'hpilot.exe'), (Join-Path $source 'hpilotctl.exe') $target -Force
Copy-Item (Join-Path $PSScriptRoot 'uninstall.ps1') $target -Force

$link = (New-Object -ComObject WScript.Shell).CreateShortcut(
    (Join-Path $env:ProgramData 'Microsoft\Windows\Start Menu\Programs\HPilot.lnk'))
$link.TargetPath = Join-Path $target 'hpilot.exe'
$link.WorkingDirectory = $target
$link.Save()

$key = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\HPilot'
New-Item $key -Force | Out-Null
$values = @{
    DisplayName     = 'HPilot'
    DisplayVersion  = (Get-Item (Join-Path $target 'hpilot.exe')).VersionInfo.ProductVersion
    DisplayIcon     = Join-Path $target 'hpilot.exe'
    InstallLocation = $target
    UninstallString = "powershell -NoProfile -ExecutionPolicy Bypass -File `"$target\uninstall.ps1`""
}
foreach ($v in $values.GetEnumerator()) { Set-ItemProperty $key $v.Key $v.Value }

Start-Process (Join-Path $target 'hpilot.exe')
