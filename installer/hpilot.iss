; HPilot installer. Built by scripts/package.ps1, which passes /DVersion and /DBin.

#ifndef Version
  #define Version "0.0.0"
#endif
#ifndef Bin
  #define Bin "..\target\release"
#endif

[Setup]
AppId={{5B7E2C41-8F3A-4D6B-9C1E-7A2F4E6B3D90}
AppName=HPilot
AppVersion={#Version}
AppVerName=HPilot {#Version}
AppPublisher=HPilot contributors
AppPublisherURL=https://github.com/ethemdemirkaya/HPilot
AppSupportURL=https://github.com/ethemdemirkaya/HPilot/issues
AppUpdatesURL=https://github.com/ethemdemirkaya/HPilot/releases
DefaultDirName={autopf}\HPilot
DefaultGroupName=HPilot
DisableProgramGroupPage=yes
DisableWelcomePage=no
OutputDir=..\dist
OutputBaseFilename=HPilot-{#Version}-setup
SetupIconFile=..\assets\hpilot.ico
UninstallDisplayIcon={app}\hpilot.exe
UninstallDisplayName=HPilot
WizardImageFile=..\assets\brand\wizard-1.bmp,..\assets\brand\wizard-2.bmp
WizardSmallImageFile=..\assets\brand\wizard-small-1.bmp,..\assets\brand\wizard-small-2.bmp
WizardImageFileDynamicDark=..\assets\brand\wizard-1.bmp,..\assets\brand\wizard-2.bmp
WizardSmallImageFileDynamicDark=..\assets\brand\wizard-small-1.bmp,..\assets\brand\wizard-small-2.bmp
WizardImageStretch=yes
WizardStyle=modern dynamic
Compression=lzma2/ultra64
SolidCompression=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
#ifdef Preview
PrivilegesRequired=lowest
#else
PrivilegesRequired=admin
#endif
MinVersion=10.0.19041
CloseApplications=no
VersionInfoVersion={#Version}
VersionInfoProductName=HPilot

[Languages]
Name: "en"; MessagesFile: "compiler:Default.isl"
Name: "tr"; MessagesFile: "compiler:Languages\Turkish.isl"

[CustomMessages]
en.Autostart=Start HPilot with Windows
tr.Autostart=HPilot'u Windows ile başlat
en.Driver=Install the PawnIO sensor driver (recommended: all sensors, real fan speeds, fan stop)
tr.Driver=PawnIO sensör sürücüsünü kur (önerilir: tüm sensörler, gerçek fan hızı, fan durdurma)
en.Shortcuts=Shortcuts:
tr.Shortcuts=Kısayollar:
en.Extras=Extras:
tr.Extras=Ek bileşenler:
en.DriverRun=Installing the PawnIO sensor driver...
tr.DriverRun=PawnIO sensör sürücüsü kuruluyor...
en.Launch=Start HPilot
tr.Launch=HPilot'u başlat
en.NotHp=HPilot is made for HP OMEN and Victus laptops. This computer does not look like one, so most features will not work. Continue anyway?
tr.NotHp=HPilot, HP OMEN ve Victus dizüstüler için yapıldı. Bu bilgisayar onlardan biri gibi görünmüyor, çoğu özellik çalışmayacak. Yine de devam edilsin mi?

[Tasks]
Name: "autostart"; Description: "{cm:Autostart}"; GroupDescription: "{cm:Extras}"
Name: "pawnio"; Description: "{cm:Driver}"; GroupDescription: "{cm:Extras}"; Check: not PawnIOInstalled
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:Shortcuts}"; Flags: unchecked

[Files]
Source: "{#Bin}\hpilot.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Bin}\hpilotctl.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\LICENSE.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\dist\PawnIO_setup.exe"; DestDir: "{tmp}"; Flags: deleteafterinstall; Tasks: pawnio

[Icons]
Name: "{autoprograms}\HPilot"; Filename: "{app}\hpilot.exe"
Name: "{autodesktop}\HPilot"; Filename: "{app}\hpilot.exe"; Tasks: desktopicon

[Run]
Filename: "{tmp}\PawnIO_setup.exe"; Parameters: "-install -silent"; StatusMsg: "{cm:DriverRun}"; Flags: waituntilterminated; Tasks: pawnio
Filename: "{app}\hpilotctl.exe"; Parameters: "autostart on"; Flags: runhidden waituntilterminated; Tasks: autostart
Filename: "{app}\hpilot.exe"; Description: "{cm:Launch}"; Flags: nowait postinstall skipifsilent

[UninstallRun]
; A stopped HPilot cannot hand the fans back by itself.
Filename: "{sys}\taskkill.exe"; Parameters: "/f /im hpilot.exe"; Flags: runhidden waituntilterminated; RunOnceId: "Stop"
Filename: "{app}\hpilotctl.exe"; Parameters: "fan auto"; Flags: runhidden waituntilterminated; RunOnceId: "Fans"
Filename: "{app}\hpilotctl.exe"; Parameters: "autostart off"; Flags: runhidden waituntilterminated; RunOnceId: "Autostart"

[Code]
function PawnIOInstalled: Boolean;
begin
  Result := DirExists(ExpandConstant('{commonpf64}\PawnIO'));
end;

function InitializeSetup: Boolean;
var
  Maker: String;
begin
  Result := True;
  if RegQueryStringValue(HKLM, 'HARDWARE\DESCRIPTION\System\BIOS', 'SystemManufacturer', Maker) then
    if (Pos('HP', Uppercase(Maker)) = 0) and (Pos('HEWLETT', Uppercase(Maker)) = 0) then
      Result := SuppressibleMsgBox(CustomMessage('NotHp'), mbConfirmation, MB_YESNO, IDYES) = IDYES;
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
var
  Code: Integer;
begin
  // Replace a running copy, and give the fans back to the firmware meanwhile.
  Exec(ExpandConstant('{sys}\taskkill.exe'), '/f /im hpilot.exe', '', SW_HIDE, ewWaitUntilTerminated, Code);
  if FileExists(ExpandConstant('{app}\hpilotctl.exe')) then
    Exec(ExpandConstant('{app}\hpilotctl.exe'), 'fan auto', '', SW_HIDE, ewWaitUntilTerminated, Code);
  Result := '';
end;
