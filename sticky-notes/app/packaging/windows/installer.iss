; Inno Setup 6 script. Build from sticky-notes/app after PyInstaller:
;   iscc /DVersion=1.0.0 packaging\windows\installer.iss
#ifndef Version
  #define Version "1.0.0"
#endif

[Setup]
AppId={{6F1C2E4B-6E0B-4C55-9C34-5B8D0E3A7A11}
AppName=Sticky Notes
AppVersion={#Version}
AppVerName=Sticky Notes {#Version}
AppPublisher=karadagabdi
AppPublisherURL=https://github.com/karadagabdi/plasma-widgetlari
DefaultDirName={localappdata}\Programs\StickyNotes
DisableProgramGroupPage=yes
DisableDirPage=auto
PrivilegesRequired=lowest
OutputDir=..\..\dist
OutputBaseFilename=StickyNotes-{#Version}-Setup
SetupIconFile=..\..\build\icons\icon.ico
UninstallDisplayIcon={app}\StickyNotes.exe
UninstallDisplayName=Sticky Notes
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
CloseApplications=yes

[Languages]
Name: "en"; MessagesFile: "compiler:Default.isl"
Name: "tr"; MessagesFile: "compiler:Languages\Turkish.isl"

[CustomMessages]
en.AppTitle=Sticky Notes
tr.AppTitle=Yapışkan Not
en.AutoStart=Start at login
tr.AutoStart=Oturum açılınca başlat

[Tasks]
Name: "autostart"; Description: "{cm:AutoStart}"

[Files]
Source: "..\..\build\pyinstaller\StickyNotes\*"; DestDir: "{app}"; Flags: recursesubdirs createallsubdirs ignoreversion

[Icons]
Name: "{userprograms}\{cm:AppTitle}"; Filename: "{app}\StickyNotes.exe"

[Registry]
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: string; ValueName: "KaradagStickyNotes"; ValueData: """{app}\StickyNotes.exe"""; Flags: uninsdeletevalue; Tasks: autostart

[Run]
Filename: "{app}\StickyNotes.exe"; Description: "{cm:LaunchProgram,{cm:AppTitle}}"; Flags: nowait postinstall skipifsilent

[UninstallRun]
Filename: "{sys}\taskkill.exe"; Parameters: "/IM StickyNotes.exe /F"; Flags: runhidden; RunOnceId: "StopApp"

[UninstallDelete]
Type: dirifempty; Name: "{app}"
