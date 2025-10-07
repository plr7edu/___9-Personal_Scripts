Set objShell = CreateObject("WScript.Shell")
desktop = objShell.ExpandEnvironmentStrings("%USERPROFILE%\Music")
objShell.Run "explorer.exe """ & desktop & """"