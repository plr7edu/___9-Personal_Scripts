' Force script to run with cscript for silent execution
If InStr(LCase(WScript.FullName), "wscript.exe") > 0 Then
    CreateObject("WScript.Shell").Run "cscript //nologo """ & WScript.ScriptFullName & """", 0, False
    WScript.Quit
End If

' Syncthing Auto-Launch Script - Silent execution
Dim objShell, syncthingURL

' Initialize
Set objShell = CreateObject("WScript.Shell")
syncthingURL = "http://localhost:8384"

' Start Syncthing with Windows Terminal (show window)
objShell.Run "wt.exe syncthing.exe", 1, False

' Copy Syncthing URL to clipboard
objShell.Run "cmd /c echo " & syncthingURL & " | clip", 0, True

' Clean up and quit
Set objShell = Nothing
WScript.Quit