' SwitchUser.vbs
' This script switches the current session back to the Windows logon screen
' so another user can sign in.

Dim objShell
Set objShell = CreateObject("WScript.Shell")

' tsdiscon.exe disconnects the current session (works on Pro/Enterprise editions)
objShell.Run "tsdiscon.exe", 0, False

Set objShell = Nothing