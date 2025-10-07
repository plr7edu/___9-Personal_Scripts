Set objShell = CreateObject("WScript.Shell")
objShell.Run """cmd.exe"" /c C:\Windows\System32\shutdown.exe /s /t 0""", 0
Set objShell = Nothing
