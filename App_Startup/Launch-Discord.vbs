' Silent Discord launcher (DiscordSilent.vbs)
Set WshShell = CreateObject("WScript.Shell")

' Run Discord without showing a console window
' 0 = hidden window, True = wait until finished (use False if you don’t want to wait)
WshShell.Run """%LOCALAPPDATA%\Discord\Update.exe"" --processStart Discord.exe", 0, False