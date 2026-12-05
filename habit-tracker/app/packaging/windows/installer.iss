; Inno Setup 6 script. Build from habit-tracker/app after PyInstaller:
;   iscc /DVersion=1.0.0 packaging\windows\installer.iss
#ifndef Version
  #define Version "1.0.0"
#endif

[Setup]
AppId={{B2E7A9D4-3C1F-4E8A-9D62-7F0A4C5E1B93}
AppName=Habit Tracker
AppVersion={#Version}
AppVerName=Habit Tracker {#Version}
AppPublisher=karadagabdi
AppPublisherURL=https://github.com/karadagabdi/plasma-widgetlari
DefaultDirName={localappdata}\Programs\HabitTracker
DisableProgramGroupPage=yes
DisableDirPage=auto
PrivilegesRequired=lowest
OutputDir=..\..\dist
OutputBaseFilename=HabitTracker-{#Version}-Setup
SetupIconFile=..\..\build\icons\icon.ico
UninstallDisplayIcon={app}\HabitTracker.exe
UninstallDisplayName=Habit Tracker
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
CloseApplications=yes

[Languages]
Name: "en"; MessagesFile: "compiler:Default.isl"
Name: "tr"; MessagesFile: "compiler:Languages\Turkish.isl"

[CustomMessages]
en.AppTitle=Habit Tracker
tr.AppTitle=Alışkanlık Takibi
en.AutoStart=Start at login
tr.AutoStart=Oturum açılınca başlat

[Tasks]
Name: "autostart"; Description: "{cm:AutoStart}"

[Files]
Source: "..\..\build\pyinstaller\HabitTracker\*"; DestDir: "{app}"; Flags: recursesubdirs createallsubdirs ignoreversion

[Icons]
Name: "{userprograms}\{cm:AppTitle}"; Filename: "{app}\HabitTracker.exe"

[Registry]
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: string; ValueName: "KaradagHabitTracker"; ValueData: """{app}\HabitTracker.exe"""; Flags: uninsdeletevalue; Tasks: autostart

[Run]
Filename: "{app}\HabitTracker.exe"; Description: "{cm:LaunchProgram,{cm:AppTitle}}"; Flags: nowait postinstall skipifsilent

[UninstallRun]
Filename: "{sys}\taskkill.exe"; Parameters: "/IM HabitTracker.exe /F"; Flags: runhidden; RunOnceId: "StopApp"

[UninstallDelete]
Type: dirifempty; Name: "{app}"
