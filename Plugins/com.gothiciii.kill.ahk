;###{
;###"Icon": "Icons/error", 
;###"Name": "KillButton", 
;###"States": [
;###{
;###"TitleAlignment": "middle", 
;###"FontSize": "8"
;###}
;###], 
;###"UserTitleEnabled": false,
;###"SupportedInMultiActions": false,
;###"Tooltip": "Kill current foreground Application", 
;###"UUID": "com.gothiciii.kill"
;###},
#NoTrayIcon
#SingleInstance Off
#include ..\lib\json.ahk
if A_Args.Length<4
	ExitApp
%A_Args[4]%(A_Args[2],A_Args[3],(A_Args.Length=5?A_Args[5]:0))

com_gothiciii_kill(context, event,*)
{
	;Need try because of possible failure to determine current process when it is closed by the user.
	while (WinExist("ahk_id" A_Args[1]))
	{
		try CreateJSON_Answer(context,"Kill\n" FormatStrForSDTile(SubStr(WinGetProcessName("A"),1,-4),11),"")
		Sleep 2000
	}
}

;receives DeviceDidConnect
kill_exec(context,event,*)
{
	try proc:=WinGetProcessName("A")
	catch
		Return
	if event="kill"
	{
		ProcessClose(proc)
		CreateJSON_Answer(context, "", "",1)
	}
}