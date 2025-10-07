Set objShell = CreateObject("WScript.Shell")
desktop = objShell.ExpandEnvironmentStrings("%USERPROFILE%\Videos")
objShell.Run "explorer.exe """ & desktop & """"