Set objShell = CreateObject("WScript.Shell")
desktop = objShell.ExpandEnvironmentStrings("%USERPROFILE%\Documents")
objShell.Run "explorer.exe """ & desktop & """"