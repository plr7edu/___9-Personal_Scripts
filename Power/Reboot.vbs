' RestartWindows.vbs
' This script closes all programs and restarts Windows immediately.

Dim objShell
Set objShell = CreateObject("WScript.Shell")

' /r = restart, /t 0 = no delay
' Remove /f if you want apps to close gracefully (with save prompts)
objShell.Run "shutdown.exe /r /t 0 /f", 0, False

Set objShell = Nothing