Set objShell = CreateObject("WScript.Shell")
desktop = objShell.ExpandEnvironmentStrings("%USERPROFILE%\Desktop")
objShell.Run "explorer.exe """ & desktop & """"