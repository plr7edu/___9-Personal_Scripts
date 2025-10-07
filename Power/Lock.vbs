' LockSystem.vbs
' This script locks the current Windows session.

Dim objShell
Set objShell = CreateObject("WScript.Shell")

' Call the Windows API via rundll32 to lock the workstation
objShell.Run "rundll32.exe user32.dll,LockWorkStation", 0, False

Set objShell = Nothing