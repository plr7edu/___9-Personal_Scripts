' NormalBoot.vbs
' This script restores Windows to boot normally (disables Safe Mode)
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

' Remove the safeboot option so Windows starts normally
objShell2.Run "bcdedit /deletevalue {current} safeboot", 0, True

' Restart immediately into Normal Mode
objShell2.Run "shutdown.exe /r /t 0", 0, False

Set objShell2 = Nothing