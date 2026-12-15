# Builds the release, the portable archive and the installer into dist\.
#   powershell -ExecutionPolicy Bypass -File scripts\package.ps1 [-Iscc path\to\ISCC.exe]
param([string]$Iscc)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
Set-Location $root

$version = (Select-String -Path Cargo.toml -Pattern '^version = "(.+)"').Matches[0].Groups[1].Value
cargo build --release --locked
if ($LASTEXITCODE) { throw 'cargo build failed' }

$dist = Join-Path $root 'dist'
Remove-Item $dist -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory $dist | Out-Null

# Portable: an empty config.toml next to the program keeps all settings there.
$p = Join-Path $dist 'portable'
New-Item -ItemType Directory $p | Out-Null
Copy-Item target\release\hpilot.exe, target\release\hpilotctl.exe, LICENSE.md $p
New-Item (Join-Path $p 'config.toml') -ItemType File | Out-Null
@"
HPilot $version (portable)

Run hpilot.exe. Settings are kept in config.toml in this folder.
For all sensors and real fan speeds, install the PawnIO driver once:
    winget install namazso.PawnIO
or from HPilot: Settings, Sensor driver.

https://github.com/ethemdemirkaya/HPilot
"@ | Set-Content (Join-Path $p 'README.txt') -Encoding utf8
Compress-Archive "$p\*" (Join-Path $dist "HPilot-$version-portable-x64.zip")
Remove-Item $p -Recurse -Force

# Installer, with the signed PawnIO setup inside.
$pawn = Join-Path $dist 'PawnIO_setup.exe'
Invoke-WebRequest 'https://github.com/namazso/PawnIO.Setup/releases/download/2.2.0/PawnIO_setup.exe' -OutFile $pawn
if ((Get-AuthenticodeSignature $pawn).Status -ne 'Valid') { throw 'PawnIO_setup.exe signature is not valid' }
if (-not $Iscc) {
    $Iscc = @("${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe", "$env:ProgramFiles\Inno Setup 6\ISCC.exe",
              "$env:ProgramFiles\Inno Setup 7\ISCC.exe", "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe") |
        Where-Object { Test-Path $_ } | Select-Object -First 1
}
if (-not $Iscc) { throw 'Inno Setup (ISCC.exe) not found; pass -Iscc' }
& $Iscc /Q "/DVersion=$version" installer\hpilot.iss
if ($LASTEXITCODE) { throw 'ISCC failed' }
Remove-Item $pawn

Get-ChildItem $dist | ForEach-Object {
    $hash = (Get-FileHash $_.FullName -Algorithm SHA256).Hash.ToLower()
    "$hash  $($_.Name)"
} | Set-Content (Join-Path $dist 'SHA256SUMS.txt') -Encoding ascii
Get-ChildItem $dist | Select-Object Name, Length
