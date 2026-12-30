;###{
;###"Icon": "Icons/DualMonitor", 
;###"Name": "MonitorToggle", 
;###"States": [
;###{
;###"Image": "Icons/DualMonitor",
;###"TitleAlignment": "bottom", 
;###"FontSize": "6"
;###}
;###], 
;###"UserTitleEnabled": false,
;###"SupportedInMultiActions": false,
;###"Tooltip": "Toggles between Single and Dual monitor", 
;###"UUID": "com.gothiciii.monitorswitch.action"
;###}
#NoTrayIcon
#include ..\lib\json.ahk
if A_Args.Length<4
	ExitApp
%A_Args[4]%(A_Args[2],A_Args[3],(A_Args.Length=5?A_Args[5]:0))

com_gothiciii_monitorswitch_action(context,event, longkeypress, error:=0)
{
	if longkeypress>0
	{
		File:="..\Icons\LeftMonitor.png"
		monmode:="Single Monitor"
		Option:=0x00000088
	}
	else Switch(SysGet(80))
	{
		case 2:
			{
				File:="..\Icons\DualMonitor.png"
				monmode:="Dual Monitor"
				;set 'next option internal mon (MSI MAG)'
				Option:=0x00000081
			}
		case 1:
			if SysGet(0)=5120
			{
				File:="..\Icons\LeftMonitor.png"
				monmode:="Single Monitor"
				;next: extend
				Option:=0x00000084
			}
			else
			{	
				File:="..\Icons\RightMonitor.png"
				monmode:="Single Monitor"
				;next: external (Odyssey)
				Option:=0x00000088
			}
	}
	CreateJSON_Answer(context,monmode,File,event=""?(error>0?2:1):0)
	if event="keyDown"
		com_gothiciii_monitorswitch_action(context,"",0,DllCall("user32\SetDisplayConfig", "uint", 0, "ptr", 0, "uint", 0, "ptr", 0, "uint", Option))
}