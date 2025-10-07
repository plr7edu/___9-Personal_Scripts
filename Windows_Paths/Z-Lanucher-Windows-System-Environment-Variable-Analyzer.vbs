Set objShell = CreateObject("Shell.Application")
Set objFSO = CreateObject("Scripting.FileSystemObject")

' Get the current directory where this VBS script is located
strCurrentDir = objFSO.GetParentFolderName(WScript.ScriptFullName)

' PowerShell script filename
strPSScript = "Windows-System-Environment-Variable-Analyzer.ps1"

' Full path to the PowerShell script
strPSScriptPath = strCurrentDir & "\" & strPSScript

' Check if the PowerShell script exists
If objFSO.FileExists(strPSScriptPath) Then
    ' Command to run PowerShell script directly in Windows Terminal
    ' Using wt.exe arguments to launch PowerShell with the script
    strCommand = "powershell.exe -ExecutionPolicy Bypass -File """ & strPSScriptPath & """"
    
    ' Launch Windows Terminal directly with elevated privileges (RunAs administrator)
    objShell.ShellExecute "wt.exe", strCommand, strCurrentDir, "runas", 1
Else
    ' Show error if PowerShell script is not found
    MsgBox "PowerShell script '" & strPSScript & "' not found in the current directory:" & vbCrLf & strCurrentDir, vbCritical, "Script Not Found"
End If

Set objShell = Nothing
Set objFSO = Nothing