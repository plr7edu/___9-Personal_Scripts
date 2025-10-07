' SilentSleep.vbs
Set objShell = CreateObject("WScript.Shell")
objShell.Run "Rundll32.exe Powrprof.dll,SetSuspendState Sleep", 0, False
Set objShell = Nothing
