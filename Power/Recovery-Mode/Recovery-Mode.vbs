' SafeModeBoot.vbs
' This script sets Windows to always boot into Safe Mode (minimal drivers/services)
' and then restarts immediately into Safe Mode.

If WScript.Arguments.Count = 0 Then
    ' Relaunch the script with administrative privileges silently
    Dim objShell, strArgs
    Set objShell = CreateObject("Shell.Application")
    strArgs = """" & WScript.ScriptFullName & """ elevated"
    objShell.ShellExecute "wscript.exe", strArgs, "", "runas", 0
    WScript.Quit
End If

' Now running with elevated privileges
Dim objShell2, command
Set objShell2 = CreateObject("WScript.Shell")

' Force Safe Mode (minimal drivers/services)
command = "bcdedit /set {current} safeboot minimal"
objShell2.Run command, 0, True

' Restart immediately into Safe Mode
objShell2.Run "shutdown.exe /r /t 0", 0, False

Set objShell2 = Nothing