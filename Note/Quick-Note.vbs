Set objShell = CreateObject("WScript.Shell")
Set objFSO   = CreateObject("Scripting.FileSystemObject")

' Get Desktop path
desktop = objShell.ExpandEnvironmentStrings("%USERPROFILE%\Desktop")

' Define file path
filePath = desktop & "\Temp-note.txt"

' --- Launch Notepad immediately (even if file not yet created) ---
objShell.Run "notepad.exe """ & filePath & """", 1, False

' --- Then handle file creation silently in the background ---
If Not objFSO.FileExists(filePath) Then
    ' Create the file with .LOG header
    Set objFile = objFSO.CreateTextFile(filePath, True)
    objFile.WriteLine ".LOG"
    objFile.Close
End If