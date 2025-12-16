Set objShell = CreateObject("WScript.Shell")

' Get the directory where this VBS script is located
strScriptPath = WScript.ScriptFullName
Set objFSO = CreateObject("Scripting.FileSystemObject")
strScriptDir = objFSO.GetParentFolderName(strScriptPath)

' Path to the PowerShell script that will run with admin privileges
strPowerShellScript = strScriptDir & "\run_as_admin.ps1"

' Run PowerShell script hidden (0 = hidden window, false = don't wait for completion)
' The PowerShell script will automatically request admin rights and launch Python
objShell.Run "powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File """ & strPowerShellScript & """", 0, False

Set objShell = Nothing
Set objFSO = Nothing
