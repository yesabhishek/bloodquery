; Per-user BloodQuery installer. No administrator rights needed.
; makensis /DVERSION=0.1.2 /DSTAGING=<staged folder> /DOUTFILE=<setup.exe> scripts\windows.nsi
Unicode true
!include "MUI2.nsh"
!include "x64.nsh"
!include "LogicLib.nsh"

Name "BloodQuery"
OutFile "${OUTFILE}"
InstallDir "$LOCALAPPDATA\Programs\BloodQuery"
InstallDirRegKey HKCU "Software\BloodQuery" "InstallDir"
RequestExecutionLevel user
SetCompressor /SOLID lzma
VIProductVersion "${VERSION}.0"
VIAddVersionKey "ProductName" "BloodQuery"
VIAddVersionKey "CompanyName" "Blue Hex Software Private Limited"
VIAddVersionKey "LegalCopyright" "MIT License"
VIAddVersionKey "FileDescription" "BloodQuery installer"
VIAddVersionKey "ProductVersion" "${VERSION}"
VIAddVersionKey "FileVersion" "${VERSION}"

!define UNINSTALL_KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\BloodQuery"
!define MUI_ICON "..\assets\BloodQuery.ico"
!define MUI_UNICON "..\assets\BloodQuery.ico"
!define MUI_FINISHPAGE_RUN "$INSTDIR\BloodQuery.exe"
!insertmacro MUI_PAGE_LICENSE "${STAGING}\LICENSE"
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"

; Windows cannot replace or delete a running program.
!macro WAIT_FOR_CLOSE un
Function ${un}WaitForClose
  retry:
    IfFileExists "$INSTDIR\BloodQuery.exe" 0 done
    ClearErrors
    FileOpen $0 "$INSTDIR\BloodQuery.exe" a
    IfErrors locked
    FileClose $0
    Goto done
  locked:
    ${If} ${Silent}
      SetErrorLevel 2
      Abort
    ${EndIf}
    MessageBox MB_RETRYCANCEL|MB_ICONEXCLAMATION "BloodQuery is open. Close it, then choose Retry." IDRETRY retry
    Abort
  done:
FunctionEnd
!macroend
!insertmacro WAIT_FOR_CLOSE ""
!insertmacro WAIT_FOR_CLOSE "un."

Function .onInit
  ${IfNot} ${RunningX64}
    MessageBox MB_OK|MB_ICONSTOP "BloodQuery requires 64-bit Windows." /SD IDOK
    Abort
  ${EndIf}
FunctionEnd

Section "Install"
  Call WaitForClose
  SetOutPath "$INSTDIR"
  File "${STAGING}\BloodQuery.exe"
  File "${STAGING}\LICENSE"
  SetOutPath "$INSTDIR\notices"
  File "${STAGING}\notices\*"
  SetOutPath "$INSTDIR"
  WriteUninstaller "$INSTDIR\uninstall.exe"
  CreateShortcut "$SMPROGRAMS\BloodQuery.lnk" "$INSTDIR\BloodQuery.exe"

  WriteRegStr HKCU "Software\BloodQuery" "InstallDir" "$INSTDIR"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayName" "BloodQuery"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayIcon" "$INSTDIR\BloodQuery.exe"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "Publisher" "Blue Hex Software Private Limited"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "URLInfoAbout" "https://github.com/blue-hex/bloodquery"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "UninstallString" '"$INSTDIR\uninstall.exe"'
  WriteRegStr HKCU "${UNINSTALL_KEY}" "QuietUninstallString" '"$INSTDIR\uninstall.exe" /S'
  WriteRegDWORD HKCU "${UNINSTALL_KEY}" "NoModify" 1
  WriteRegDWORD HKCU "${UNINSTALL_KEY}" "NoRepair" 1
SectionEnd

; Downloaded database clients in %LOCALAPPDATA%\BloodQuery\drivers are kept.
Section "Uninstall"
  Call un.WaitForClose
  Delete "$INSTDIR\BloodQuery.exe"
  Delete "$INSTDIR\LICENSE"
  ; List every file in notices. A wildcard would also delete files added by the user.
  Delete "$INSTDIR\notices\LICENSE"
  Delete "$INSTDIR\notices\THIRD-PARTY-NOTICES.md"
  Delete "$INSTDIR\notices\UNICODE-LICENSE.txt"
  RMDir "$INSTDIR\notices"
  Delete "$INSTDIR\uninstall.exe"
  RMDir "$INSTDIR"
  Delete "$SMPROGRAMS\BloodQuery.lnk"
  DeleteRegKey HKCU "${UNINSTALL_KEY}"
  DeleteRegKey HKCU "Software\BloodQuery"
SectionEnd
