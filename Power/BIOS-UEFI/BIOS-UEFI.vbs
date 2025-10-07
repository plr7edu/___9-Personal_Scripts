' SilentBios.vbs
' This script elevates itself and then restarts Windows into the firmware (BIOS/UEFI) settings.

If WScript.Arguments.Count = 0 Then
    ' Relaunch the script with administrative privileges silently
    Dim objShell, strArgs
    Set objShell = CreateObject("Shell.Application")
    strArgs = """" & WScript.ScriptFullName & """ elevated"
    objShell.ShellExecute "wscript.exe", strArgs, "", "runas", 0
    WScript.Quit
End If

' Now running with elevated privileges. Execute the shutdown command.
Dim objShell2, command
Set objShell2 = CreateObject("WScript.Shell")

' /r = restart, /fw = go to firmware (UEFI), /t 0 = no delay
command = "shutdown.exe /r /fw /t 0"

' Run hidden, don’t wait
objShell2.Run command, 0, False

Set objShell2 = Nothing