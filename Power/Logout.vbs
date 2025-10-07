Set objShell = CreateObject("WScript.Shell")
objShell.Run """cmd.exe"" /c C:\Windows\System32\shutdown.exe -l""", 0
Set objShell = Nothing
