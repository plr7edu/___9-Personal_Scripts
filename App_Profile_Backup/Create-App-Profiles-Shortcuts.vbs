' ============================================================================
' Application Profile Shortcuts Creator
' Creates shortcuts to browser and app profile directories
' ============================================================================

Option Explicit

Dim objShell, objFSO, objWshShell
Dim currentPath, strAppData, strLocalAppData, strUserProfile
Dim folders

' Initialize objects
Set objShell = CreateObject("Shell.Application")
Set objFSO = CreateObject("Scripting.FileSystemObject")
Set objWshShell = CreateObject("WScript.Shell")

' Get current script directory
currentPath = objFSO.GetParentFolderName(WScript.ScriptFullName)

' Get environment variables
strAppData = objWshShell.ExpandEnvironmentStrings("%APPDATA%")
strLocalAppData = objWshShell.ExpandEnvironmentStrings("%LOCALAPPDATA%")
strUserProfile = objWshShell.ExpandEnvironmentStrings("%USERPROFILE%")

' Create folder structure
folders = Array("Firefox", "Librewolf", "Brave", "Joplin")
Dim folder
For Each folder In folders
    If Not objFSO.FolderExists(currentPath & "\" & folder) Then
        objFSO.CreateFolder(currentPath & "\" & folder)
    End If
Next

' ============================================================================
' FIREFOX PROFILES
' ============================================================================

' Firefox AppData
Dim firefoxAppDataPath
firefoxAppDataPath = FindProfilePath(strAppData & "\Mozilla\Firefox\Profiles", "default-release")
If Not IsEmpty(firefoxAppDataPath) Then
    CreateShortcut firefoxAppDataPath, currentPath & "\Firefox\Firefox_AppData.lnk"
End If

' Firefox LocalAppData
Dim firefoxLocalAppDataPath
firefoxLocalAppDataPath = FindProfilePath(strLocalAppData & "\Mozilla\Firefox\Profiles", "default-release")
If Not IsEmpty(firefoxLocalAppDataPath) Then
    CreateShortcut firefoxLocalAppDataPath, currentPath & "\Firefox\Firefox_LocalAppData.lnk"
End If

' ============================================================================
' LIBREWOLF PROFILES
' ============================================================================

' Librewolf AppData
Dim librewolfAppDataPath, librewolfPackagePath
librewolfPackagePath = FindProfilePath(strLocalAppData & "\Packages", "LibreWolf")
If Not IsEmpty(librewolfPackagePath) Then
    librewolfAppDataPath = FindProfilePath(librewolfPackagePath & "\LocalCache\Roaming\librewolf\Profiles", "default-default")
    If Not IsEmpty(librewolfAppDataPath) Then
        CreateShortcut librewolfAppDataPath, currentPath & "\Librewolf\Librewolf_AppData.lnk"
    End If
End If

' Librewolf LocalAppData
Dim librewolfLocalAppDataPath
If Not IsEmpty(librewolfPackagePath) Then
    librewolfLocalAppDataPath = FindProfilePath(librewolfPackagePath & "\LocalCache\Local\librewolf\Profiles", "default-default")
    If Not IsEmpty(librewolfLocalAppDataPath) Then
        CreateShortcut librewolfLocalAppDataPath, currentPath & "\Librewolf\Librewolf_LocalAppData.lnk"
    End If
End If

' ============================================================================
' BRAVE PROFILE
' ============================================================================

Dim braveAppDataPath
braveAppDataPath = strLocalAppData & "\BraveSoftware\Brave-Browser\User Data"
If objFSO.FolderExists(braveAppDataPath) Then
    CreateShortcut braveAppDataPath, currentPath & "\Brave\Brave_AppData.lnk"
End If

' ============================================================================
' JOPLIN PROFILES
' ============================================================================

' Joplin AppData
Dim joplinAppDataPath
joplinAppDataPath = strUserProfile & "\.config"
If objFSO.FolderExists(joplinAppDataPath) Then
    CreateShortcut joplinAppDataPath, currentPath & "\Joplin\Joplin_AppData.lnk"
End If

' Joplin Config
Dim joplinConfigPath
joplinConfigPath = strAppData & "\Joplin"
If objFSO.FolderExists(joplinConfigPath) Then
    CreateShortcut joplinConfigPath, currentPath & "\Joplin\Joplin_Config.lnk"
End If

' ============================================================================
' FUNCTIONS
' ============================================================================

' Function to find profile path with wildcard pattern
Function FindProfilePath(basePath, pattern)
    FindProfilePath = Empty
    
    If Not objFSO.FolderExists(basePath) Then
        Exit Function
    End If
    
    Dim objFolder, objSubFolder
    Set objFolder = objFSO.GetFolder(basePath)
    
    For Each objSubFolder In objFolder.SubFolders
        If InStr(1, objSubFolder.Name, pattern, vbTextCompare) > 0 Then
            FindProfilePath = objSubFolder.Path
            Exit Function
        End If
    Next
End Function

' Function to create shortcut
Sub CreateShortcut(targetPath, shortcutPath)
    On Error Resume Next
    
    ' Delete existing shortcut if it exists
    If objFSO.FileExists(shortcutPath) Then
        objFSO.DeleteFile shortcutPath, True
    End If
    
    ' Create new shortcut
    Dim objShortcut
    Set objShortcut = objWshShell.CreateShortcut(shortcutPath)
    objShortcut.TargetPath = targetPath
    objShortcut.WorkingDirectory = targetPath
    objShortcut.Description = "Profile: " & objFSO.GetFileName(targetPath)
    objShortcut.Save
    
    Set objShortcut = Nothing
    
    On Error GoTo 0
End Sub

' Cleanup
Set objShell = Nothing
Set objFSO = Nothing
Set objWshShell = Nothing

' Final success message
MsgBox "Profile shortcuts created successfully!" & vbCrLf & vbCrLf & _
       "Location: " & currentPath & vbCrLf & vbCrLf & _
       "Shortcuts created for:" & vbCrLf & _
       "  • Firefox (AppData & LocalAppData)" & vbCrLf & _
       "  • Librewolf (AppData & LocalAppData)" & vbCrLf & _
       "  • Brave (User Data)" & vbCrLf & _
       "  • Joplin (Config & AppData)" & vbCrLf & vbCrLf & _
       "You can now access your profile folders through these shortcuts.", _
       vbInformation + vbOKOnly, "Profile Shortcuts - Complete"

WScript.Quit