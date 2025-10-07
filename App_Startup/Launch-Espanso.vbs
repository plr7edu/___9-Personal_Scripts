' Save this file as RunEspansodLauncher.vbs

Set objShell = CreateObject("WScript.Shell")
' The command below assumes "espansod.exe" is available in the PATH or current directory,
' and "launcher" is a parameter passed to it.
command = "espansod.exe launcher"
' Run the command in hidden mode (0) without waiting for it to finish (False).
objShell.Run command, 0, False
