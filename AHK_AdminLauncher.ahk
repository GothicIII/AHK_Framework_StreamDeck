#NoTrayIcon
Persistent
try
	port := A_Args[2], pluginUUID := A_Args[4],	registerevent := A_Args[6]
catch
{
	Msgbox("Please do not run this program directly!")
	ExitApp
}
Try	
	if FileExist(A_ScriptDir . "\AHK_Framework.exe")
		Run ('*RunAs "' A_ScriptDir . "\AHK_Framework.exe" '"' " 0 " port " 1 " pluginUUID " 2 " registerevent)
	else if FileExist(A_ScriptDir "\AutoHotkey64.exe")
		Run ('*RunAs "' A_ScriptDir . "\AutoHotkey64.exe" '"' " AHK_Framework.ahk 0 " port " 1 " pluginUUID " 2 " registerevent)
catch
{
	Msgbox("Admin rights denied, some features won't work correctly.", "Permission denied", 0x40 " T2")
	if FileExist(A_ScriptDir . "\AHK_Framework.exe")
		Run (A_ScriptDir "\AHK_Framework.exe" " 0 " port " 1 " pluginUUID " 2 " registerevent)
	else if FileExist(A_ScriptDir "\AutoHotkey64.exe")
		Run (A_ScriptDir "\AutoHotkey64.exe" " AHK_Framework.ahk 0 " port " 1 " pluginUUID " 2 " registerevent)
}	