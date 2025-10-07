Set objShell = CreateObject("WScript.Shell")
localAppData = objShell.ExpandEnvironmentStrings("%LOCALAPPDATA%")
cmd = """" & localAppData & "\Microsoft\WindowsApps\MicrosoftCorporationII.WindowsSubsystemForAndroid_8wekyb3d8bbwe\WsaClient.exe"" /launch wsa://me.weishu.kernelsu"
objShell.Run cmd, 0, False

