; Drip installer for Windows (Inno Setup 6). Per-user install, no admin rights.
; Built by .github/workflows/release.yml:
;   iscc /DAppVersion=0.1.0 [/DTestCatalogue=1] packaging\windows\drip.iss
; Expects out\drip.exe, out\drip-store.exe, assets\drip.ico, LICENSE, and with TestCatalogue
; also dist\test-catalogue\ (a signed test app list Drip finds next to its programs).

#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif
#ifndef TestCatalogue
  #define TestCatalogue "0"
#endif

[Setup]
AppId={{6F4A2C1E-9B7D-4E58-A3C2-D1F0B8E7A964}
AppName=Drip
AppVersion={#AppVersion}
AppVerName=Drip {#AppVersion}
AppPublisher=KeyganTheGreat
AppPublisherURL=https://github.com/KeyganTheGreat/drip
AppSupportURL=https://github.com/KeyganTheGreat/drip/issues
DefaultDirName={localappdata}\Programs\Drip
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
ChangesEnvironment=yes
LicenseFile=..\..\LICENSE
SetupIconFile=..\..\assets\drip.ico
UninstallDisplayIcon={app}\drip-store.exe
UninstallDisplayName=Drip
WizardStyle=modern
Compression=lzma2
SolidCompression=yes
OutputDir=..\..\dist
#if TestCatalogue == "1"
OutputBaseFilename=DripSetup-{#AppVersion}-test
#else
OutputBaseFilename=DripSetup-{#AppVersion}
#endif

[Tasks]
Name: "autoupdate"; Description: "Install app updates automatically (change it any time in Settings)"
Name: "addtopath"; Description: "Let me run drip and installed apps from any terminal (adds them to PATH)"
Name: "desktopicon"; Description: "Create a desktop shortcut"; Flags: unchecked

[Files]
Source: "..\..\out\drip.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\..\out\drip-store.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\..\LICENSE"; DestDir: "{app}"; DestName: "LICENSE.txt"; Flags: ignoreversion
#if TestCatalogue == "1"
Source: "..\..\dist\test-catalogue\*"; DestDir: "{app}\test-catalogue"; Flags: ignoreversion recursesubdirs
#endif

#if TestCatalogue != "1"
[InstallDelete]
; A test build left its bundled app list behind; Drip would keep using it instead of the real
; catalogue.
Type: filesandordirs; Name: "{app}\test-catalogue"
#endif

[Icons]
Name: "{autoprograms}\Drip"; Filename: "{app}\drip-store.exe"; Comment: "Install Blood apps"
Name: "{autodesktop}\Drip"; Filename: "{app}\drip-store.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\drip.exe"; Parameters: "auto on"; Flags: runhidden; Tasks: autoupdate; StatusMsg: "Setting up automatic updates..."
Filename: "{app}\drip.exe"; Parameters: "auto off"; Flags: runhidden; Tasks: not autoupdate
Filename: "{app}\drip-store.exe"; Description: "Open Drip"; Flags: postinstall nowait skipifsilent

[UninstallRun]
Filename: "{app}\drip.exe"; Parameters: "auto off"; Flags: runhidden; RunOnceId: "DripAutoOff"

[UninstallDelete]
Type: files; Name: "{app}\*.old"
Type: files; Name: "{app}\*.new"

[Messages]
FinishedLabel=Drip is installed. Apps you install from Drip go to %LOCALAPPDATA%\drip; uninstalling Drip leaves them there, remove that folder to delete them.

[Code]
const EnvKey = 'Environment';

function PathHas(Paths, Dir: string): Boolean;
begin
  Result := Pos(';' + Uppercase(Dir) + ';', ';' + Uppercase(Paths) + ';') > 0;
end;

procedure AddToPath(Dir: string);
var Paths: string;
begin
  if not RegQueryStringValue(HKCU, EnvKey, 'Path', Paths) then Paths := '';
  if PathHas(Paths, Dir) then exit;
  if (Paths <> '') and (Copy(Paths, Length(Paths), 1) <> ';') then Paths := Paths + ';';
  RegWriteExpandStringValue(HKCU, EnvKey, 'Path', Paths + Dir);
end;

procedure RemoveFromPath(Dir: string);
var Paths: string; P: Integer;
begin
  if not RegQueryStringValue(HKCU, EnvKey, 'Path', Paths) then exit;
  Paths := ';' + Paths + ';';
  P := Pos(';' + Uppercase(Dir) + ';', Uppercase(Paths));
  if P = 0 then exit;
  Delete(Paths, P, Length(Dir) + 1);
  Paths := Copy(Paths, 2, Length(Paths) - 2);
  RegWriteExpandStringValue(HKCU, EnvKey, 'Path', Paths);
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if (CurStep = ssPostInstall) and WizardIsTaskSelected('addtopath') then
  begin
    AddToPath(ExpandConstant('{app}'));
    AddToPath(ExpandConstant('{localappdata}\drip\bin'));
  end;
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep = usPostUninstall then
  begin
    RemoveFromPath(ExpandConstant('{app}'));
    RemoveFromPath(ExpandConstant('{localappdata}\drip\bin'));
  end;
end;
