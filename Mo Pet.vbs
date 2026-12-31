' Mo pet khong hien cua so console
dir = CreateObject("Scripting.FileSystemObject").GetParentFolderName(WScript.ScriptFullName)
CreateObject("WScript.Shell").Run "pwsh -STA -NoProfile -WindowStyle Hidden -File """ & dir & "\pet.ps1""", 0
