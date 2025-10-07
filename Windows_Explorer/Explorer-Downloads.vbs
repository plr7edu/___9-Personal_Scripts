Set objShell = CreateObject("WScript.Shell")
desktop = objShell.ExpandEnvironmentStrings("%USERPROFILE%\Downloads")
objShell.Run "explorer.exe """ & desktop & """"