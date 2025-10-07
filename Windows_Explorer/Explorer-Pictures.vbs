Set objShell = CreateObject("WScript.Shell")
desktop = objShell.ExpandEnvironmentStrings("%USERPROFILE%\Pictures")
objShell.Run "explorer.exe """ & desktop & """"