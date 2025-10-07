' SafeModeCmd.vbs
' This script sets Windows to always boot into Safe Mode with Command Prompt
' and then restarts immediately.

If WScript.Arguments.Count = 0 Then
    ' Relaunch the script with administrative privileges silently
    Dim objShell, strArgs
    Set objShell = CreateObject("Shell.Application")
    strArgs = """" & WScript.ScriptFullName & """ elevated"
    objShell.ShellExecute "wscript.exe", strArgs, "", "runas", 0
    WScript.Quit
End If

' Now running with elevated privileges
Dim objShell2
Set objShell2 = CreateObject("WScript.Shell")

' Enable Safe Mode (minimal) first
objShell2.Run "bcdedit /set {current} safeboot minimal", 0, True

' Then enable alternate shell (Command Prompt instead of Explorer)
objShell2.Run "bcdedit /set {current} safebootalternateshell yes", 0, True

' Restart immediately into Safe Mode with Command Prompt
objShell2.Run "shutdown.exe /r /t 0", 0, False

Set objShell2 = Nothing