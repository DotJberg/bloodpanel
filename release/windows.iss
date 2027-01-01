; The Windows installer. `windows.ps1` builds the program and then runs this.
; It installs for one person, without an administrator, and takes over no file type.

[Setup]
AppId=BloodPanel
AppName=BloodPanel
AppVersion={#Version}
AppVerName=BloodPanel {#Version}
AppPublisher=Jarrett Goldberg
VersionInfoVersion={#Version}
PrivilegesRequired=lowest
DefaultDirName={autopf}\BloodPanel
DisableDirPage=yes
DisableProgramGroupPage=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
WizardStyle=modern
SetupIconFile=..\assets\logo\bloodpanel.ico
UninstallDisplayIcon={app}\bloodpanel.exe
UninstallDisplayName=BloodPanel
Compression=lzma2/max
SolidCompression=yes
OutputDir={#Out}
OutputBaseFilename=BloodPanel-windows-x64-setup
ChangesEnvironment=yes
ChangesAssociations=yes
; Windows could close a window with unsaved edits, so `InUse` asks the person to do it.
CloseApplications=no

[Files]
Source: "{#Out}\bloodpanel.exe"; DestDir: "{app}"; Flags: ignoreversion
; The same program again under the name of the command. A link or a script would not work in every terminal.
Source: "{#Out}\bloodpanel.exe"; DestDir: "{app}"; DestName: "bp.exe"; Flags: ignoreversion
Source: "{#Out}\LICENSES.txt"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\BloodPanel"; Filename: "{app}\bloodpanel.exe"

[Registry]
; "Open with BloodPanel" for files, folders, the space inside a folder, and drives. The dot is there
; because a drive ends in a backslash, which would turn the quote after it into part of the path.
Root: HKCU; Subkey: "Software\Classes\*\shell\BloodPanel"; ValueType: string; ValueData: "Open with BloodPanel"; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\*\shell\BloodPanel"; ValueType: string; ValueName: "Icon"; ValueData: """{app}\bloodpanel.exe"""
Root: HKCU; Subkey: "Software\Classes\*\shell\BloodPanel\command"; ValueType: string; ValueData: """{app}\bloodpanel.exe"" ""%1"""
Root: HKCU; Subkey: "Software\Classes\Directory\shell\BloodPanel"; ValueType: string; ValueData: "Open with BloodPanel"; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\Directory\shell\BloodPanel"; ValueType: string; ValueName: "Icon"; ValueData: """{app}\bloodpanel.exe"""
Root: HKCU; Subkey: "Software\Classes\Directory\shell\BloodPanel\command"; ValueType: string; ValueData: """{app}\bloodpanel.exe"" ""%V\."""
Root: HKCU; Subkey: "Software\Classes\Directory\Background\shell\BloodPanel"; ValueType: string; ValueData: "Open with BloodPanel"; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\Directory\Background\shell\BloodPanel"; ValueType: string; ValueName: "Icon"; ValueData: """{app}\bloodpanel.exe"""
Root: HKCU; Subkey: "Software\Classes\Directory\Background\shell\BloodPanel\command"; ValueType: string; ValueData: """{app}\bloodpanel.exe"" ""%V\."""
Root: HKCU; Subkey: "Software\Classes\Drive\shell\BloodPanel"; ValueType: string; ValueData: "Open with BloodPanel"; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\Drive\shell\BloodPanel"; ValueType: string; ValueName: "Icon"; ValueData: """{app}\bloodpanel.exe"""
Root: HKCU; Subkey: "Software\Classes\Drive\shell\BloodPanel\command"; ValueType: string; ValueData: """{app}\bloodpanel.exe"" ""%V\."""
; Lets "Open with", "Choose another app" offer it too.
Root: HKCU; Subkey: "Software\Classes\Applications\bloodpanel.exe"; ValueType: string; ValueName: "FriendlyAppName"; ValueData: "BloodPanel"; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\Applications\bloodpanel.exe\shell\open\command"; ValueType: string; ValueData: """{app}\bloodpanel.exe"" ""%1"""

[Run]
Filename: "{app}\bloodpanel.exe"; Description: "Open BloodPanel"; Flags: nowait postinstall skipifsilent

[Code]
{ Whether a program is open. Windows doesn't let anyone write to a program that runs. }
function IsRunning(Name: String): Boolean;
var
  Stream: TFileStream;
begin
  Result := False;
  if not FileExists(Name) then exit;
  try
    Stream := TFileStream.Create(Name, fmOpenReadWrite);
    Stream.Free;
  except
    Result := True;
  end;
end;

function InUse: Boolean;
begin
  Result := IsRunning(ExpandConstant('{app}\bloodpanel.exe')) or IsRunning(ExpandConstant('{app}\bp.exe'));
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
begin
  Result := '';
  if InUse then Result := 'BloodPanel is open. Save your work, close all its windows, and try again.';
end;

function InitializeUninstall: Boolean;
begin
  Result := True;
  while Result and InUse do
    Result := SuppressibleMsgBox('BloodPanel is open. Save your work, close all its windows, and try again.', mbError, MB_RETRYCANCEL, IDCANCEL) = IDRETRY;
end;

{ Takes Dir out of the person's PATH, and adds it at the end when Add is set. Everything else in it
  stays the way it is. }
procedure SetPath(Dir: String; Add: Boolean);
var
  Old, New, Rest, Part: String;
  At: Integer;
  Found: Boolean;
begin
  if not RegQueryStringValue(HKCU, 'Environment', 'Path', Old) then Old := '';
  New := '';
  Rest := Old;
  Found := False;
  while Rest <> '' do begin
    At := Pos(';', Rest);
    if At = 0 then At := Length(Rest) + 1;
    Part := Copy(Rest, 1, At - 1);
    if CompareText(RemoveBackslashUnlessRoot(Part), Dir) = 0 then Found := True
    else New := New + Copy(Rest, 1, At);
    Delete(Rest, 1, At);
  end;
  if Add then begin
    if Found then exit;
    if (Old <> '') and (Old[Length(Old)] <> ';') then Old := Old + ';';
    New := Old + Dir;
  end else begin
    if not Found then exit;
    { The separator that was added in front of it. }
    if (New <> '') and (New[Length(New)] = ';') and (Old[Length(Old)] <> ';') then Delete(New, Length(New), 1);
  end;
  if New = '' then RegDeleteValue(HKCU, 'Environment', 'Path')
  else if not RegWriteExpandStringValue(HKCU, 'Environment', 'Path', New) then
    Log('PATH could not be changed.');
end;

procedure CurStepChanged(Step: TSetupStep);
begin
  if Step = ssPostInstall then SetPath(ExpandConstant('{app}'), True);
end;

procedure CurUninstallStepChanged(Step: TUninstallStep);
begin
  if Step = usUninstall then SetPath(ExpandConstant('{app}'), False);
end;
